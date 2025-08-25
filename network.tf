
## Resource group
variable "location" {
  type = string
  default = "canadacentral"
}
variable "resource_group_name" {
  default = "dyu-cac-rg"
}
resource "azurerm_resource_group" "vpn" {
  name     = var.resource_group_name
  location = var.location
}

## VNET
variable "vnet_name" {
  default = "dyu-cac-vnet"
}
resource "azurerm_virtual_network" "vpn" {
  name                = var.vnet_name
  location            = azurerm_resource_group.vpn.location
  resource_group_name = azurerm_resource_group.vpn.name
  address_space       = ["10.0.0.0/16"]
}
resource "azurerm_subnet" "vpn" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.vpn.name
  virtual_network_name = azurerm_virtual_network.vpn.name
  address_prefixes     = ["10.0.0.0/24"]
}

