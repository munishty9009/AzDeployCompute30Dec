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
resource "azurerm_subnet" "Subnet1" {
  name                 = "subnet1-${var.application_name}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["25.0.0.0/24"]
}
resource "azurerm_subnet" "Subnet2" {
  name                 = "subnet2-${var.application_name}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["25.0.1.0/24"]
}
resource "azurerm_subnet" "Subnet2" {
  name                 = "subnet2-${var.application_name}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["25.0.2.0/24"]
}
resource "azurerm_subnet" "Subnet3" {
  name                 = "subnet3-${var.application_name}"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["25.0.3.0/24"]
}
