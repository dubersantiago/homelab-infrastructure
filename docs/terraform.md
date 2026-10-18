# Terraform

## Estructura

```text
terraform/
├── modules/
│   ├── proxmox-lxc/     # un contenedor LXC
│   └── proxmox-vm/      # una VM (ISO o plantilla, con o sin cloud-init)
└── proxmox/             # raíz que ejecuta Jenkins
    ├── backend.tf       # dónde vive el state
    ├── machines.tf      # mapas de LXC y VMs
    ├── outputs.tf       # vm_ips
    ├── provider.tf      # bpg/proxmox ~> 0.80
    └── variables.tf
```

- Provider: [`bpg/proxmox`](https://registry.terraform.io/providers/bpg/proxmox) `~> 0.80`.
- Las máquinas se definen en **mapas** (`local.lxc_containers` y `local.vms`) y los módulos se instancian con `for_each`. Agregar una máquina es agregar una entrada, sin repetir bloques.

## Módulo `proxmox-vm`

Según los valores que recibe:

| Variable | Si es `null` | Si tiene valor |
| --- | --- | --- |
| `iso_file_id` | No monta ISO | Monta el ISO en `ide3` y arranca primero del disco (`scsi0`) |
| `template_vm_id` | VM desde cero | Clona esa plantilla |
| `ip_address` | Sin cloud-init | Crea el bloque `initialization` (cloud-init) con IP, gateway, usuario y llave |

Otros valores por defecto: usuario `debian`, datastore `local-lvm`, bridge `vmbr0`, `qemu-guest-agent` desactivado.

Protecciones:

- `prevent_destroy = true`: Terraform se niega a destruir la VM.
- `migrate = true`: cambiar `node_name` migra la VM en vez de recrearla.
- `ignore_changes = [cdrom]`.

## Módulo `proxmox-lxc`

Crea un contenedor con hostname, IP fija (formato CIDR), contraseña root, template, CPU, RAM y disco. También tiene `prevent_destroy = true`.

## Agregar una VM con cloud-init

En `local.vms` de `machines.tf`:

```hcl
    NUEVA-VM = {
      node_name  = "pve01"
      vm_id      = 140                     # libre en todo el cluster
      cores      = 2
      memory     = 2048
      disk_size  = 20
      iso        = null
      template   = 9000                    # 9000 en pve01, 9001 en pve02
      cloud_init = true
      ip         = "192.168.1.XX"          # sin máscara
      ssh_key    = var.vm_ssh_public_key
    }
```

- `ip` va **sin** máscara. El bloque `module "vm"` le agrega `/24` al pasarla al módulo, porque el provider exige formato CIDR:

  ```hcl
  ip_address = each.value.cloud_init ? "${each.value.ip}/24" : null
  ```

- La plantilla debe estar en el **mismo nodo** que la VM.
- Con `cloud_init = false` (Talos), `ip` es solo informativa y la IP se configura dentro del sistema operativo.

## Agregar un contenedor LXC

1. Entrada en `local.lxc_containers` y su contraseña en `local.lxc_passwords` (ver `cloudflare` y `tailscale` en `machines.tf`).
2. Variables nuevas en `variables.tf` y valores en el `.tfvars`.
3. En LXC, la IP va **con** máscara (`192.168.1.XX/24`).

## Variables (`terraform.tfvars`)

El archivo no se versiona (`*.tfvars` está en `.gitignore`). Variables que espera `terraform/proxmox/variables.tf`:

| Variable | Sensible |
| --- | --- |
| `proxmox_endpoint` | No |
| `proxmox_api_token` | **Sí** |
| `proxmox_node`, `proxmox_datastore`, `proxmox_bridge` | No |
| `network_gateway` | No |
| `cloudflare_vm_id`, `cloudflare_ip` | No |
| `cloudflare_root_password` | **Sí** |
| `debian_template` | No |
| `talos_cp_01_ip`, `talos_worker_01_ip` | No |
| `vm_ssh_public_key` | No (es la llave pública) |
| `tailscale_ip` | No |
| `tailscale_root_password` | **Sí** |

Dónde viven las copias y cómo recuperarlas: [secretos-y-respaldos.md](secretos-y-respaldos.md).

Para trabajar en local, el archivo va en `terraform/proxmox/terraform.tfvars` (Terraform lo carga solo y git lo ignora). Comprobarlo con:

```bash
git check-ignore -v terraform/proxmox/terraform.tfvars
```

Cada vez que cambie una variable hay que actualizar las tres copias: archivo local, Bitwarden y el credential `vars terraform` de Jenkins.

## State

```hcl
backend "local" {
  path = "/var/lib/jenkins/terraform-state/homelab/terraform.tfstate"
}
```

El state vive **solo** en el servidor de Jenkins y contiene secretos en texto plano. Respaldo manual en [secretos-y-respaldos.md](secretos-y-respaldos.md).

*Pendiente (sin decidir):* mover el state a un backend remoto. La propuesta evaluada es Cloudflare R2 con el backend `s3`, porque queda fuera del homelab; MinIO dentro del homelab no protege contra la pérdida de los nodos.

## Reemplazar una VM (por ejemplo, de ISO a plantilla)

Cambiar `iso`/`template` obliga a recrear la VM. Eso choca con `prevent_destroy` y con el *Safety Check* de Jenkins, que aborta si el plan contiene `will be destroyed` o `must be replaced`. Procedimiento:

1. Respaldar lo que haya en la VM.
2. Borrar la VM desde la interfaz de Proxmox.
3. Push de los cambios y ejecutar el pipeline. El plan debe mostrar `1 to add, 0 to destroy`.
4. Si el plan aún muestra reemplazo o error de `prevent_destroy`, sacar la VM del state en el servidor de Jenkins y repetir:

   ```bash
   cd /var/lib/jenkins/workspace/<JOB>/terraform/proxmox
   sudo -u jenkins terraform state rm 'module.vm["NOMBRE-VM"]'
   ```
