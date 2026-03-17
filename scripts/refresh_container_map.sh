#!/usr/bin/env bash
set -euo pipefail

STACK_DIR="${1:-$HOME/docker-logs-stack}"
MAP_FILE="$STACK_DIR/fluent-bit/container_map.txt"

mkdir -p "$STACK_DIR/fluent-bit"
docker ps -a --no-trunc --format '{{.ID}} {{.Names}}' > "$MAP_FILE"

echo "Updated: $MAP_FILE"
wc -l "$MAP_FILE"
