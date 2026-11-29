# Kubernetes (Talos)

Cluster `homelab` sobre Talos Linux, en VMs de Proxmox creadas por Terraform desde el ISO de Talos.

| Nodo (Talos) | VM (Terraform) | ID | Nodo Proxmox | IP | Disco de datos |
| --- | --- | --- | --- | --- | --- |
| `talos-cp-1` | `talos-cp-01` | 120 | pve02 | 192.168.1.61 | — |
| `talos-cp-2` | `talos-cp-02` | 122 | pve03 | 192.168.1.63 | — |
| `talos-cp-3` | `talos-cp-03` | 124 | pve01 | 192.168.1.64 | — |
| `talos-worker-1` | `talos-worker-01` | 121 | pve02 | 192.168.1.62 | 50 GB (`scsi1`) |
| `talos-worker-2` | `talos-worker-02` | 123 | pve03 | 192.168.1.65 | 50 GB (`scsi1`) |
| `talos-worker-3` | `talos-worker-03` | 125 | pve01 | 192.168.1.66 | 50 GB (`scsi1`) |

- Endpoint del API: `https://192.168.1.60:6443`. La `192.168.1.60` es una VIP de capa 2 (`Layer2VIPConfig`) sobre `ens18` de los control planes.
- Disco de instalación: `/dev/sda`.
- Disco de datos de los workers: `/dev/sdb`, montado en `/var/mnt/longhorn` para Longhorn (en Helm: `defaultSettings.defaultDataPath=/var/mnt/longhorn`).
- Gateway: `192.168.1.1`.

## Estructura

```text
talos/
├── generate.sh                  # genera las configuraciones
├── schematic.yaml               # extensiones de la imagen (Image Factory)
├── patches/
│   ├── common.yaml              # elimina el HostnameConfig generado
│   └── longhorn-volume.yaml     # workers: UserVolumeConfig que formatea y monta /dev/sdb
├── nodes/
│   ├── cp-1.yaml                # hostname, IP y VIP de cada control plane
│   ├── cp-2.yaml
│   ├── cp-3.yaml
│   ├── worker-1.yaml            # hostname e IP de cada worker
│   ├── worker-2.yaml
│   └── worker-3.yaml
├── secrets.yaml                 # NO versionado
└── _out/                        # NO versionado: configs, talosconfig, kubeconfig
```

## Imagen de Talos (schematic)

`schematic.yaml` documenta las extensiones de la imagen:

- `siderolabs/iscsi-tools`: `iscsid` / `iscsiadm`, requerido por Longhorn.
- `siderolabs/util-linux-tools`: `fstrim`, requerido por Longhorn.

El installer se obtiene en [factory.talos.dev](https://factory.talos.dev): misma versión de Talos y misma plataforma que el ISO, con esas extensiones marcadas. La URL resultante (`factory.talos.dev/...-installer/<ID>:v1.x.y`) va en la variable `INSTALL_IMAGE` de `generate.sh`. Si `INSTALL_IMAGE` está vacía, el script se detiene con un error.

Para agregar una extensión: añadirla a `schematic.yaml`, generar un installer nuevo en Image Factory, actualizar `INSTALL_IMAGE` y hacer upgrade de los nodos.

## Generar configuraciones

```bash
./talos/generate.sh
```

El script:

1. Ejecuta `talosctl gen config` con `secrets.yaml` (así las configuraciones regeneradas siguen siendo válidas para el mismo cluster) y con `--install-image "$INSTALL_IMAGE"`.
2. Para cada `nodes/cp-*.yaml` aplica `patches/common.yaml` y el archivo del nodo sobre `controlplane.yaml`.
3. Para cada `nodes/worker-*.yaml` aplica `patches/common.yaml`, `patches/longhorn-volume.yaml` y el archivo del nodo sobre `worker.yaml`. No hace falta montar `/var/mnt/longhorn` en el kubelet: Talos (v1.14) propaga los user volumes al contenedor del kubelet automáticamente.
4. Deja el resultado en `_out/<nodo>.yaml`.

## Upgrade / aplicar cambios

Hacerlo después del `terraform apply`, para que el disco `sdb` ya exista en los workers. Un nodo a la vez, esperando a que cada uno vuelva a `Ready` antes de pasar al siguiente.

```bash
./talos/generate.sh

# Ejemplo con talos-worker-1 (repetir con 192.168.1.65 y 192.168.1.66)
talosctl -n 192.168.1.62 apply-config -f talos/_out/worker-1.yaml
talosctl -n 192.168.1.62 upgrade --image "<INSTALL_IMAGE>"   # reinicia el nodo

# Verificar
talosctl -n 192.168.1.62 get extensions      # iscsi-tools y util-linux-tools
talosctl -n 192.168.1.62 get volumestatus    # u-longhorn en ready
kubectl get nodes
```

Los control planes también quedan con el installer nuevo en su configuración, pero solo cambia algo cuando se les hace upgrade.

## Agregar un nodo

1. VM nueva en `local.vms` de `machines.tf` con `iso = "local:iso/talosOs.iso"` y `cloud_init = false`. Para un worker con Longhorn, agregar `data_disk_size = 50`.
2. Archivo `talos/nodes/<nombre>.yaml` con `HostnameConfig` y `LinkConfig` (siguiendo `worker-1.yaml`).
3. Ejecutar `generate.sh` y aplicar la configuración generada al nodo.

## Secretos

`secrets.yaml` es imprescindible para regenerar las configuraciones del cluster. Respaldarlo según [secretos-y-respaldos.md](secretos-y-respaldos.md).
