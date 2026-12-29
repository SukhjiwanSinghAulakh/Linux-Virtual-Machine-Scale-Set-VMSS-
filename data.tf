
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
