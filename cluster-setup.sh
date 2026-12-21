#!/usr/bin/env bash
set -euo pipefail

declare -A nodes
nodes[desktop-control-plane]="1 4g"
nodes[desktop-worker]="2 8g"
nodes[desktop-worker2]="1.5 6g"
nodes[desktop-worker3]="1.5 6g"

for node in "${!nodes[@]}"; do
  read -r cpu mem <<< "${nodes["$node"]}"
  docker update --cpus="$cpu" --memory="$mem" --memory-swap="$mem" "$node"
  docker inspect -f "CPU {{.HostConfig.NanoCpus}} Memory {{.HostConfig.Memory}}" "$node"
done
