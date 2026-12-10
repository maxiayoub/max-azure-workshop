environment         = "prod"
owner               = "maxiayoub"
costcentre          = "CC-WORKSHOP-001"
location            = "swedencentral"
resource_group_name = "rg-network-swc"

hub = {
  name                              = "hub-prod"
  address_space                     = ["10.0.0.0/16"]
  firewall_subnet_prefix            = "10.0.0.0/26"
  firewall_management_subnet_prefix = "10.0.0.64/26"
  shared_subnet_prefix              = "10.0.1.0/24"
}

spokes = {
  spoke1 = {
    address_space          = ["10.1.0.0/16"]
    workload_subnet_prefix = "10.1.0.0/24"
    vm_size                = "Standard_B2as_v2"
    admin_username         = "azureuser"
  }
  spoke2 = {
    address_space          = ["10.2.0.0/16"]
    workload_subnet_prefix = "10.2.0.0/24"
    vm_size                = "Standard_B2as_v2"
    admin_username         = "azureuser"
  }
}

allowed_flows = [
  { from = "spoke1", to = "spoke2" }
]

admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDewcyksCnPiL5RqrW84ILVDfWLUf7Bz/lgAwofoO7u4 maxiayoub-workshop"
