output "droplet_id" {
  value = digitalocean_droplet.this.id
}

output "ipv4_address" {
  value = digitalocean_droplet.this.ipv4_address
}

output "fqdn" {
  description = "Full hostname if a domain was provided, else null."
  value       = var.domain == null ? null : "${var.subdomain == "@" ? "" : "${var.subdomain}."}${var.domain}"
}
