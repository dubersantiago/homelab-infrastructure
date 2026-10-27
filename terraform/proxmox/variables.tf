variable "proxmox_endpoint" {
  description = "URL de la API de Proxmox"
  type        = string
}

variable "proxmox_api_token" {
  description = "Token de API de Proxmox"
  type        = string
  sensitive   = true
}

variable "proxmox_node" {
  description = "Nodo de Proxmox donde se creará el contenedor"
  type        = string
}

variable "proxmox_datastore" {
  description = "Datastore utilizado para el contenedor"
  type        = string
}

variable "proxmox_bridge" {
  description = "Bridge de red de Proxmox"
  type        = string
}

variable "network_gateway" {
  description = "Gateway de la red local"
  type        = string
}

variable "cloudflare_vm_id" {
  description = "ID del contenedor de Cloudflare"
  type        = number
}

variable "cloudflare_ip" {
  description = "IP del contenedor de Cloudflare"
  type        = string
}

variable "cloudflare_root_password" {
  description = "Contraseña root del contenedor Cloudflare"
  type        = string
  sensitive   = true
}

variable "debian_template" {
  description = "Template Debian utilizado para el contenedor"
  type        = string
}

variable "talos_cp_01_ip" {
  description = "IP de talos-cp-01 (se configura en Talos, no en Terraform)"
  type        = string
}

variable "talos_cp_02_ip" {
  description = "IP de talos-cp-02 (se configura en Talos, no en Terraform)"
  type        = string
}

variable "talos_cp_03_ip" {
  description = "IP de talos-cp-02 (se configura en Talos, no en Terraform)"
  type        = string
  default     = null
}

variable "talos_worker_01_ip" {
  description = "IP de talos-worker-01 (se configura en Talos, no en Terraform)"
  type        = string
  default     = null
}

variable "talos_worker_02_ip" {
  description = "IP de talos-worker-02 (se configura en Talos, no en Terraform)"
  type        = string
  default     = null
}

variable "talos_worker_03_ip" {
  description = "IP de talos-worker-02 (se configura en Talos, no en Terraform)"
  type        = string
  default     = null
}

variable "vm_ssh_public_key" {
  description = "Llave SSH pública que cloud-init instala en las VMs"
  type        = string
}

variable "tailscale_ip" {
  description = "IP del contenedor de Tailscale en formato CIDR"
  type        = string
}

variable "tailscale_root_password" {
  description = "Contraseña root del contenedor de Tailscale"
  type        = string
  sensitive   = true
}