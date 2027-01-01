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
resource "azurerm_network_security_group" "nsg1" {
  name                = "nsg1-${var.application_name}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  security_rule {
    name                       = "AllowRDP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
resource "azurerm_public_ip" "main" {
  name                = "pip-${var.application_name}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  allocation_method   = "Static"

  tags = {
    environment = "Production"
  }
}
resource "azurerm_network_interface" "main" {
  name                = "nic1-${var.application_name}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.Subnet1.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.main.id
  }
}
resource "azurerm_subnet_network_security_group_association" "main" {
  subnet_id                 = azurerm_subnet.Subnet1.id
  network_security_group_id = azurerm_network_security_group.nsg1.id
}
resource "azurerm_windows_virtual_machine" "main" {
  name                = "vm${var.application_name}"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  size                = "Standard_B1s"
  admin_username      = "adminuser"
  admin_password      = "Naman#123"
  network_interface_ids = [
    azurerm_network_interface.main.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
  identity {
    type= "SystemAssigned"
  }
}
resource "azurerm_virtual_machine_extension" "EntraLogin" {
  name                 = "AADLoginForWindows"
  virtual_machine_id   = azurerm_windows_virtual_machine.main.id
  publisher            = "Microsoft.Azure.ActiveDirectory"
  type                 = "AADLoginForWindows"
  type_handler_version = "1.0"
}
resource "azuread_group" "group1" {
  display_name     = "${var.application_name}-remote-access-users"
  owners           = ["fd0dcb4a-b952-4980-b8c0-d5bbbed91d31"]
  security_enabled = true
}

data "azuread_user" "members_object_id" {
 count = length (var.members)

 object_id = var.members[count.index].object_id
}


resource "azuread_group_member" "members_to_add" {
  count =length(var.members)

  group_object_id  = azuread_group.group1.object_id
  member_object_id = data.azuread_user.members_object_id[count.index].object_id
}


/*
resource "azuread_group_member" "member2" {
  group_object_id  = azuread_group.group1.object_id
  member_object_id = "9d597895-4a0c-4a28-9e0b-4e2fd5da1ca6"
}
*/


resource "azurerm_role_assignment" "entra_id_user_login" {
  scope = azurerm_windows_virtual_machine.main.id
  role_definition_name = "Virtual Machine User Login"
  principal_id = azuread_group.group1.object_id
}