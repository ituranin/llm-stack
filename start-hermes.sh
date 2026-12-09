#!/usr/bin/env bash
set -Eeuo pipefail
IMAGE="nousresearch/hermes-agent:latest"
DATA_DIR="/mnt/SSDDATA/hermes"
PROJECT_DIR="/mnt/SSDDATA/hermes-workspace"
NETWORK="llm-stack"
CONTAINER="hermes-agent"
docker network inspect "$NETWORK" >/dev/null 2>&1 || { echo "Docker network $NETWORK does not exist. Run ./setup-hermes.sh first."; exit 1; }
[[ -d "$DATA_DIR" ]] || { echo "Hermes is not configured. Run ./setup-hermes.sh."; exit 1; }
mkdir -p "$PROJECT_DIR"
if docker container inspect "$CONTAINER" >/dev/null 2>&1; then echo "Container already exists: $CONTAINER"; echo "Restart: docker start $CONTAINER"; echo "Remove: docker rm -f $CONTAINER"; exit 1; fi
docker run -d --name "$CONTAINER" --restart unless-stopped --network "$NETWORK" \
  -v "$DATA_DIR:/opt/data" -v "$PROJECT_DIR:/workspace" -w /workspace "$IMAGE" gateway run
echo "Hermes Agent started. Workspace: $PROJECT_DIR (container: /workspace)"
echo "Logs: docker logs -f $CONTAINER"
