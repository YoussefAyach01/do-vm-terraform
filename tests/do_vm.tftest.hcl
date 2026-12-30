# Runs against a mocked DigitalOcean provider so the module's wiring can be
# validated (plan-time) without a real account or API token.
mock_provider "digitalocean" {}

run "plans_droplet_firewall_and_no_dns_when_domain_unset" {
  command = plan

  module {
    source = "../modules/do-vm"
  }

  variables {
    name                 = "test-vm"
    ssh_key_fingerprints = ["aa:bb:cc:dd:ee:ff:00:11:22:33:44:55:66:77:88:99"]
    allowed_ssh_cidrs    = ["1.2.3.4/32"]
  }

  assert {
    condition     = digitalocean_droplet.this.name == "test-vm"
    error_message = "droplet name should match var.name"
  }

  assert {
    condition     = length(digitalocean_record.this) == 0
    error_message = "no DNS record should be planned when domain is null"
  }
}

run "plans_dns_record_when_domain_set" {
  command = plan

  module {
    source = "../modules/do-vm"
  }

  variables {
    name                 = "test-vm"
    ssh_key_fingerprints = ["aa:bb:cc:dd:ee:ff:00:11:22:33:44:55:66:77:88:99"]
    allowed_ssh_cidrs    = ["1.2.3.4/32"]
    domain               = "example.com"
    subdomain            = "demo"
  }

  assert {
    condition     = length(digitalocean_record.this) == 1
    error_message = "one DNS record should be planned when domain is set"
  }

  assert {
    condition     = digitalocean_record.this[0].name == "demo"
    error_message = "DNS record name should match var.subdomain"
  }
}

run "rejects_open_ssh_by_forcing_explicit_cidrs" {
  command = plan

  module {
    source = "../modules/do-vm"
  }

  variables {
    name                 = "test-vm"
    ssh_key_fingerprints = ["aa:bb:cc:dd:ee:ff:00:11:22:33:44:55:66:77:88:99"]
    allowed_ssh_cidrs    = ["10.0.0.5/32"]
  }

  assert {
    condition = alltrue([
      for rule in digitalocean_firewall.this.inbound_rule :
      toset(rule.source_addresses) == toset(["10.0.0.5/32"]) if rule.port_range == "22"
    ])
    error_message = "SSH rule should use the caller-supplied CIDR, never a wildcard"
  }
}
