#!/usr/bin/env bash
set -euo pipefail

declare -A nodes
nodes[desktop-control-plane]="1 4g"
nodes[desktop-worker]="2 8g"
nodes[desktop-worker2]="1.5 6g"
nodes[desktop-worker3]="1.5 6g"

declare -A namespaces
namespaces[desktop-worker]="system"
namespaces[desktop-worker2]="tenant-a"
namespaces[desktop-worker3]="tenant-b"

for node in "${!nodes[@]}"; do
  read -r cpu mem <<< "${nodes["$node"]}"
  docker update --cpus="$cpu" --memory="$mem" --memory-swap="$mem" "$node"
  docker inspect -f "CPU {{.HostConfig.NanoCpus}} Memory {{.HostConfig.Memory}}" "$node"
done

for node in "${!namespaces[@]}"; do
  value="${namespaces["$node"]}"
  kubectl taint node "$node" "tenant=$value:NoSchedule" --overwrite
done
