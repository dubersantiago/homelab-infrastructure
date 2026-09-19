terraform {
  backend "local" {
    path = "/var/lib/jenkins/terraform-state/homelab/terraform.tfstate"
  }
}