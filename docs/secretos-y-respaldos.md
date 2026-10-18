# Secretos y respaldos

Ningún secreto se versiona. Este documento dice **dónde** vive cada uno, no su valor.

## Regla

Todo secreto debe tener al menos **dos copias en lugares distintos**. Jenkins no puede ser la única copia: si se pierde su VM, se pierde el secreto.

El gestor de contraseñas es **Bitwarden** (plan gratuito personal). Los secretos de texto se guardan como notas, porque los archivos adjuntos son de pago.

> Si se olvida la contraseña maestra de Bitwarden no hay forma de recuperar lo guardado.

## Inventario de secretos

| Secreto | Copia principal | Respaldo | Usado por |
| --- | --- | --- | --- |
| `terraform.tfvars` (token de Proxmox, contraseñas root de los LXC) | Credential `vars terraform` en Jenkins | Bitwarden + `terraform/proxmox/terraform.tfvars` local | Terraform |
| Llave privada `~/.ssh/homelab_ed25519` | Portátil | Bitwarden | SSH y Ansible (y Jenkins, pendiente) |
| `talos/secrets.yaml` | Carpeta local `talos/` (ignorada por git) | **Pendiente: Bitwarden** | `talos/generate.sh` |
| `talos/_out/talosconfig`, `talos/_out/kubeconfig` | Carpeta local `talos/_out/` (ignorada por git) | Se regeneran con `generate.sh` y `secrets.yaml` | `talosctl`, `kubectl` |
| State de Terraform | Servidor de Jenkins | Copia manual cifrada | Terraform |

La llave **pública** (`homelab_ed25519.pub`) no es secreta. Va en `vm_ssh_public_key` y cloud-init la instala en las VMs.

## Llave SSH del homelab

Se generó una sola vez en el portátil:

```bash
ssh-keygen -t ed25519 -C "homelab-ansible" -f ~/.ssh/homelab_ed25519
```

Sin passphrase, porque Jenkins la usará sin nadie presente. Por eso la privada debe protegerse: quien la tenga entra a todas las VMs.

## Recuperar el `.tfvars` desde Jenkins

Ver la sección *Ver el contenido de un credential* en [jenkins.md](jenkins.md).

## Respaldar el state de Terraform

El state contiene secretos en texto plano. En el servidor de Jenkins:

```bash
sudo cp /var/lib/jenkins/terraform-state/homelab/terraform.tfstate ~/tfstate-backup.json
```

Guardar la copia **cifrada** (por ejemplo con `age` o `gpg`) fuera del servidor, y la contraseña del cifrado en Bitwarden.

*Pendiente:* backend remoto para el state (ver [terraform.md](terraform.md#state)).

## Verificar que nada sensible está en git

```bash
git ls-files talos/
git log --all --oneline -- talos/secrets.yaml talos/_out/
git check-ignore -v terraform/proxmox/terraform.tfvars
```

`.gitignore` ya excluye: `*.tfvars`, `*.tfstate`, `*.tfplan`, `.env`, `*.pem`, `*.key`, llaves de age/SOPS, `.ssh/`, y en `talos/`: `secrets.yaml` y `_out/`.

## Plantilla sin secretos (opcional)

Para saber qué variables hacen falta si se pierde el `.tfvars`:

```bash
cp terraform/proxmox/terraform.tfvars terraform/proxmox/terraform.tfvars.example
# reemplazar todos los valores sensibles por "CAMBIAR" y hacer commit del .example
```
