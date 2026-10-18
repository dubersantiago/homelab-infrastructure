# Tailscale

Contenedor LXC que funciona como **subnet router**: publica la red `192.168.1.0/24` en la tailnet para acceder al homelab desde fuera de casa.

| Dato | Valor |
| --- | --- |
| Terraform | `local.lxc_containers.tailscale` en `machines.tf` |
| ID | 111 |
| Nodo | pve01 |
| Recursos | 1 core, 512 MB RAM, 4 GB disco |
| IP | `var.tailscale_ip` (formato CIDR) |
| Contraseña root | `var.tailscale_root_password` |

## 1. Crear el contenedor

Lo crea el pipeline de Jenkins a partir de `machines.tf`. Las variables `tailscale_ip` y `tailscale_root_password` deben estar en el `.tfvars`.

## 2. Habilitar TUN (manual, en pve01)

Ver [proxmox.md](proxmox.md#tun-para-el-contenedor-de-tailscale-lxc-111). Sin esto Tailscale no arranca en un LXC sin privilegios.

## 3. Instalar y configurar

```bash
pct enter 111
```

Dentro del contenedor:

```bash
apt update && apt install -y curl
curl -fsSL https://tailscale.com/install.sh | sh

cat > /etc/sysctl.d/99-tailscale.conf <<'EOF'
net.ipv4.ip_forward = 1
net.ipv6.conf.all.forwarding = 1
EOF
sysctl -p /etc/sysctl.d/99-tailscale.conf

tailscale up --advertise-routes=192.168.1.0/24
```

Abrir el enlace que imprime `tailscale up` e iniciar sesión.

## 4. Aprobar la ruta

En la consola de Tailscale: **Machines → `tailscale` → Edit route settings** → activar `192.168.1.0/24`.

## 5. Cliente en el portátil (CachyOS)

```bash
sudo pacman -S tailscale
sudo systemctl enable --now tailscaled
sudo tailscale up --accept-routes
```

En Linux el cliente no acepta rutas si no se le pasa `--accept-routes`.

## Prueba

Desde una red externa (por ejemplo, datos móviles):

```bash
ssh -i ~/.ssh/homelab_ed25519 debian@192.168.1.80
```

## Si se recrea el contenedor

Repetir los pasos 2 a 4. La configuración de TUN y la instalación de Tailscale no las gestiona Terraform.
