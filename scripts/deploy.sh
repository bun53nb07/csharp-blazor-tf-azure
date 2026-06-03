#!/bin/bash
# Deployment script for Blazor WebAssembly + ASP.NET Core API to Azure
# This script handles the complete deployment process

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# Check prerequisites
check_prerequisites() {
    print_header "Checking Prerequisites"
    
    # Check Azure CLI
    if ! command -v az &> /dev/null; then
        print_error "Azure CLI is not installed. Please install it from https://docs.microsoft.com/cli/azure/install-azure-cli"
        exit 1
    fi
    print_success "Azure CLI is installed"
    
    # Check Terraform
    if ! command -v terraform &> /dev/null; then
        print_error "Terraform is not installed. Please install it from https://www.terraform.io/downloads"
        exit 1
    fi
    print_success "Terraform is installed"
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install it from https://www.docker.com/get-started"
        exit 1
    fi
    print_success "Docker is installed"
    
    # Check if logged into Azure
    if ! az account show &> /dev/null; then
        print_error "Not logged into Azure. Please run 'az login'"
        exit 1
    fi
    print_success "Logged into Azure"
    
    echo ""
}

# Initialize Terraform
init_terraform() {
    print_header "Initializing Terraform"
    
    cd terraform
    
    if [ ! -f "terraform.tfvars" ]; then
        print_warning "terraform.tfvars not found. Creating from example..."
        cp terraform.tfvars.example terraform.tfvars
        print_info "Please edit terraform/terraform.tfvars with your values"
        print_info "Press Enter when ready to continue..."
        read
    fi
    
    terraform init
    print_success "Terraform initialized"
    
    cd ..
    echo ""
}

# Plan Terraform deployment
plan_terraform() {
    print_header "Planning Terraform Deployment"
    
    cd terraform
    terraform plan -out=tfplan
    print_success "Terraform plan created"
    
    print_info "Review the plan above. Press Enter to continue or Ctrl+C to cancel..."
    read
    
    cd ..
    echo ""
}

# Apply Terraform
apply_terraform() {
    print_header "Applying Terraform Configuration"
    
    cd terraform
    terraform apply tfplan
    print_success "Infrastructure deployed"
    
    # Get outputs
    ACR_NAME=$(terraform output -raw container_registry_name)
    ACR_LOGIN_SERVER=$(terraform output -raw container_registry_login_server)
    RESOURCE_GROUP=$(terraform output -raw resource_group_name)
    
    cd ..
    echo ""
    
    # Export for use in other functions
    export ACR_NAME
    export ACR_LOGIN_SERVER
    export RESOURCE_GROUP
}

# Build and push Docker images
build_and_push_images() {
    print_header "Building and Pushing Docker Images"
    
    # Login to ACR
    print_info "Logging into Azure Container Registry..."
    az acr login --name "$ACR_NAME"
    print_success "Logged into ACR"
    
    # Build API image
    print_info "Building API Docker image..."
    docker build -t "$ACR_LOGIN_SERVER/helloworld-api:latest" \
        -f src/HelloWorldBlazor.Api/Dockerfile \
        ./src
    print_success "API image built"
    
    # Build Client image
    print_info "Building Client Docker image..."
    docker build -t "$ACR_LOGIN_SERVER/helloworld-client:latest" \
        -f src/HelloWorldBlazor.Client/Dockerfile \
        ./src
    print_success "Client image built"
    
    # Push API image
    print_info "Pushing API image to ACR..."
    docker push "$ACR_LOGIN_SERVER/helloworld-api:latest"
    print_success "API image pushed"
    
    # Push Client image
    print_info "Pushing Client image to ACR..."
    docker push "$ACR_LOGIN_SERVER/helloworld-client:latest"
    print_success "Client image pushed"
    
    echo ""
}

# Restart containers
restart_containers() {
    print_header "Restarting Container Instances"
    
    # Get container names from Terraform
    cd terraform
    API_CONTAINER=$(terraform output -json deployment_summary | jq -r '.api_container_ip' | xargs -I {} az container list --resource-group "$RESOURCE_GROUP" --query "[?ipAddress.ip=='{}'].name" -o tsv)
    CLIENT_CONTAINER=$(terraform output -json deployment_summary | jq -r '.client_container_ip' | xargs -I {} az container list --resource-group "$RESOURCE_GROUP" --query "[?ipAddress.ip=='{}'].name" -o tsv)
    cd ..
    
    # Restart API container
    print_info "Restarting API container..."
    az container restart --resource-group "$RESOURCE_GROUP" --name "$API_CONTAINER"
    print_success "API container restarted"
    
    # Restart Client container
    print_info "Restarting Client container..."
    az container restart --resource-group "$RESOURCE_GROUP" --name "$CLIENT_CONTAINER"
    print_success "Client container restarted"
    
    echo ""
}

# Display deployment info
display_deployment_info() {
    print_header "Deployment Complete!"
    
    cd terraform
    
    FRONTDOOR_URL=$(terraform output -raw frontdoor_endpoint_url)
    
    echo ""
    print_success "Application deployed successfully!"
    echo ""
    print_info "Application URL: $FRONTDOOR_URL"
    echo ""
    print_info "Next steps:"
    echo "  1. Wait 2-3 minutes for containers to start"
    echo "  2. Visit $FRONTDOOR_URL"
    echo "  3. Check logs: ./scripts/view-logs.sh"
    echo "  4. Monitor: Open Azure Portal → Application Insights"
    echo ""
    
    cd ..
}

# Main deployment flow
main() {
    print_header "Blazor WebAssembly + ASP.NET Core API Deployment"
    echo ""
    
    check_prerequisites
    init_terraform
    plan_terraform
    apply_terraform
    build_and_push_images
    restart_containers
    display_deployment_info
    
    print_success "Deployment script completed!"
}

# Run main function
main

# Made with Bob
