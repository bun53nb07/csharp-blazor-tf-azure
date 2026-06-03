#!/bin/bash
# Script to view container logs from Azure Container Instances

set -e

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
NC='\033[0m'

print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_info() {
    echo -e "${GREEN}$1${NC}"
}

# Get resource group from Terraform
cd terraform
RESOURCE_GROUP=$(terraform output -raw resource_group_name 2>/dev/null)

if [ -z "$RESOURCE_GROUP" ]; then
    echo "Error: Could not get resource group from Terraform. Have you deployed?"
    exit 1
fi

# Get container names
API_CONTAINER=$(az container list --resource-group "$RESOURCE_GROUP" --query "[?contains(name, 'api')].name" -o tsv)
CLIENT_CONTAINER=$(az container list --resource-group "$RESOURCE_GROUP" --query "[?contains(name, 'client')].name" -o tsv)

cd ..

# Menu
echo ""
print_header "Container Logs Viewer"
echo ""
echo "1) View API logs"
echo "2) View Client logs"
echo "3) Follow API logs (live)"
echo "4) Follow Client logs (live)"
echo "5) View both logs"
echo "6) Exit"
echo ""
read -p "Select an option: " choice

case $choice in
    1)
        print_info "API Logs:"
        az container logs --resource-group "$RESOURCE_GROUP" --name "$API_CONTAINER"
        ;;
    2)
        print_info "Client Logs:"
        az container logs --resource-group "$RESOURCE_GROUP" --name "$CLIENT_CONTAINER"
        ;;
    3)
        print_info "Following API logs (Ctrl+C to stop):"
        az container logs --resource-group "$RESOURCE_GROUP" --name "$API_CONTAINER" --follow
        ;;
    4)
        print_info "Following Client logs (Ctrl+C to stop):"
        az container logs --resource-group "$RESOURCE_GROUP" --name "$CLIENT_CONTAINER" --follow
        ;;
    5)
        print_info "API Logs:"
        az container logs --resource-group "$RESOURCE_GROUP" --name "$API_CONTAINER"
        echo ""
        print_info "Client Logs:"
        az container logs --resource-group "$RESOURCE_GROUP" --name "$CLIENT_CONTAINER"
        ;;
    6)
        echo "Exiting..."
        exit 0
        ;;
    *)
        echo "Invalid option"
        exit 1
        ;;
esac

# Made with Bob
