# Contenedores LXC. Para agregar uno, añade una entrada a este mapa
# (y su contraseña en local.lxc_passwords).
locals {
  lxc_containers = {
    cloudflare = {
      node_name = "pve01"
      vm_id     = 110
      ip        = var.cloudflare_ip
      cores     = 1
      memory    = 512
      disk_size = 8
    }
    tailscale = {
      node_name = "pve01"
      vm_id     = 111
      ip        = var.tailscale_ip
      cores     = 1
      memory    = 512
      disk_size = 4
    }
  }

  lxc_passwords = {
    cloudflare = var.cloudflare_root_password
    tailscale  = var.tailscale_root_password
  }
}

module "lxc" {
  source   = "../modules/proxmox-lxc"
  for_each = local.lxc_containers

  node_name        = each.value.node_name
  vm_id            = each.value.vm_id
  hostname         = each.key
  ip_address       = each.value.ip
  gateway          = var.network_gateway
  root_password    = local.lxc_passwords[each.key]
  template_file_id = var.debian_template
  cores            = each.value.cores
  memory           = each.value.memory
  disk_size        = each.value.disk_size
}

# Conserva el contenedor existente en el state: evita destroy/recreate.
moved {
  from = proxmox_virtual_environment_container.cloudflare
  to   = module.lxc["cloudflare"].proxmox_virtual_environment_container.this
}

# Máquinas virtuales. Para agregar una, añade una entrada a este mapa.
# - iso: arranque desde ISO (Talos). template: ID de plantilla a clonar.
# - cloud_init = true aplica ip/gateway/ssh_key con cloud-init; si es false,
#   ip es solo informativa (la IP se configura dentro del SO).
locals {
  vms = {
    talos-cp-03 = {
      node_name  = "pve01"
      vm_id      = 124
      cores      = 2
      memory     = 2048
      disk_size  = 20
      iso        = "local:iso/talosOs.iso"
      template   = null
      cloud_init = false
      ip         = var.talos_cp_03_ip
      ssh_key    = null
    }
    talos-worker-03 = {
      node_name      = "pve01"
      vm_id          = 125
      cores          = 2
      memory         = 2048
      disk_size      = 20
      data_disk_size = 50
      iso            = "local:iso/talosOs.iso"
      template       = null
      cloud_init     = false
      ip             = var.talos_worker_03_ip
      ssh_key        = null
    }
    talos-cp-01 = {
      node_name  = "pve02"
      vm_id      = 120
      cores      = 2
      memory     = 2048
      disk_size  = 20
      iso        = "local:iso/talosOs.iso"
      template   = null
      cloud_init = false
      ip         = var.talos_cp_01_ip
      ssh_key    = null
    }
    talos-worker-01 = {
      node_name      = "pve02"
      vm_id          = 121
      cores          = 4
      memory         = 2048
      disk_size      = 20
      data_disk_size = 50
      iso            = "local:iso/talosOs.iso"
      template       = null
      cloud_init     = false
      ip             = var.talos_worker_01_ip
      ssh_key        = null
    }
    VM-Minecraft = {
      node_name  = "pve02"
      vm_id      = 101
      cores      = 2
      memory     = 2048
      disk_size  = 20
      iso        = null
      template   = 9001
      cloud_init = true
      ip         = "192.168.1.70"
      ssh_key    = var.vm_ssh_public_key
    }
    VM-Database = {
      node_name  = "pve03"
      vm_id      = 130
      cores      = 2
      memory     = 2048
      disk_size  = 20
      iso        = null
      template   = 9000
      cloud_init = true
      ip         = "192.168.1.80"
      ssh_key    = var.vm_ssh_public_key
    }
    talos-cp-02 = {
      node_name  = "pve03"
      vm_id      = 122
      cores      = 2
      memory     = 2048
      disk_size  = 20
      iso        = "local:iso/talosOs.iso"
      template   = null
      cloud_init = false
      ip         = var.talos_cp_02_ip
      ssh_key    = null
    }
    talos-worker-02 = {
      node_name      = "pve03"
      vm_id          = 123
      cores          = 4
      memory         = 2048
      disk_size      = 20
      data_disk_size = 50
      iso            = "local:iso/talosOs.iso"
      template       = null
      cloud_init     = false
      ip             = var.talos_worker_01_ip
      ssh_key        = null
    }
  }
}

module "vm" {
  source   = "../modules/proxmox-vm"
  for_each = local.vms

  name        = each.key
  node_name   = each.value.node_name
  vm_id       = each.value.vm_id
  cores       = each.value.cores
  memory      = each.value.memory
  disk_size   = each.value.disk_size
  iso_file_id = each.value.iso

  template_vm_id = each.value.template
  ip_address     = each.value.cloud_init ? "${each.value.ip}/24" : null
  gateway        = each.value.cloud_init ? var.network_gateway : null
  ssh_public_key = each.value.ssh_key
  data_disk_size = try(each.value.data_disk_size, null)
}
