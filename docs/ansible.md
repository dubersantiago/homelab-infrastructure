# Ansible

Configura las VMs después de que Terraform las crea.

## Estructura

```text
ansible/
├── ansible.cfg
├── requirements.yml          # colecciones necesarias
├── inventory/
│   └── hosts.yml             # hosts y grupos
├── playbooks/
│   └── site.yml              # playbook principal
└── roles/
    └── common/               # configuración base de todas las VMs
```

Todos los comandos se ejecutan **desde `ansible/`**, para que se cargue `ansible.cfg`.

## Acceso a las VMs

Las VMs con cloud-init se crean con:

- Usuario: `debian`, con sudo sin contraseña.
- Llave: la pública de `~/.ssh/homelab_ed25519` (variable `vm_ssh_public_key` de Terraform).

## Inventario

Grupos por función; cada grupo recibe sus roles en `site.yml`.

```yaml
all:
  vars:
    ansible_user: debian
  children:
    databases:
      hosts:
        vm-db:
          ansible_host: 192.168.1.80
    minecraft:
      hosts:
        vm-minecraft:
          ansible_host: 192.168.1.70
```

## Configuración (`ansible.cfg`)

```ini
[defaults]
inventory = inventory/hosts.yml
roles_path = roles
private_key_file = ~/.ssh/homelab_ed25519
host_key_checking = False
interpreter_python = auto_silent

[ssh_connection]
pipelining = True
```

- `private_key_file` es para ejecutarlo desde el portátil. En Jenkins se reemplaza con `--private-key`.
- `host_key_checking = False` porque las VMs se recrean y cambian su llave de host. Es aceptable en el homelab.

## Colecciones

Una colección es un paquete de módulos con el formato `namespace.coleccion` (por ejemplo `community.general.ufw`). `ansible-core` solo trae `ansible.builtin`; el rol `common` usa `community.general.timezone` y `community.general.ufw`, por eso están en `requirements.yml`:

```bash
ansible-galaxy collection install -r requirements.yml
```

## Playbook `site.yml`

1. Espera a que todas las VMs respondan por SSH (`wait_for_connection`, hasta 300 s). Necesario cuando se ejecuta justo después del `apply`.
2. Aplica el rol `common` a todas.

## Rol `common`

1. Espera a que cloud-init termine (evita conflictos con el lock de `apt`).
2. Instala paquetes base: `curl`, `vim`, `htop`, `ufw`, `acl`, `ca-certificates`.
3. Zona horaria `America/Bogota`.
4. Permite SSH (22/tcp) en ufw **antes** de activarlo.
5. Activa ufw.

`acl` hace falta para que `become_user` funcione con usuarios sin privilegios (por ejemplo `postgres`).

## Ejecutar

```bash
cd ansible
ansible-galaxy collection install -r requirements.yml

ansible all -m ping                       # conectividad SSH
ansible all -m command -a whoami --become # sudo (debe responder root)
ansible-playbook playbooks/site.yml

# Solo un grupo
ansible-playbook playbooks/site.yml --limit minecraft
```

Si `ping` falla, el problema es SSH (IP, usuario o llave). Si falla `whoami --become`, el usuario no tiene sudo.

## Pendiente en el repo

- [ ] `inventory/hosts.yml`: cambiar `ansible_user: <USUARIO_SSH>` por `debian`.
- [ ] `ansible.cfg`: agregar `private_key_file = ~/.ssh/homelab_ed25519`.
- [ ] `roles/common/tasks/main.yml`: con las plantillas cloud-init ya no hace falta comprobar si cloud-init existe. Además, `cloud-init status --wait` devuelve código `2` cuando termina con advertencias, y eso no debe fallar el playbook:

  ```yaml
  - name: Esperar a que cloud-init termine
    ansible.builtin.command: cloud-init status --wait
    register: cloud_init
    changed_when: false
    failed_when: cloud_init.rc not in [0, 2]
  ```

## Próximos roles

- [ ] `minecraft`: Java 21, usuario de servicio, `server.jar`, servicio systemd, puerto 25565. La VM tiene 2 GB de RAM, así que el servidor debe usar alrededor de 1.5 GB. Tipo de servidor (vanilla, Paper…) por decidir.
- [ ] Base de datos: motor por decidir.
