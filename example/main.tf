resource "azurerm_resource_group" "example" {
  name     = "rg-${var.name}"
  location = var.location
}
locals {
  context = {
    resource_group_name = azurerm_resource_group.example.name
    location            = azurerm_resource_group.example.location
    tags                = { environment = "dev", managed_by = "terraform", repo = "tf-module-network-security-group" }
  }
}
module "example" {
  source  = "../"
  name    = var.name
  context = local.context
  rules   = { deny = { priority = 4000, direction = "Inbound", access = "Deny", protocol = "*", destination_ports = ["*"], sources = ["*"], destination = "*" } }
}
