resource "proxmox_virtual_environment_vm" "this" {
  name      = var.name
  node_name = var.node_name
  vm_id     = var.vm_id

  # Al cambiar node_name la VM se migra al otro nodo en vez de recrearse.
  migrate = true

  operating_system {
    type = "l26"
  }

  agent {
    enabled = var.agent_enabled
  }

  cpu {
    cores = var.cores
    type  = "host"
  }

  memory {
    dedicated = var.memory
  }

  disk {
    datastore_id = var.datastore_id
    interface    = "scsi0"
    size         = var.disk_size
    file_format  = "raw"
  }

  # Segundo disco opcional (datos). Solo se crea si data_disk_size no es null.
  dynamic "disk" {
    for_each = var.data_disk_size == null ? [] : [var.data_disk_size]
    content {
      datastore_id = var.datastore_id
      interface    = "scsi1"
      size         = disk.value
      file_format  = "raw"
    }
  }

  network_device {
    bridge = var.bridge
  }

  # Arranque desde ISO (p. ej. Talos). Disco primero: al instalarse el SO
  # deja de arrancar desde el ISO.
  dynamic "cdrom" {
    for_each = var.iso_file_id == null ? [] : [var.iso_file_id]
    content {
      enabled   = true
      file_id   = cdrom.value
      interface = "ide3"
    }
  }

  boot_order = var.iso_file_id == null ? null : ["scsi0", "ide3"]

  # Clonado desde una plantilla (p. ej. Debian con cloud-init).
  dynamic "clone" {
    for_each = var.template_vm_id == null ? [] : [var.template_vm_id]
    content {
      vm_id = clone.value
    }
  }

  # cloud-init: solo si se define ip_address.
  dynamic "initialization" {
    for_each = var.ip_address == null ? [] : [var.ip_address]
    content {
      datastore_id = var.datastore_id

      ip_config {
        ipv4 {
          address = initialization.value
          gateway = var.gateway
        }
      }

      user_account {
        username = var.username
        keys     = var.ssh_public_key == null ? [] : [var.ssh_public_key]
      }
    }
  }

  lifecycle {
    # TEMPORAL: desactivado para retirar pve03. Volver a true tras el apply.
    prevent_destroy = false
    ignore_changes  = [cdrom]
  }
}
