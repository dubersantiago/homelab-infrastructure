variable "proxmox_api_token" {
  description = "API Token de Proxmox para terraform"
  type        = string
  sensitive   = true
}

variable "proxmox_endpoint" {
  description = "Endpoint de proxmox"
  type        = string
}

variable "cloudflare_root_password" {
  description = "Contraseña de root del contenedor Cloudflare"
  type        = string
  sensitive   = true
}

variable "cloudflare_ip" {
  description = "IP del contenedor de Cloudflare"
  type        = string
}

