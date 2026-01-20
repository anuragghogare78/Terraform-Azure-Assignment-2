terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"

    }
  }
}

provider "azurerm" {

  subscription_id = "ad119bcf-5ba4-4a76-b46f-655da5400a96"
  features {

  }

}

resource "azurerm_resource_group" "pet-rg" {
  name     = "pet"
  location = "westeurope"

  tags = {
    name = "pet"
  }

}

resource "azurerm_virtual_network" "vnet" {

  name                = "pet-vnet"
  location            = azurerm_resource_group.pet-rg.location
  resource_group_name = azurerm_resource_group.pet-rg.name
  address_space       = ["10.0.0.0/16"]

}

resource "azurerm_subnet" "subnet" {
  name                 = "pet-subnet"
  resource_group_name  = azurerm_resource_group.pet-rg.name
  address_prefixes     = ["10.0.0.0/16"]
  virtual_network_name = azurerm_virtual_network.vnet.name
}

resource "azurerm_public_ip" "publicip" {

  name                = "pet-publicip"
  location            = azurerm_resource_group.pet-rg.location
  resource_group_name = azurerm_resource_group.pet-rg.name
  allocation_method   = "Static"
  sku                 = "Standard"

}

resource "azurerm_network_interface" "nic" {
  name                = "pet-nic"
  location            = azurerm_resource_group.pet-rg.location
  resource_group_name = azurerm_resource_group.pet-rg.name

  ip_configuration {
    name                          = "Internal"
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.subnet.id
    public_ip_address_id          = azurerm_public_ip.publicip.id

  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                = "pet-vm"
  location            = azurerm_resource_group.pet-rg.location
  resource_group_name = azurerm_resource_group.pet-rg.name
  size                = "Standard_D2als_v6"
  admin_username      = "devadminuser"

  network_interface_ids = [azurerm_network_interface.nic.id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = file("${path.module}/keys/id_rsa.pub")
  }


  os_disk {

    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"

  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "20_04-LTS"
    version   = "latest"
  }
}