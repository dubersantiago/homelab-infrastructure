# Arquitectura

## Responsabilidades

```text
Git (este repo)
    │
    ▼
Jenkins ──► Terraform ──► Proxmox ──► VMs / LXC
                                         │
                                         ▼
                                      Ansible ──► configuración de cada máquina
```

| Herramienta | Responsabilidad |
| --- | --- |
| Proxmox | Virtualización (cluster de dos nodos: `pve01`, `pve02`) |
| Terraform | Crear VMs y contenedores LXC en Proxmox |
| Jenkins | Ejecutar Terraform con plan, revisión y aprobación manual |
| Ansible | Configurar el sistema operativo y los servicios de las VMs |
| Talos | Sistema operativo de los nodos de Kubernetes |

Las aplicaciones de Kubernetes van en un repositorio GitOps separado, no en este.

## Red

Red local `192.168.1.0/24`, gateway `192.168.1.1`. El homelab no tiene IP pública: los servicios se exponen con un túnel de Cloudflare y el acceso remoto a la red es con Tailscale.

## Inventario de máquinas

| Nombre (Terraform) | Tipo | ID | Nodo | IP | Arranque | Uso |
| --- | --- | --- | --- | --- | --- | --- |
| `cloudflare` | LXC | 110 | pve01 | `var.cloudflare_ip` | Template Debian | Túnel de Cloudflare |
| `tailscale` | LXC | 111 | pve01 | `var.tailscale_ip` | Template Debian | Subnet router de Tailscale |
| `talos-cp-01` | VM | 120 | pve02 | 192.168.1.61 | ISO Talos | Control plane Kubernetes |
| `talos-worker-01` | VM | 121 | pve02 | 192.168.1.62 | ISO Talos | Worker Kubernetes |
| `VM-Database` | VM | 130 | pve01 | 192.168.1.80 | Plantilla 9000 (cloud-init) | Base de datos |
| `VM-Minecraft` | VM | 101 | pve02 | 192.168.1.70 | Plantilla 9001 (cloud-init) | Servidor de Minecraft |
| `debian13-cloud` | Plantilla | 9000 | pve01 | — | — | Base para VMs en pve01 |
| `debian13-cloud` | Plantilla | 9001 | pve02 | — | — | Base para VMs en pve02 |

Otras direcciones:

| IP | Uso |
| --- | --- |
| 192.168.1.1 | Gateway |
| 192.168.1.60 | VIP del API de Kubernetes (`https://192.168.1.60:6443`) |

Las IPs de los nodos Talos las define la configuración de Talos (`talos/nodes/`), no Terraform. Las IPs de las VMs con cloud-init sí las aplica Terraform.

## Flujo para una VM nueva

1. Agregar la entrada en `terraform/proxmox/machines.tf` (ver [terraform.md](terraform.md)).
2. Push → Jenkins ejecuta plan → revisión → aprobación → apply.
3. Cloud-init configura IP, usuario `debian` y llave SSH.
4. Agregar la VM al inventario de Ansible y ejecutar el playbook (ver [ansible.md](ansible.md)).
