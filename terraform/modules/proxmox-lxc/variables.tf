variable "node_name" {
  description = "Nodo de Proxmox donde se crea el contenedor"
  type        = string
}

variable "vm_id" {
  description = "ID del contenedor en Proxmox"
  type        = number
}

variable "hostname" {
  description = "Hostname del contenedor"
  type        = string
}

variable "ip_address" {
  description = "IPv4 en formato CIDR"
  type        = string
}

variable "gateway" {
  description = "Gateway de la red"
  type        = string
}

variable "root_password" {
  description = "Contraseña root del contenedor"
  type        = string
  sensitive   = true
}

variable "template_file_id" {
  description = "Template del contenedor"
  type        = string
}

variable "os_type" {
  description = "Tipo de sistema operativo del template"
  type        = string
  default     = "debian"
}

variable "datastore_id" {
  description = "Datastore del disco"
  type        = string
  default     = "local-lvm"
}

variable "disk_size" {
  description = "Tamaño del disco en GB"
  type        = number
  default     = 8
}

variable "cores" {
  description = "Cores de CPU"
  type        = number
  default     = 1
}

variable "memory" {
  description = "Memoria RAM en MB"
  type        = number
  default     = 1024
}

variable "bridge" {
  description = "Bridge de red"
  type        = string
  default     = "vmbr0"
}
