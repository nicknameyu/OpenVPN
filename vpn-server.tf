
variable "vpn_name" {
  default = "openvpn"
}
variable "sshkey_path" {
  default = "~/.ssh/id_rsa.pub"
}
resource "azurerm_public_ip" "vpn" {
  name                = "${var.vpn_name}-pip"
  resource_group_name = azurerm_resource_group.vpn.name
  location            = azurerm_resource_group.vpn.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_security_group" "vpn" {
  name                = "${var.vpn_name}-sg"
  location            = azurerm_resource_group.vpn.location
  resource_group_name = azurerm_resource_group.vpn.name

  security_rule {
    name                       = "ssh"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefixes    = ["0.0.0.0/0"]
    destination_address_prefix = "10.0.0.0/24"
  }
  security_rule {
    name                       = "https"
    priority                   = 101
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefixes    = ["0.0.0.0/0"]
    destination_address_prefix = "10.0.0.0/24"
  }
  security_rule {
    name                       = "mgmt"
    priority                   = 102
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "943"
    source_address_prefixes    = ["0.0.0.0/0"]
    destination_address_prefix = "10.0.0.0/24"
  }

  security_rule {
    name                       = "comm-udp"
    priority                   = 104
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "1194"
    source_address_prefixes    = ["0.0.0.0/0"]
    destination_address_prefix = "10.0.0.0/24"
  }
}


resource "azurerm_network_interface" "vpn" {
  name                = "${var.vpn_name}-nic"
  location            = azurerm_resource_group.vpn.location
  resource_group_name = azurerm_resource_group.vpn.name

  ip_configuration {
    name                          = "ip1"
    subnet_id                     = azurerm_subnet.vpn.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vpn.id
  }
}

resource "azurerm_network_interface_security_group_association" "vpn" {
  network_interface_id      = azurerm_network_interface.vpn.id
  network_security_group_id = azurerm_network_security_group.vpn.id
}
resource "azurerm_linux_virtual_machine" "vpn" {
  name                = var.vpn_name
  resource_group_name = azurerm_resource_group.vpn.name
  location            = azurerm_resource_group.vpn.location
  size                = "Standard_DS1_v2"
  admin_username      = "openvpn"
  disable_password_authentication = true
  network_interface_ids = [
    azurerm_network_interface.vpn.id,
  ]

  admin_ssh_key {
    username   = "openvpn"
    public_key = file(var.sshkey_path)
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "openvpn"
    offer     = "openvpnas"
    sku       = "openvpnas"
    version   = "2.11.03"
  }
  plan {
    name      = "openvpnas"
    product   = "openvpnas"
    publisher = "openvpn"
  }
}

output "vpn_server_ip_address" {
  value = azurerm_public_ip.vpn.ip_address
}