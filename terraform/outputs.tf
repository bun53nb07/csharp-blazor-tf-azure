# Outputs for Terraform Azure deployment
# Blazor WebAssembly + ASP.NET Core API using Container Apps

output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = azurerm_resource_group.main.location
}

output "container_app_environment_name" {
  description = "Name of the Container Apps Environment"
  value       = azurerm_container_app_environment.main.name
}

output "api_fqdn" {
  description = "Fully qualified domain name of the API"
  value       = azurerm_container_app.api.ingress[0].fqdn
}

output "api_url" {
  description = "Full URL of the API"
  value       = "https://${azurerm_container_app.api.ingress[0].fqdn}"
}

output "client_fqdn" {
  description = "Fully qualified domain name of the Client"
  value       = azurerm_container_app.client.ingress[0].fqdn
}

output "client_url" {
  description = "Full URL of the Client application"
  value       = "https://${azurerm_container_app.client.ingress[0].fqdn}"
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics Workspace"
  value       = azurerm_log_analytics_workspace.main.name
}

output "acr_name" {
  description = "Name of the Azure Container Registry"
  value       = azurerm_container_registry.main.name
}

output "acr_login_server" {
  description = "Login server URL for the Azure Container Registry"
  value       = azurerm_container_registry.main.login_server
}

output "acr_admin_username" {
  description = "Admin username for the Azure Container Registry"
  value       = azurerm_container_registry.main.admin_username
  sensitive   = true
}

output "acr_admin_password" {
  description = "Admin password for the Azure Container Registry"
  value       = azurerm_container_registry.main.admin_password
  sensitive   = true
}

output "deployment_summary" {
  description = "Summary of the deployment"
  value = {
    environment     = var.environment
    location        = var.location
    resource_group  = azurerm_resource_group.main.name
    acr_name        = azurerm_container_registry.main.name
    acr_login_server = azurerm_container_registry.main.login_server
    api_url         = "https://${azurerm_container_app.api.ingress[0].fqdn}"
    client_url      = "https://${azurerm_container_app.client.ingress[0].fqdn}"
    log_analytics   = azurerm_log_analytics_workspace.main.name
  }
}

output "next_steps" {
  description = "Next steps after deployment"
  value = <<-EOT
    
    ✅ Deployment Complete!
    
    🌐 Application URLs:
       Client: https://${azurerm_container_app.client.ingress[0].fqdn}
       API:    https://${azurerm_container_app.api.ingress[0].fqdn}
    
    🐳 Azure Container Registry:
       Login Server: ${azurerm_container_registry.main.login_server}
       Registry Name: ${azurerm_container_registry.main.name}
    
    📦 To update your application:
    
    1. Login to Azure Container Registry:
       az acr login --name ${azurerm_container_registry.main.name}
       
       # Or using Docker directly:
       docker login ${azurerm_container_registry.main.login_server}
    
    2. Build and push your Docker images to ACR:
       docker build -t ${azurerm_container_registry.main.login_server}/helloworld-api:latest -f src/HelloWorldBlazor.Api/Dockerfile src/
       docker build -t ${azurerm_container_registry.main.login_server}/helloworld-client:latest -f src/HelloWorldBlazor.Client/Dockerfile src/
       docker push ${azurerm_container_registry.main.login_server}/helloworld-api:latest
       docker push ${azurerm_container_registry.main.login_server}/helloworld-client:latest
    
    3. Update terraform.tfvars with your ACR image names:
       api_image    = "${azurerm_container_registry.main.login_server}/helloworld-api:latest"
       client_image = "${azurerm_container_registry.main.login_server}/helloworld-client:latest"
    
    3. Apply the changes:
       terraform apply
    
    📊 Monitor your application:
       az containerapp logs show --name ${azurerm_container_app.api.name} --resource-group ${azurerm_resource_group.main.name} --follow
       az containerapp logs show --name ${azurerm_container_app.client.name} --resource-group ${azurerm_resource_group.main.name} --follow
    
    📚 Documentation: See terraform/README.md for more details
  EOT
}