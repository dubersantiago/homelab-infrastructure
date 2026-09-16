terraform {
  required_providers {
    proxmox = {
      source  = "bpg/proxmox"
      version = "~> 0.80"
    }
  }
}

provider "proxmox" {
  endpoint  = var.proxmox_endpoint
  api_token = var.proxmox_api_token

  insecure = true
}
management@Management:~$ cat terraform/homelab/main.tf 
resource "proxmox_virtual_environment_container" "cloudflare" {
  node_name = "pve01"
  vm_id     = 110

  initialization {
    hostname = "cloudflare"

    ip_config {
      ipv4 {
        address = var.cloudflare_ip
        gateway = var.network_gateway
      }
    }

    user_account {
      password = var.cloudflare_root_password
    }
  }

  disk {
    datastore_id = "local-lvm"
    size         = 8
  }

  cpu {
    cores = 1
  }

  memory {
    dedicated = 512
  }

  network_interface {
    name   = "eth0"
    bridge = "vmbr0"
  }

  operating_system {
    template_file_id = "local:vztmpl/debian-13-standard_13.6-1_amd64.tar.zst"
    type             = "debian"
  }
}