# Linux Virtual Machine Scale Set (VMSS) – Terraform Module

## Overview

This Terraform module provisions an Azure Linux Virtual Machine Scale Set (VMSS) using reusable and configurable Terraform code.

The module supports:

- Azure Linux Virtual Machine Scale Set deployment.
- Existing Resource Group integration.
- Existing Virtual Network and Subnet integration.
- Configurable VM SKU and instance count.
- Ubuntu Linux image configuration.
- Configurable OS disk settings.
- Password-based or SSH public key authentication.
- Upgrade mode configuration.
- Custom resource tags.
- Optional Key Vault integration for securely retrieving VM credentials.

## Architecture

The Terraform module uses the following Azure resources and services:

- Azure Resource Group
- Azure Virtual Network
- Azure Subnet
- Azure Linux Virtual Machine Scale Set
- Azure Key Vault (for credentials, when configured)

## Repository

GitHub Repository:

https://github.com/SukhjiwanSinghAulakh/Linux-Virtual-Machine-Scale-Set-VMSS-

## Prerequisites

Before using this module, ensure you have:

1. Azure subscription.
2. Terraform installed.
3. Azure CLI installed and authenticated.
4. Existing Resource Group.
5. Existing Virtual Network and Subnet.
6. Required Azure RBAC permissions.

Recommended Azure permission: **Contributor** on the target Resource Group.

For Key Vault secret access, assign **Key Vault Secrets User** when using Azure RBAC authorization.

## Module Usage

Add the following configuration to your root `main.tf`:

```hcl
module "Linux_VMSS" {
  depends_on = [
    module.network_interfaces
  ]

  source = "git::https://github.com/SukhjiwanSinghAulakh/Linux-Virtual-Machine-Scale-Set-VMSS-.git"

  virtual_machine_scale_sets = var.virtual_machine_scale_sets
  environment                = var.environment
}
```

## Variables Configuration

Add the following configuration to your `terraform.tfvars`:

```hcl
environment = "dev"

virtual_machine_scale_sets = {
  frontend = {
    name                 = "frontend"
    resource_group_name  = "dev-rg-india"
    virtual_network_name = "dev-vnet-micro"
    location             = "East US"
    subnet_name          = "dev-subnet-micro-aks"

    sku       = "Standard_D2s_v4"
    instances = 2

    admin_username = "azureuser"
    admin_password = "REPLACE_WITH_SECURE_SECRET"

    upgrade_mode = "Manual"

    image = {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-jammy"
      sku       = "22_04-lts-gen2"
      version   = "latest"
    }

    os_disk = {
      caching              = "ReadWrite"
      storage_account_type = "Standard_LRS"
      disk_size_gb         = 30
    }

    tags = {
      Project     = "Azure-Terraform"
      Environment = "dev"
    }
  }
}
```

**Security:** Do not commit actual passwords or secrets to GitHub. Use Key Vault or secure pipeline variables.

## Key Vault Configuration

Example configuration for mapping a Key Vault to a VMSS:

```hcl
private_key_vaults = {
  micro = {
    key_vault_name                = "dev-kv-micro"
    key_vault_resource_group_name = "dev-rg-india"

    # VMSS map key
    vmss_key = "frontend"
  }
}
```

Variable definition:

```hcl
variable "private_key_vaults" {
  type = map(object({
    key_vault_name                = string
    key_vault_resource_group_name = string
    vmss_key                      = string
  }))

  default = {}
}
```

Note: The Key Vault integration must be implemented and connected inside the module. If the module accepts this input, pass it in the module block as well:

```hcl
private_key_vaults = var.private_key_vaults
```

The identity used by Terraform must have permission to read the required Key Vault secret.

## Input Variables

| Variable | Description | Required |
|---|---|---|
| environment | Environment name | Yes |
| virtual_machine_scale_sets | VMSS configuration map | Yes |
| name | VMSS name identifier | Yes |
| resource_group_name | Existing Resource Group name | Yes |
| virtual_network_name | Existing VNet name | Yes |
| location | Azure region | Yes |
| subnet_name | Existing subnet name | Yes |
| sku | Azure VM SKU | Yes |
| instances | Number of VMSS instances | Yes |
| admin_username | Linux administrator username | Yes |
| admin_password | Administrator password | No |
| public_key | SSH public key | No |
| upgrade_mode | VMSS upgrade mode | No |
| image | Linux image configuration | Yes |
| os_disk | OS disk configuration | No |
| tags | Resource tags | No |

## Deployment Commands

Initialize Terraform:

```powershell
terraform init
```

Validate configuration:

```powershell
terraform validate
```

Format Terraform files:

```powershell
terraform fmt -recursive
```

Review deployment plan:

```powershell
terraform plan
```

Deploy resources:

```powershell
terraform apply
```

Destroy resources:

```powershell
terraform destroy
```

## Important Notes

- The Resource Group, Virtual Network and Subnet must exist before deployment.
- VM SKU availability depends on the selected Azure region and subscription quota.
- Key Vault access must be configured separately.
- Use SSH authentication for production environments where possible.
- Always review the Terraform plan before applying changes.

## Author

**Sukhjiwan Singh**

GitHub: https://github.com/SukhjiwanSinghAulakh

LinkedIn: https://linkedin.com/in/sukhjiwansingh

## License

Use and modify this module according to your organization's Terraform and Azure standards.
