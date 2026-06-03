# Local variables

locals {
  resource_prefix = "helloworld-blazor"
  
  common_tags = {
    Environment = var.environment
    Project     = "HelloWorld Blazor"
    ManagedBy   = "Terraform"
    Owner       = var.owner_email
  }
}