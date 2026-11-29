resource "azurerm_network_security_group" "this" {
  name                = var.name
  resource_group_name = var.context.resource_group_name
  location            = var.context.location
  tags                = var.context.tags
  dynamic "security_rule" {
    for_each = var.rules
    content {
      name                       = security_rule.key
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = "*"
      destination_port_range     = length(security_rule.value.destination_ports) == 1 ? security_rule.value.destination_ports[0] : null
      destination_port_ranges    = length(security_rule.value.destination_ports) == 1 ? null : security_rule.value.destination_ports
      source_address_prefix      = length(security_rule.value.sources) == 1 ? security_rule.value.sources[0] : null
      source_address_prefixes    = length(security_rule.value.sources) == 1 ? null : security_rule.value.sources
      destination_address_prefix = security_rule.value.destination
    }
  }
}
