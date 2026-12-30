
data "azurerm_resource_group" "rg" {
  for_each = var.virtual_machine_scale_sets

  name = each.value.resource_group_name
}

data "azurerm_subnet" "subnet" {
  for_each = var.virtual_machine_scale_sets

  name                 = each.value.subnet_name
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = data.azurerm_resource_group.rg[each.key].name
}
# Existing Key Vault lookup
data "azurerm_key_vault" "kv" {
  for_each = var.private_key_vaults

  name                = each.value.key_vault_name
  resource_group_name = each.value.key_vault_resource_group_name
}