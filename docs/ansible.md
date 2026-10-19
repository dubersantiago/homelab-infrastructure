# Ansible

Configura las VMs después de que Terraform las crea.

## Estructura

```text
ansible/
├── ansible.cfg
├── requirements.yml          # colecciones necesarias
├── inventory/
│   ├── hosts.yml             # hosts y grupos
│   └── group_vars/
│       └── minecraft.yml     # variables del grupo minecraft
├── playbooks/
│   └── site.yml              # playbook principal
└── roles/
    ├── common/               # configuración base de todas las VMs
    └── minecraft/            # servidor de Minecraft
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

## Rol `minecraft`

Se aplica al grupo `minecraft` (`vm-minecraft`, 192.168.1.70).

1. Valida que `minecraft_jar_url` tenga valor y que `minecraft_eula` sea `true`; si no, falla antes de tocar la VM.
2. Instala Java (`openjdk-25-jre-headless`: Minecraft 26.x necesita Java 25).
3. Crea el usuario de servicio `minecraft` (sin shell) y el directorio `/opt/minecraft`.
4. Descarga el jar con su nombre original (por ejemplo `paper-26.3-12.jar`) y apunta `server.jar` a él con un symlink. Al cambiar la URL se descarga la versión nueva y el servicio se reinicia.
5. Escribe `eula.txt` y las claves de `minecraft_properties` en `server.properties` (las demás las genera el servidor).
6. Instala el servicio systemd `minecraft`, abre 25565/tcp en ufw y arranca el servicio.

### Variables (`inventory/group_vars/minecraft.yml`)

| Variable | Por defecto | Uso |
| --- | --- | --- |
| `minecraft_jar_url` | `""` | URL del jar. **Obligatoria** |
| `minecraft_jar_checksum` | `""` | Opcional, formato `sha256:<hash>` |
| `minecraft_eula` | `false` | Debe ser `true` (EULA de Mojang) |
| `minecraft_memory` | `1280M` | Heap de Java (`-Xms`/`-Xmx`). La VM tiene 2 GB |
| `minecraft_java_package` | `openjdk-25-jre-headless` | Paquete de Java |
| `minecraft_port` | `25565` | Puerto del servidor |
| `minecraft_properties` | motd, max-players, view-distance, simulation-distance, online-mode | Claves de `server.properties` |

La opción sugerida es **Paper**, porque consume menos recursos que vanilla con 2 GB de RAM (*sin confirmar*). El rol funciona con cualquier jar que se ejecute con `java -jar server.jar nogui`, así que cambiar de servidor solo implica cambiar la URL.

### Actualizar de versión

Cambiar `minecraft_jar_url` por la URL nueva y ejecutar:

```bash
ansible-playbook playbooks/site.yml --limit minecraft
```

### Operación

```bash
ssh debian@192.168.1.70
sudo systemctl status minecraft
sudo journalctl -u minecraft -f      # consola del servidor
```

## Próximos roles

- [ ] Base de datos (MySQL) para `vm-db`.
- [ ] Respaldo del mundo de Minecraft (`/opt/minecraft`).
