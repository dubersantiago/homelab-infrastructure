# Jenkins

Jenkins ejecuta Terraform desde el `Jenkinsfile` de la raíz del repo. Está expuesto a internet con su dominio a través del túnel de Cloudflare.

## Stages

```text
Checkout
   ↓
Terraform Init        (terraform/proxmox)
   ↓
Terraform Format      fmt -check -recursive
   ↓
Terraform Validate
   ↓
Terraform Plan        -out=tfplan  +  tfplan.txt
   ↓
Safety Check          aborta si hay "will be destroyed" o "must be replaced"
   ↓
Archive Terraform Plan
   ↓
Approval              input manual: "Aplicar"
   ↓
Terraform Apply       apply tfplan
```

- El `apply` usa exactamente el plan que se revisó (`tfplan`).
- El *Safety Check* impide destruir o reemplazar recursos desde el pipeline. Para reemplazar una VM a propósito, ver el procedimiento en [terraform.md](terraform.md).

## Credentials

| ID | Tipo | Uso |
| --- | --- | --- |
| `vars terraform` | Secret file | El `terraform.tfvars`. Se copia al workspace en Plan y Apply y se borra al terminar (`trap ... EXIT`) |

*Pendientes:*

| ID (propuesto) | Tipo | Uso |
| --- | --- | --- |
| `homelab-ssh` | SSH Username with private key | Llave privada `homelab_ed25519` para el stage de Ansible |

## Actualizar el `.tfvars`

**Manage Jenkins → Credentials →** `vars terraform` **→ Update** y subir el archivo nuevo.

## Ver el contenido de un credential (recuperación)

Si se pierde la copia local del `.tfvars`, se puede leer desde **Manage Jenkins → Script Console** (requiere ser administrador):

```groovy
import com.cloudbees.plugins.credentials.CredentialsProvider
import org.jenkinsci.plugins.plaincredentials.FileCredentials
import jenkins.model.Jenkins

CredentialsProvider.lookupCredentials(FileCredentials, Jenkins.instance, null, null)
  .findAll { it.id == 'vars terraform' }
  .each { println it.content.text }
```

El resultado contiene secretos: copiarlo directo a su destino y no pegarlo en otro lado.

## Pendiente: stage de Ansible

Después de `Terraform Apply`, un stage que ejecute `ansible-playbook playbooks/site.yml` desde `ansible/` con el credential `homelab-ssh`. El agente de Jenkins necesita tener Ansible instalado.
