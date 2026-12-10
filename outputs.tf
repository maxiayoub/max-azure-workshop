output "firewall_private_ip" {
  value = module.hub.firewall_private_ip
}

output "spoke_vm_private_ips" {
  value = { for name, spoke in module.spoke : name => spoke.vm_private_ip }
}
