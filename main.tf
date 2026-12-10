locals {
  tags = {
    owner       = var.owner
    environment = var.environment
    managed_by  = "terraform"
    costcentre  = var.costcentre
  }

  spoke_workload_prefixes = { for name, spoke in var.spokes : name => spoke.workload_subnet_prefix }
}

module "hub" {
  source = "./modules/hub"

  name                              = var.hub.name
  location                          = var.location
  resource_group_name               = var.resource_group_name
  tags                              = local.tags
  address_space                     = var.hub.address_space
  firewall_subnet_prefix            = var.hub.firewall_subnet_prefix
  firewall_management_subnet_prefix = var.hub.firewall_management_subnet_prefix
  shared_subnet_prefix              = var.hub.shared_subnet_prefix

  icmp_allow_rules = [
    for flow in var.allowed_flows : {
      name        = "allow-icmp-${flow.from}-to-${flow.to}"
      source      = local.spoke_workload_prefixes[flow.from]
      destination = local.spoke_workload_prefixes[flow.to]
    }
  ]
}

module "spoke" {
  source   = "./modules/spoke"
  for_each = var.spokes

  name                    = each.key
  location                = var.location
  resource_group_name     = var.resource_group_name
  tags                    = local.tags
  address_space           = each.value.address_space
  workload_subnet_prefix  = each.value.workload_subnet_prefix
  vm_size                 = each.value.vm_size
  admin_username          = each.value.admin_username
  admin_ssh_public_key    = var.admin_ssh_public_key
  hub_vnet_id             = module.hub.vnet_id
  hub_vnet_name           = module.hub.vnet_name
  hub_resource_group_name = var.resource_group_name
  firewall_private_ip     = module.hub.firewall_private_ip
  remote_spoke_prefixes   = { for name, prefix in local.spoke_workload_prefixes : name => prefix if name != each.key }
}
