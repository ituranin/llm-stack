#!/usr/bin/env bash
set -Eeuo pipefail
IMAGE="ghcr.io/gufo-org/toolboxes/gufo-runtime:latest"
MODEL_VOLUME="/mnt/SSDDATA/gufo-models"
MODEL="qwen4-35b-a3b-q4"
NETWORK="llm-stack"
CONTEXT="${GUFO_CONTEXT:-262144}"
CONTAINER="gufo-qwen4"

command -v docker >/dev/null 2>&1 || {
  echo "Docker is not installed."
  exit 1
}

[[ -e /dev/kfd && -d /dev/dri ]] || {
  echo "AMD GPU devices are missing."
  exit 1
}

VIDEO_GID="$(getent group video | cut -d: -f3 || true)"
RENDER_GID="$(getent group render | cut -d: -f3 || true)"

[[ -n "$VIDEO_GID" && -n "$RENDER_GID" ]] || {
  echo "Could not find video and render groups."
  exit 1
}

#docker volume inspect "$MODEL_VOLUME" >/dev/null 2>&1 || {
#  echo "Run ./download-model.sh first."
#  exit 1
#}

docker network inspect "$NETWORK" >/dev/null 2>&1 ||
  docker network create "$NETWORK" >/dev/null

if docker container inspect "$CONTAINER" >/dev/null 2>&1; then
  echo "Container already exists: $CONTAINER"
  echo "Start it with: docker start $CONTAINER"
  exit 1
fi

docker run -d \
  --name "$CONTAINER" \
  --restart unless-stopped \
  --network "$NETWORK" \
  --network-alias gufo \
  --device /dev/kfd \
  --device /dev/dri \
  --group-add "$VIDEO_GID" \
  --group-add "$RENDER_GID" \
  --ulimit memlock=-1 \
  -p 127.0.0.1:8080:8080 \
  -e GUFO_MODELS_DIR=/models \
  -v "$MODEL_VOLUME:/models:ro" \
  "$IMAGE" \
  gufo serve --host 0.0.0.0 --port 8080 llm \
    --model "$MODEL" \
    --served-model-name "$MODEL" \
    --speculative mtp \
    --sessions 1 \
    --context "$CONTEXT"

echo "Gufo started in the background."
echo "Logs: docker logs -f $CONTAINER"
echo "API: http://127.0.0.1:8080/v1"