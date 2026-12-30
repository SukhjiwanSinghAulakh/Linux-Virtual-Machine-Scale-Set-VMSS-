resource "azurerm_linux_virtual_machine_scale_set" "vmss" {
  for_each = var.virtual_machine_scale_sets

  name = "${lower(var.environment)}-vmss-${each.value.name}"

  resource_group_name = data.azurerm_resource_group.rg[each.key].name
  location            = each.value.location

  sku       = each.value.sku
  instances = each.value.instances
    # Enable System Assigned Managed Identity
  identity {
    type = "SystemAssigned"
  }
  admin_username                  = each.value.admin_username
  disable_password_authentication = each.value.admin_password == null

    admin_password = each.value.admin_password

    dynamic "admin_ssh_key" {
    for_each = each.value.public_key != null ? [1] : []

    content {
        username   = each.value.admin_username
        public_key = each.value.public_key
    }
    }
  source_image_reference {
    publisher = each.value.image.publisher
    offer     = each.value.image.offer
    sku       = each.value.image.sku
    version   = each.value.image.version
  }

  os_disk {
    caching              = each.value.os_disk.caching
    storage_account_type = each.value.os_disk.storage_account_type
    disk_size_gb         = each.value.os_disk.disk_size_gb
  }

  network_interface {
    name    = "${lower(var.environment)}-nic-${each.value.name}"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = data.azurerm_subnet.subnet[each.key].id
    }
  }

  upgrade_mode = each.value.upgrade_mode

  tags = merge(
    each.value.tags,
    {
      Environment = upper(var.environment)
    }
  )
}

resource "azurerm_role_assignment" "vmss_kv" {
  for_each = var.private_key_vaults

  scope = data.azurerm_key_vault.kv[each.key].id

  role_definition_name = "Key Vault Secrets User"

  principal_id = azurerm_linux_virtual_machine_scale_set.vmss[
    each.value.vmss_key
  ].identity[0].principal_id

  principal_type = "ServicePrincipal"
}