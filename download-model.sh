#!/usr/bin/env bash
set -Eeuo pipefail
IMAGE="ghcr.io/gufo-org/toolboxes/gufo-runtime:latest"
MODEL_VOLUME="/mnt/SSDDATA/gufo-models"
MODEL="qwen4-35b-a3b-q4"
#docker volume inspect "$MODEL_VOLUME" >/dev/null 2>&1 || docker volume create "$MODEL_VOLUME" >/dev/null
echo "Installing $MODEL into Docker volume $MODEL_VOLUME..."
docker run --rm -it -e GUFO_MODELS_DIR=/models -v "$MODEL_VOLUME:/models" "$IMAGE" gufo model install "$MODEL"
echo "Model installation finished."
