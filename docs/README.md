# docs

Documentación de la infraestructura del homelab. Cada archivo describe lo que **está en el repositorio** y marca como *pendiente* lo que todavía no está implementado o verificado.

| Documento | Contenido |
| --- | --- |
| [arquitectura.md](arquitectura.md) | Visión general, nodos, máquinas, IPs y flujo Terraform → Ansible |
| [proxmox.md](proxmox.md) | Nodos, plantillas cloud-init y ajustes manuales en los hosts |
| [terraform.md](terraform.md) | Estructura, módulos, cómo agregar VMs/LXC, cloud-init y reemplazo de VMs |
| [jenkins.md](jenkins.md) | Pipeline, stages, credentials y protecciones |
| [ansible.md](ansible.md) | Estructura, inventario, roles y cómo ejecutarlo |
| [secretos-y-respaldos.md](secretos-y-respaldos.md) | Dónde vive cada secreto, cómo recuperarlo y qué respaldar |
| [tailscale.md](tailscale.md) | Contenedor de Tailscale como subnet router para acceso remoto |
| [kubernetes.md](kubernetes.md) | Cluster Kubernetes sobre Talos: generación de configuraciones |

## Pendientes generales

- [x] Ajustar el inventario de Ansible al usuario de cloud-init (`debian`) y a la llave `~/.ssh/homelab_ed25519` (ver [ansible.md](ansible.md)).
- [ ] Recrear `VM-Database` y `VM-Minecraft` desde las plantillas cloud-init y verificar acceso SSH.
- [x] Rol de Ansible para Minecraft (falta definir la URL del jar y ejecutarlo).
- [ ] Rol de Ansible para la base de datos (MySQL).
- [ ] Stage de Ansible en el `Jenkinsfile`.
- [ ] Decidir dónde guardar el state de Terraform fuera del servidor de Jenkins (propuesta: Cloudflare R2).
