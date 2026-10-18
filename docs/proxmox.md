# Proxmox

## Nodos

| Nodo | Almacenamiento de discos | Bridge |
| --- | --- | --- |
| `pve01` | `local-lvm` | `vmbr0` |
| `pve02` | `local-lvm` | `vmbr0` |

`local-lvm` es almacenamiento **local de cada nodo**. Por eso cada nodo necesita su propia plantilla: clonar entre nodos con almacenamiento local no funciona bien.

## Plantillas Debian 13 con cloud-init

| ID | Nodo | Nombre |
| --- | --- | --- |
| 9000 | pve01 | `debian13-cloud` |
| 9001 | pve02 | `debian13-cloud` |

Se crean con [`scripts/Templates-qm.sh`](../scripts/Templates-qm.sh), ejecutado como root en la shell del nodo. Antes de ejecutarlo, cambiar `id` por el ID del nodo (los IDs son únicos en todo el cluster).

Qué hace el script:

1. Descarga la imagen oficial `debian-13-genericcloud-amd64.qcow2` (ya trae cloud-init).
2. Crea la VM con red `virtio` en `vmbr0` y controlador `virtio-scsi-pci`.
3. Importa la imagen como disco `scsi0` en `local-lvm`. Debe ser `scsi0` porque el módulo de Terraform define el disco en esa interfaz; al clonar, Terraform lo agranda al `disk_size` de la VM.
4. Fija el arranque desde `scsi0` y convierte la VM en plantilla.

No se agrega el drive de cloud-init a la plantilla: lo crea Terraform al clonar (bloque `initialization` del módulo).

El usuario que crea cloud-init es `debian`, con sudo sin contraseña.

## Ajustes manuales (no gestionados por Terraform)

### TUN para el contenedor de Tailscale (LXC 111)

Tailscale necesita `/dev/net/tun`. Proxmox solo permite configurar dispositivos a `root@pam`, y Terraform usa un API token, así que se hace a mano en **pve01**:

```bash
cat >> /etc/pve/lxc/111.conf <<'EOF'
lxc.cgroup2.devices.allow: c 10:200 rwm
lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file
EOF

pct reboot 111
```

**Si el contenedor se recrea, hay que repetir este paso.** Detalles en [tailscale.md](tailscale.md).
