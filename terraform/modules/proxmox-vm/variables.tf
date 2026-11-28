variable "name" {
  description = "Nombre de la VM"
  type        = string
}

variable "node_name" {
  description = "Nodo de Proxmox donde se crea la VM"
  type        = string
}

variable "vm_id" {
  description = "ID de la VM en Proxmox"
  type        = number
}

variable "iso_file_id" {
  description = "ISO de arranque, por ejemplo local:iso/archivo.iso. Null si se clona una plantilla"
  type        = string
  default     = null
}

variable "template_vm_id" {
  description = "ID de la plantilla a clonar. Null para crear la VM desde cero"
  type        = number
  default     = null
}

variable "ip_address" {
  description = "IPv4 en formato CIDR para cloud-init. Null desactiva cloud-init"
  type        = string
  default     = null
}

variable "gateway" {
  description = "Gateway para cloud-init"
  type        = string
  default     = null
}

variable "username" {
  description = "Usuario creado por cloud-init"
  type        = string
  default     = "debian"
}

variable "ssh_public_key" {
  description = "Clave SSH pública para el usuario de cloud-init"
  type        = string
  default     = null
}

variable "cores" {
  description = "Cores de CPU"
  type        = number
}

variable "memory" {
  description = "Memoria RAM en MB"
  type        = number
}

variable "disk_size" {
  description = "Tamaño del disco en GB"
  type        = number
}

variable "datastore_id" {
  description = "Datastore del disco"
  type        = string
  default     = "local-lvm"
}

variable "bridge" {
  description = "Bridge de red"
  type        = string
  default     = "vmbr0"
}

variable "agent_enabled" {
  description = "Activa qemu-guest-agent. Solo si la imagen lo incluye; si no, el apply espera al agente"
  type        = bool
  default     = false
}

variable "data_disk_size" {
  description = "Tamaño en GB de un segundo disco (scsi1) para datos, p. ej. Longhorn. Null = sin disco extra"
  type        = number
  default     = null
}
