output "vnet_id" {
  value = azurerm_virtual_network.this.id
}

output "vm_private_ip" {
  value = azurerm_network_interface.vm.private_ip_address
}
