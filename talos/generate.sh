#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

CLUSTER_NAME="homelab"
CLUSTER_ENDPOINT="https://192.168.1.60:6443"

# Installer de Image Factory con las extensiones de schematic.yaml
INSTALL_IMAGE="factory.talos.dev/metal-installer/613e1592b2da41ae5e265e8789429f22e121aab91cb4deb6bc3c0b6262961245:v1.14.2"

if [[ -z "$INSTALL_IMAGE" ]]; then
  echo "ERROR: define INSTALL_IMAGE (installer de factory.talos.dev) en generate.sh" >&2
  exit 1
fi

# Base común (sin patches)
talosctl gen config "$CLUSTER_NAME" "$CLUSTER_ENDPOINT" \
  --with-secrets secrets.yaml \
  --install-disk /dev/sda \
  --install-image "$INSTALL_IMAGE" \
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
    --patch @patches/longhorn-kubelet.yaml \
    --patch @patches/longhorn-volume.yaml \
    --patch @"$f" \
    -o "_out/$name.yaml"
done

echo "Configs generadas en _out/"