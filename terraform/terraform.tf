# Terraform configuration for Azure deployment
# Blazor WebAssembly + ASP.NET Core API

terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
  
  # Local backend - state stored in terraform.tfstate file
  # For production, consider using remote backend (Azure Storage, Terraform Cloud, etc.)
}