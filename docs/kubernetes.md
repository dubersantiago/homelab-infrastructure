# Kubernetes (Talos)

Cluster `homelab` sobre Talos Linux, en VMs de Proxmox creadas por Terraform desde el ISO de Talos.

| Nodo (Talos) | VM (Terraform) | ID | Nodo Proxmox | IP |
| --- | --- | --- | --- | --- |
| `talos-cp-1` | `talos-cp-01` | 120 | pve02 | 192.168.1.61 |
| `talos-worker-1` | `talos-worker-01` | 121 | pve02 | 192.168.1.62 |

- Endpoint del API: `https://192.168.1.60:6443`. La `192.168.1.60` es una VIP de capa 2 (`Layer2VIPConfig`) sobre `ens18` del control plane.
- Disco de instalación: `/dev/sda`.
- Gateway: `192.168.1.1`.

## Estructura

```text
talos/
├── generate.sh          # genera las configuraciones
├── patches/
│   └── common.yaml      # elimina el HostnameConfig generado
├── nodes/
│   ├── cp-1.yaml        # hostname, IP y VIP del control plane
│   └── worker-1.yaml    # hostname e IP del worker
├── secrets.yaml         # NO versionado
└── _out/                # NO versionado: configs, talosconfig, kubeconfig
```

## Generar configuraciones

```bash
./talos/generate.sh
```

El script:

1. Ejecuta `talosctl gen config` con `secrets.yaml` (así las configuraciones regeneradas siguen siendo válidas para el mismo cluster).
2. Para cada `nodes/cp-*.yaml` aplica `patches/common.yaml` y el archivo del nodo sobre `controlplane.yaml`.
3. Hace lo mismo con `nodes/worker-*.yaml` sobre `worker.yaml`.
4. Deja el resultado en `_out/<nodo>.yaml`.

## Agregar un nodo

1. VM nueva en `local.vms` de `machines.tf` con `iso = "local:iso/talosOs.iso"` y `cloud_init = false`.
2. Archivo `talos/nodes/<nombre>.yaml` con `HostnameConfig` y `LinkConfig` (siguiendo `worker-1.yaml`).
3. Ejecutar `generate.sh` y aplicar la configuración generada al nodo.

## Secretos

`secrets.yaml` es imprescindible para regenerar las configuraciones del cluster. Respaldarlo según [secretos-y-respaldos.md](secretos-y-respaldos.md).
