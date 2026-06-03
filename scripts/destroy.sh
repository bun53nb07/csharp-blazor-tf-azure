#!/bin/bash
# Script to destroy Azure infrastructure created by Terraform

set -e

# Colors
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_header "Destroy Azure Infrastructure"
echo ""

print_warning "This will destroy ALL resources created by Terraform!"
print_warning "This action CANNOT be undone!"
echo ""

# Get resource group name
cd terraform
RESOURCE_GROUP=$(terraform output -raw resource_group_name 2>/dev/null || echo "")

if [ -z "$RESOURCE_GROUP" ]; then
    print_error "Could not get resource group from Terraform."
    print_error "Infrastructure may not be deployed or Terraform state is missing."
    exit 1
fi

echo "Resource Group to be destroyed: $RESOURCE_GROUP"
echo ""

# List resources that will be destroyed
print_warning "Resources that will be destroyed:"
terraform show -json | jq -r '.values.root_module.resources[].address' 2>/dev/null || echo "Unable to list resources"
echo ""

# Confirmation
read -p "Type 'yes' to confirm destruction: " confirmation

if [ "$confirmation" != "yes" ]; then
    echo "Destruction cancelled."
    exit 0
fi

echo ""
print_header "Destroying Infrastructure"

# Run terraform destroy
terraform destroy -auto-approve

cd ..

echo ""
print_header "Destruction Complete"
echo ""
echo "All Azure resources have been destroyed."
echo "Terraform state has been updated."
echo ""

# Made with Bob
