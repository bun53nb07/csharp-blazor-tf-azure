# Azure Deployment Plan - Blazor WebAssembly + ASP.NET Core API

## 🏗️ Architecture Overview

This document outlines the Azure infrastructure architecture for deploying the HelloWorld Blazor application using Terraform.

## Architecture Diagram

```mermaid
graph TB
    subgraph Internet
        Users[Users]
    end
    
    subgraph Azure["Azure Cloud"]
        subgraph FrontDoor["Azure Front Door"]
            AFD[Front Door Endpoint]
            WAF[Web Application Firewall]
        end
        
        subgraph ResourceGroup["Resource Group: rg-helloworld-blazor"]
            subgraph ACR["Azure Container Registry"]
                Registry[Container Registry<br/>helloworldblazor.azurecr.io]
                APIImage[API Image]
                ClientImage[Client Image]
            end
            
            subgraph Networking["Virtual Network"]
                VNet[VNet: 10.0.0.0/16]
                SubnetAPI[API Subnet<br/>10.0.1.0/24]
                SubnetClient[Client Subnet<br/>10.0.2.0/24]
                NSG[Network Security Groups]
            end
            
            subgraph Containers["Container Instances"]
                ACI_API[API Container<br/>ASP.NET Core API]
                ACI_Client[Client Container<br/>Blazor WASM + Nginx]
            end
            
            subgraph Monitoring["Monitoring & Logging"]
                LogAnalytics[Log Analytics Workspace]
                AppInsights[Application Insights]
            end
            
            subgraph Security["Security"]
                KeyVault[Azure Key Vault<br/>Secrets & Certificates]
            end
        end
    end
    
    Users -->|HTTPS| AFD
    AFD -->|WAF Rules| WAF
    WAF -->|Route /api/*| ACI_API
    WAF -->|Route /*| ACI_Client
    
    Registry -.->|Pull Image| ACI_API
    Registry -.->|Pull Image| ACI_Client
    
    ACI_API -->|Logs| LogAnalytics
    ACI_Client -->|Logs| LogAnalytics
    ACI_API -->|Telemetry| AppInsights
    ACI_Client -->|Telemetry| AppInsights
    
    ACI_API -.->|Get Secrets| KeyVault
    
    SubnetAPI ---|Contains| ACI_API
    SubnetClient ---|Contains| ACI_Client
    NSG ---|Protects| SubnetAPI
    NSG ---|Protects| SubnetClient
    
    style Azure fill:#0078d4,color:#fff
    style FrontDoor fill:#00bcf2,color:#000
    style ResourceGroup fill:#e8f5e9,color:#000
    style Containers fill:#fff3e0,color:#000
    style Monitoring fill:#f3e5f5,color:#000
    style Security fill:#ffebee,color:#000
```

## Azure Resources

### 1. Resource Group
- **Name**: `rg-helloworld-blazor-{environment}`
- **Location**: East US (configurable)
- **Purpose**: Logical container for all resources

### 2. Azure Container Registry (ACR)
- **Name**: `acrhelloworldblazor{environment}`
- **SKU**: Basic (can upgrade to Standard/Premium)
- **Purpose**: Store Docker images for API and Client
- **Features**:
  - Private registry
  - Geo-replication (Premium SKU)
  - Vulnerability scanning
  - Content trust

### 3. Virtual Network
- **Name**: `vnet-helloworld-blazor`
- **Address Space**: `10.0.0.0/16`
- **Subnets**:
  - API Subnet: `10.0.1.0/24`
  - Client Subnet: `10.0.2.0/24`
- **Purpose**: Network isolation and security

### 4. Network Security Groups (NSG)
- **API NSG**:
  - Allow HTTPS (443) from Front Door
  - Allow HTTP (80) from Front Door
  - Deny all other inbound traffic
  
- **Client NSG**:
  - Allow HTTPS (443) from Front Door
  - Allow HTTP (80) from Front Door
  - Deny all other inbound traffic

### 5. Azure Container Instances (ACI)

#### API Container Instance
- **Name**: `aci-helloworld-api`
- **Image**: `{acr}.azurecr.io/helloworld-api:latest`
- **CPU**: 1 core
- **Memory**: 1.5 GB
- **Ports**: 80, 443
- **Environment Variables**:
  - `ASPNETCORE_ENVIRONMENT=Production`
  - `ASPNETCORE_URLS=http://+:80`
  - Connection strings from Key Vault

#### Client Container Instance
- **Name**: `aci-helloworld-client`
- **Image**: `{acr}.azurecr.io/helloworld-client:latest`
- **CPU**: 0.5 core
- **Memory**: 1 GB
- **Ports**: 80, 443
- **Environment Variables**:
  - API endpoint URL

### 6. Azure Front Door
- **Name**: `afd-helloworld-blazor`
- **SKU**: Standard (or Premium for advanced features)
- **Features**:
  - Global load balancing
  - SSL/TLS termination
  - Web Application Firewall (WAF)
  - Custom domain support
  - Caching
  - URL routing

**Routing Rules**:
- `/api/*` → API Container Instance
- `/*` → Client Container Instance

**WAF Rules**:
- OWASP Core Rule Set
- Rate limiting
- Geo-filtering (optional)
- Custom rules

### 7. Azure Key Vault
- **Name**: `kv-helloworld-{unique-id}`
- **SKU**: Standard
- **Purpose**: Store secrets and certificates
- **Secrets**:
  - JWT signing key
  - Database connection strings (if added)
  - API keys
  - SSL certificates

### 8. Log Analytics Workspace
- **Name**: `log-helloworld-blazor`
- **Retention**: 30 days (configurable)
- **Purpose**: Centralized logging
- **Data Sources**:
  - Container logs
  - Application logs
  - Performance metrics

### 9. Application Insights
- **Name**: `appi-helloworld-blazor`
- **Purpose**: Application performance monitoring
- **Features**:
  - Request tracking
  - Dependency tracking
  - Exception tracking
  - Custom metrics
  - Live metrics stream

## Deployment Architecture

### Deployment Flow

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant GH as GitHub Actions
    participant ACR as Azure Container Registry
    participant TF as Terraform
    participant Azure as Azure Resources
    
    Dev->>GH: Push code
    GH->>GH: Build Docker images
    GH->>ACR: Push images
    GH->>TF: Run terraform apply
    TF->>Azure: Create/Update resources
    Azure->>ACR: Pull images
    Azure->>Azure: Deploy containers
    Azure-->>Dev: Deployment complete
```

## Cost Estimation (Monthly)

| Resource | SKU/Size | Estimated Cost |
|----------|----------|----------------|
| Azure Container Registry | Basic | $5 |
| Container Instance (API) | 1 vCPU, 1.5GB | ~$35 |
| Container Instance (Client) | 0.5 vCPU, 1GB | ~$20 |
| Azure Front Door | Standard | $35 + data transfer |
| Virtual Network | Standard | $0 (included) |
| Network Security Groups | Standard | $0 (included) |
| Key Vault | Standard | $0.03 per 10k operations |
| Log Analytics | Pay-as-you-go | ~$10 (5GB/month) |
| Application Insights | Pay-as-you-go | ~$5 |
| **Total Estimated** | | **~$110-130/month** |

*Note: Costs vary by region and actual usage. This is an estimate for East US region.*

## Scaling Strategy

### Horizontal Scaling
- Use Azure Container Apps instead of ACI for auto-scaling
- Configure scale rules based on:
  - CPU utilization
  - Memory utilization
  - HTTP request count
  - Custom metrics

### Vertical Scaling
- Increase CPU/Memory for container instances
- Upgrade ACR SKU for better performance
- Upgrade Front Door to Premium for advanced features

## High Availability

### Multi-Region Deployment
```
Primary Region: East US
Secondary Region: West US

- Geo-replicated ACR (Premium SKU)
- Front Door routes to nearest region
- Active-Active configuration
```

### Disaster Recovery
- Automated backups of Key Vault
- Infrastructure as Code (Terraform state in Azure Storage)
- Container images in geo-replicated registry
- Database backups (if applicable)

## Security Considerations

### Network Security
- Private endpoints for ACR
- VNet integration for container instances
- NSG rules for traffic filtering
- Front Door WAF for application protection

### Identity & Access
- Managed Identity for container instances
- RBAC for resource access
- Key Vault for secrets management
- Azure AD integration (optional)

### Data Protection
- TLS 1.2+ for all connections
- Encryption at rest for storage
- Encryption in transit
- Regular security updates

## Monitoring & Alerting

### Metrics to Monitor
- Container CPU/Memory usage
- HTTP request rate and latency
- Error rate (4xx, 5xx)
- Front Door health probe status
- Key Vault access patterns

### Alerts
- Container instance unhealthy
- High error rate (>5%)
- High latency (>2s p95)
- Resource quota exceeded
- Security events

## Deployment Environments

### Development
- Single region
- Basic SKUs
- Minimal monitoring
- Cost: ~$50/month

### Staging
- Single region
- Standard SKUs
- Full monitoring
- Cost: ~$110/month

### Production
- Multi-region
- Premium SKUs
- Full monitoring + alerting
- Cost: ~$250/month

## Prerequisites

### Azure Requirements
- Azure subscription
- Azure CLI installed
- Terraform installed (v1.0+)
- Docker installed
- Appropriate Azure permissions:
  - Contributor role on subscription
  - Or specific roles for each resource type

### Local Requirements
- .NET 8.0 SDK
- Docker Desktop
- Azure CLI
- Terraform CLI
- Git

## Deployment Steps

1. **Initialize Terraform**
   ```bash
   cd terraform
   terraform init
   ```

2. **Configure Variables**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Plan Deployment**
   ```bash
   terraform plan -out=tfplan
   ```

4. **Apply Infrastructure**
   ```bash
   terraform apply tfplan
   ```

5. **Build and Push Images**
   ```bash
   ./scripts/build-and-push.sh
   ```

6. **Verify Deployment**
   ```bash
   ./scripts/verify-deployment.sh
   ```

## Maintenance

### Regular Tasks
- Update container images
- Review and rotate secrets
- Monitor costs
- Review security logs
- Update Terraform modules

### Backup Strategy
- Terraform state in Azure Storage
- Container images in ACR
- Key Vault secrets backup
- Configuration files in Git

## Troubleshooting

### Common Issues

1. **Container fails to start**
   - Check container logs in Log Analytics
   - Verify image exists in ACR
   - Check environment variables
   - Verify network connectivity

2. **Front Door returns 502**
   - Check backend health
   - Verify routing rules
   - Check NSG rules
   - Verify container is running

3. **High costs**
   - Review container sizes
   - Check data transfer costs
   - Optimize Front Door caching
   - Review Log Analytics retention

## Next Steps

1. Review and customize Terraform variables
2. Set up Azure DevOps or GitHub Actions pipeline
3. Configure custom domain and SSL certificate
4. Implement authentication (Azure AD B2C)
5. Add database (Azure SQL or Cosmos DB)
6. Set up monitoring dashboards
7. Configure backup and disaster recovery

## References

- [Azure Container Instances Documentation](https://docs.microsoft.com/azure/container-instances/)
- [Azure Front Door Documentation](https://docs.microsoft.com/azure/frontdoor/)
- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure Architecture Center](https://docs.microsoft.com/azure/architecture/)