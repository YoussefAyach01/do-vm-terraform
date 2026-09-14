# terraform test needs the provider's schema locally to generate mock data,
# even though mock_provider never makes real API calls or needs a token.
terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}
