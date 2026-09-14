# do-vm-terraform

A Terraform module that provisions a DigitalOcean droplet + firewall + (optional)
DNS A record — the declarative counterpart to the Ansible playbook in
[`deploy-pipeline`](../deploy-pipeline): Ansible configures software on a box,
this provisions the box itself.

## Why

Ship-sprint project targeting "declarative IaC" as the new skill, alongside
Ansible's imperative approach already used elsewhere. Scoped down from the
original "provision + tear down for a demo" plan to "module that's fully
validated and tested, ready to apply the moment a DigitalOcean account exists"
— see [Status](#status) below for exactly why it isn't `terraform apply`'d.

## Structure

```
modules/do-vm/     the reusable module (droplet, firewall, DNS record)
examples/basic/    a runnable root config that consumes the module
tests/             terraform test suite, run against a mocked provider
```

## Usage

```bash
cd examples/basic
cp terraform.tfvars.example terraform.tfvars   # fill in your own values
terraform init
terraform plan
terraform apply
```

Required inputs (see `variables.tf` for full docs):

| Variable | Purpose |
|---|---|
| `do_token` | DigitalOcean API token (sensitive; goes in `terraform.tfvars`, never committed) |
| `ssh_key_fingerprints` | Fingerprints of SSH keys already uploaded to your DO account |
| `allowed_ssh_cidrs` | Your own IP(s) in CIDR form — the firewall has no default, so open SSH is impossible by accident |
| `domain` | An existing DO-managed domain, or `null` to skip DNS |

## Development

```bash
terraform fmt -check -recursive
terraform -chdir=modules/do-vm init -backend=false && terraform -chdir=modules/do-vm validate
cd tests && terraform init -backend=false && terraform test
```

`terraform test` uses `mock_provider "digitalocean" {}`, so the whole suite
(3 checks: droplet/firewall get planned, DNS record only appears when a
domain is given, and the SSH rule always carries the caller's CIDR rather
than a wildcard) runs with no API token and no real DigitalOcean account —
CI runs it on every push.

## Status

**Not applied against real infrastructure.** `terraform apply` needs a
DigitalOcean account + billing + API token, which only Youssef has — that's
a real account/credentials decision, not something to automate around. The
module is validated (`terraform validate`, `terraform test`) to the same bar
as if it had been applied; the honest gap is "provisioned a real droplet and
tore it down after," which needs `DIGITALOCEAN_TOKEN` set and then:

```bash
cd examples/basic
terraform apply
# verify: curl the droplet's IP, ssh in, confirm the firewall
terraform destroy
```

## What I'd add next

- A second example wiring this module's droplet straight into
  `deploy-pipeline`'s Ansible inventory, so `terraform apply` output feeds
  directly into the existing playbook.
