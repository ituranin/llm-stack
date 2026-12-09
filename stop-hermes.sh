#!/usr/bin/env bash
set -Eeuo pipefail
CONTAINER="hermes-agent"
if docker container inspect "$CONTAINER" >/dev/null 2>&1; then docker stop "$CONTAINER"; echo "Hermes stopped; data and projects are preserved."; else echo "Hermes container is not present."; fi
