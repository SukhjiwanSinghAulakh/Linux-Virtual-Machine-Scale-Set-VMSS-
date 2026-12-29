variable "environment" {
  type = string

  validation {
    condition     = contains(["dev", "uat", "prod"], lower(var.environment))
    error_message = "Environment must be dev, uat, or prod."
  }
}

variable "virtual_machine_scale_sets" {
  type = map(object({
    resource_group_name = string
    location            = string
    name           = string
    admin_username = string

    public_key     = optional(string)
    admin_password = optional(string)

    # Keep your other existing attributes here
  }))

  validation {
    condition = alltrue([
      for vmss in values(var.virtual_machine_scale_sets) :
      (vmss.public_key != null) != (vmss.admin_password != null)
    ])

    error_message = "Provide either public_key or admin_password. Both cannot be provided or omitted."
  }
}