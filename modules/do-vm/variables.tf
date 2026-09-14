variable "name" {
  description = "Name for the droplet and its DNS record."
  type        = string
}

variable "region" {
  description = "DigitalOcean region slug, e.g. \"fra1\", \"nyc3\"."
  type        = string
  default     = "fra1"
}

variable "size" {
  description = "Droplet size slug, e.g. \"s-1vcpu-1gb\"."
  type        = string
  default     = "s-1vcpu-1gb"
}

variable "image" {
  description = "Droplet base image slug."
  type        = string
  default     = "docker-20-04"
}

variable "ssh_key_fingerprints" {
  description = "Fingerprints of SSH keys (already uploaded to your DO account) to install on the droplet."
  type        = list(string)
}

variable "allowed_ssh_cidrs" {
  description = "CIDR blocks allowed to reach port 22. Keep this tight — default only allows nothing, forcing an explicit choice."
  type        = list(string)
}

variable "domain" {
  description = "An existing DigitalOcean-managed domain (e.g. \"example.com\") to add an A record under. Leave null to skip DNS."
  type        = string
  default     = null
}

variable "subdomain" {
  description = "Subdomain/record name to create under var.domain (e.g. \"app\" for app.example.com)."
  type        = string
  default     = "@"
}
