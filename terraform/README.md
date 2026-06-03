# Minimal Terraform Setup for Azure Container Apps

This is a simplified Terraform configuration for deploying a Blazor WebAssembly application with ASP.NET Core API using Azure Container Apps.

## Architecture

**Simplified Design:**
- ✅ Azure Container Apps (serverless containers)
- ✅ Azure Container Registry (private Docker registry)
- ✅ Log Analytics Workspace (monitoring)
- ✅ Automatic HTTPS and scaling
- ❌ No VNet, NSGs, or Front Door complexity

## Prerequisites

1. **Azure CLI** - [Install](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli)
2. **Terraform** - [Install](https://www.terraform.io/downloads)
3. **Docker** - [Install](https://docs.docker.com/get-docker/)

## Quick Start

### 1. Login to Azure

```bash
az login
az account set --subscription "your-subscription-id"
```

### 2. Configure Terraform

Create a `terraform.tfvars` file:
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your values:
```hcl
environment  = "dev"
location     = "eastus"
owner_email  = "your.email@example.com"

# Optional: Customize ACR SKU (Basic, Standard, Premium)
acr_sku = "Basic"
```

### 3. Deploy Infrastructure

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

After deployment, Terraform will output your ACR login server and application URLs.

### 4. Push Your Docker Images to ACR

```bash
# Get ACR name from Terraform output
ACR_NAME=$(terraform output -raw acr_name)
ACR_LOGIN_SERVER=$(terraform output -raw acr_login_server)

# Login to Azure Container Registry
az acr login --name $ACR_NAME

# Build and push images (build from src/ directory with -f flag)
docker build -t $ACR_LOGIN_SERVER/helloworld-api:latest -f src/HelloWorldBlazor.Api/Dockerfile src/
docker build -t $ACR_LOGIN_SERVER/helloworld-client:latest -f src/HelloWorldBlazor.Client/Dockerfile src/
docker push $ACR_LOGIN_SERVER/helloworld-api:latest
docker push $ACR_LOGIN_SERVER/helloworld-client:latest
```

### 5. Update Container Apps with ACR Images

Update your `terraform.tfvars`:
```hcl
api_image    = "<acr-login-server>/helloworld-api:latest"
client_image = "<acr-login-server>/helloworld-client:latest"
```

Apply the changes:
```bash
terraform apply
docker build -t ghcr.io/yourusername/helloworld-api:latest ./src/HelloWorldBlazor.Api
docker build -t ghcr.io/yourusername/helloworld-client:latest ./src/HelloWorldBlazor.Client
docker push ghcr.io/yourusername/helloworld-api:latest
docker push ghcr.io/yourusername/helloworld-client:latest
```

### 3. Configure Terraform

```bash
cd terraform

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit terraform.tfvars with your values
nano terraform.tfvars
```

Update `terraform.tfvars`:
```hcl
environment  = "dev"
location     = "eastus"
owner_email  = "your.email@example.com"

# Use your pushed images
api_image    = "yourusername/helloworld-api:latest"
client_image = "yourusername/helloworld-client:latest"
```

### 4. Deploy

```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Deploy
terraform apply
```

### 5. Access Your Application

After deployment, Terraform will output the URLs:

```
Outputs:

api_url    = "https://ca-helloworld-blazor-api-dev.xxx.azurecontainerapps.io"
client_url = "https://ca-helloworld-blazor-client-dev.xxx.azurecontainerapps.io"
```

Visit the `client_url` in your browser!

## File Structure

```
terraform/
├── terraform.tf          # Terraform and provider versions
├── providers.tf          # Azure provider configuration
├── locals.tf            # Local variables
├── main.tf              # Main resources (Container Apps)
├── variables.tf         # Input variables
├── outputs.tf           # Output values
├── terraform.tfvars     # Your values (gitignored)
└── terraform.tfvars.example  # Example values
```

## Resources Created

| Resource | Purpose | Cost |
|----------|---------|------|
| Resource Group | Container for all resources | Free |
| Log Analytics Workspace | Monitoring and logs | Pay-per-GB |
| Container Apps Environment | Shared environment | ~$0.000024/vCPU-second |
| Container App (API) | API backend | ~$0.000024/vCPU-second |
| Container App (Client) | Frontend app | ~$0.000024/vCPU-second |

**Estimated Cost:** ~$10-30/month for dev environment with minimal traffic

## Updating Your Application

1. **Build and push new images:**
   ```bash
   docker build -t yourusername/helloworld-api:v2 ./src/HelloWorldBlazor.Api
   docker push yourusername/helloworld-api:v2
   ```

2. **Update terraform.tfvars:**
   ```hcl
   api_image = "yourusername/helloworld-api:v2"
   ```

3. **Apply changes:**
   ```bash
   terraform apply
   ```

Container Apps will automatically create a new revision and perform a rolling update.

## Monitoring

### View Logs
```bash
# API logs
az containerapp logs show \
  --name ca-helloworld-blazor-api-dev \
  --resource-group rg-helloworld-blazor-dev \
  --follow

# Client logs
az containerapp logs show \
  --name ca-helloworld-blazor-client-dev \
  --resource-group rg-helloworld-blazor-dev \
  --follow
```

### View in Azure Portal
1. Navigate to your Resource Group
2. Click on the Container App
3. View "Log stream" or "Metrics"

## Scaling

Container Apps automatically scale based on HTTP traffic. Configure in `terraform.tfvars`:

```hcl
api_min_replicas = 1
api_max_replicas = 10
```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

## Troubleshooting

### Image Pull Errors

If using a private registry, you need to add registry credentials:

```hcl
# In main.tf, add to container_app resource:
registry {
  server   = "docker.io"
  username = var.registry_username
  password_secret_ref = "registry-password"
}
```

### Container Won't Start

Check logs:
```bash
az containerapp logs show --name <app-name> --resource-group <rg-name> --tail 100
```

### DNS Resolution Issues

Container Apps use internal DNS. The API URL is automatically injected into the client via environment variable.

## Advanced Configuration

### Custom Domain

Add to `azurerm_container_app` resource:
```hcl
ingress {
  external_enabled = true
  target_port      = 80
  
  custom_domain {
    name                     = "app.yourdomain.com"
    certificate_binding_type = "SniEnabled"
    certificate_id           = azurerm_container_app_environment_certificate.main.id
  }
}
```

### Environment Variables

Add to container block:
```hcl
env {
  name  = "MY_SETTING"
  value = "my-value"
}
```

### Secrets

```hcl
secret {
  name  = "api-key"
  value = var.api_key
}

env {
  name        = "API_KEY"
  secret_ref  = "api-key"
}
```

## Comparison: Before vs After

| Aspect | Before (Complex) | After (Minimal) |
|--------|-----------------|-----------------|
| **Resources** | 20+ resources | 4 resources |
| **Lines of Code** | ~460 lines | ~113 lines |
| **Networking** | VNet, NSGs, Front Door | Built-in |
| **Registry** | Azure Container Registry | Public registries |
| **HTTPS** | Manual setup | Automatic |
| **Scaling** | Manual configuration | Automatic |
| **Cost** | ~$100-200/month | ~$10-30/month |
| **Complexity** | High | Low |

## References

- [Azure Container Apps Documentation](https://learn.microsoft.com/en-us/azure/container-apps/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Container Apps Pricing](https://azure.microsoft.com/en-us/pricing/details/container-apps/)