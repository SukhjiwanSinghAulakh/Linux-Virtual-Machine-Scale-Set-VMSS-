variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "uat", "prod"], lower(var.environment))
    error_message = "Environment must be dev, uat, or prod."
  }
}

variable "virtual_machine_scale_sets" {
  type = map(object({
    name                  = string
    resource_group_name   = string
    virtual_network_name  = string
    subnet_name           = string
    location              = string
    sku       = string
    instances = number

    admin_username = string
    public_key     = string

    upgrade_mode = optional(string, "Manual")

    image = object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
    })

    os_disk = optional(object({
      caching              = optional(string, "ReadWrite")
      storage_account_type = optional(string, "Standard_LRS")
      disk_size_gb         = optional(number, 30)
    }), {})

    tags = optional(map(string), {})
  }))
}