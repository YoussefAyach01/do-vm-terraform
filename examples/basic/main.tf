terraform {
  required_version = ">= 1.7"
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

variable "do_token" {
  type      = string
  sensitive = true
}

provider "digitalocean" {
  token = var.do_token
}

module "vm" {
  source = "../../modules/do-vm"

  name                 = "ship-sprint-demo"
  region               = "fra1"
  size                 = "s-1vcpu-1gb"
  ssh_key_fingerprints = var.ssh_key_fingerprints
  allowed_ssh_cidrs    = var.allowed_ssh_cidrs
  domain               = var.domain
  subdomain            = "demo"
}

variable "ssh_key_fingerprints" {
  type        = list(string)
  description = "Fingerprints of SSH keys already uploaded to your DO account."
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "Your own IP in CIDR form, e.g. [\"1.2.3.4/32\"]."
}

variable "domain" {
  type    = string
  default = null
}

output "ipv4_address" {
  value = module.vm.ipv4_address
}

output "fqdn" {
  value = module.vm.fqdn
}
