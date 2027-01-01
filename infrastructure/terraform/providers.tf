terraform {
  required_version = ">= 1.17.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Authenticate to AKS using the existing kubeconfig.
# No credentials or Azure-generated IDs are hardcoded.
provider "kubernetes" {
  config_path = pathexpand("~/.kube/config")
}