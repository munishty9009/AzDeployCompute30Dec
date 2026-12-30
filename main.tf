resource  "azurerm_resource_group" "main" {
  name = "rg-${var.application_name}-${var.environment_name}"
  location = var.primary_location
}
resource "azurerm_virtual_network" "main" {
  name                = "vnet-${var.application_name}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = ["25.0.0.0/22"]
}
