#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

CLUSTER_NAME="homelab"
CLUSTER_ENDPOINT="https://192.168.1.60:6443"

# Base común (sin patches)
talosctl gen config "$CLUSTER_NAME" "$CLUSTER_ENDPOINT" \
  --with-secrets secrets.yaml \
  --install-disk /dev/sda \
  --output-dir _out \
  --force

# Por nodo: primero se borra el HostnameConfig generado, luego se aplica el del nodo
for f in nodes/cp-*.yaml; do
  name=$(basename "$f" .yaml)
  talosctl machineconfig patch _out/controlplane.yaml \
    --patch @patches/common.yaml \
    --patch @"$f" \
    -o "_out/$name.yaml"
done

for f in nodes/worker-*.yaml; do
  name=$(basename "$f" .yaml)
  talosctl machineconfig patch _out/worker.yaml \
    --patch @patches/common.yaml \
    --patch @"$f" \
    -o "_out/$name.yaml"
done

echo "Configs generadas en _out/"