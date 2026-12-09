#!/usr/bin/env bash
set -Eeuo pipefail
IMAGE="nousresearch/hermes-agent:latest"
DATA_DIR="/mnt/SSDDATA/hermes"
PROJECT_DIR="/mnt/SSDDATA/hermes-workspace"
NETWORK="llm-stack"
docker network inspect "$NETWORK" >/dev/null 2>&1 || docker network create "$NETWORK" >/dev/null
mkdir -p "$DATA_DIR" "$PROJECT_DIR"
chmod 700 "$DATA_DIR"
docker pull "$IMAGE"
echo "1. Initial Hermes setup"
docker run -it --rm --network "$NETWORK" -v "$DATA_DIR:/opt/data" -v "$PROJECT_DIR:/workspace" -w /workspace "$IMAGE" setup
echo
echo "2. Configure the Gufo model. Ensure ./serve-model.sh is running in another terminal."
echo "Use Custom endpoint: http://gufo:8080/v1 | API key: local | Model: qwen4-35b-a3b-q4 | Context: 65536"
docker run -it --rm --network "$NETWORK" -v "$DATA_DIR:/opt/data" -v "$PROJECT_DIR:/workspace" -w /workspace "$IMAGE" model
echo
echo "3. Configure Telegram"
docker run -it --rm --network "$NETWORK" -v "$DATA_DIR:/opt/data" -v "$PROJECT_DIR:/workspace" -w /workspace "$IMAGE" gateway setup
echo
echo "Hermes setup complete. Host projects: $PROJECT_DIR; container workspace: /workspace"
echo "Start with ./start-hermes.sh"
