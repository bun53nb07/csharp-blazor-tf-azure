# Variables for Terraform Azure deployment
# Blazor WebAssembly + ASP.NET Core API using Container Apps

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "owner_email" {
  description = "Email of the resource owner"
  type        = string
}

variable "api_image" {
  description = "Docker image for API (e.g., docker.io/username/api:latest or ghcr.io/username/api:latest)"
  type        = string
  default     = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}

variable "client_image" {
  description = "Docker image for Client (e.g., docker.io/username/client:latest or ghcr.io/username/client:latest)"
  type        = string
  default     = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}

variable "api_cpu" {
  description = "CPU cores for API container (0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0)"
  type        = number
  default     = 0.5
}

variable "api_memory" {
  description = "Memory in GB for API container (0.5 to 4.0)"
  type        = number
  default     = 1.0
}

variable "api_min_replicas" {
  description = "Minimum number of API replicas"
  type        = number
  default     = 1
}

variable "api_max_replicas" {
  description = "Maximum number of API replicas"
  type        = number
  default     = 3
}

variable "client_cpu" {
  description = "CPU cores for Client container (0.25, 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0)"
  type        = number
  default     = 0.25
}

variable "client_memory" {
  description = "Memory in GB for Client container (0.5 to 4.0)"
  type        = number
  default     = 0.5
}

variable "client_min_replicas" {
  description = "Minimum number of Client replicas"
  type        = number
  default     = 1
}

variable "client_max_replicas" {
  description = "Maximum number of Client replicas"
  type        = number
  default     = 3
}

variable "log_retention_days" {
  description = "Log Analytics retention in days"
  type        = number
  default     = 30
  
  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "Log retention must be between 30 and 730 days."
  }
}

variable "acr_sku" {
  description = "SKU for Azure Container Registry (Basic, Standard, Premium)"
  type        = string
  default     = "Basic"
  
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.acr_sku)
    error_message = "ACR SKU must be Basic, Standard, or Premium."
  }
}

variable "acr_admin_enabled" {
  description = "Enable admin user for Azure Container Registry"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}