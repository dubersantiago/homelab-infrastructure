# Contenedores LXC. Para agregar uno, añade una entrada a este mapa
# (y su contraseña en local.lxc_passwords).
locals {
  lxc_containers = {
    cloudflare = {
      node_name = "pve01"
      vm_id     = 110
      ip        = var.cloudflare_ip
      cores     = 1
      memory    = 1024
      disk_size = 8
    }
  }

  lxc_passwords = {
    cloudflare = var.cloudflare_root_password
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
