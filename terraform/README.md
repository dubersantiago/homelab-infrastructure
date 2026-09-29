# terraform

Aprovisionamiento de infraestructura del homelab.

- `proxmox/`: recursos sobre Proxmox (contenedores LXC y VMs). Es la carpeta que ejecuta el `Jenkinsfile`.

Los `.tfvars` no se versionan; Jenkins los inyecta desde un credential.
