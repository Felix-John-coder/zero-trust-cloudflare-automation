terraform {
  required_version = ">= 1.9.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "5.29.0"
    }
  }

  cloud {
    
    organization = "cloudflare-access"

    workspaces {
      name = "cloudflare-access-zero-trust"
    }
  }
}

provider "cloudflare" {
    api_token = var.cloudflare_api_token
}