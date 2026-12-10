mock_provider "azurerm" {}

variables {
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
      vm_size                = "Standard_B2s"
      admin_username         = "azureuser"
    }
    spoke2 = {
      address_space          = ["10.2.0.0/16"]
      workload_subnet_prefix = "10.2.0.0/24"
      vm_size                = "Standard_B2s"
      admin_username         = "azureuser"
    }
  }

  allowed_flows        = [{ from = "spoke1", to = "spoke2" }]
  admin_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl test@example.com"
}

run "valid_configuration_plans" {
  command = plan

  assert {
    condition     = length(keys(output.spoke_vm_private_ips)) == 2
    error_message = "Expected one VM per spoke."
  }
}

run "rejects_unknown_environment" {
  command = plan
  variables {
    environment = "staging"
  }
  expect_failures = [var.environment]
}

run "rejects_non_26_firewall_subnet" {
  command = plan
  variables {
    hub = {
      name                              = "hub-prod"
      address_space                     = ["10.0.0.0/16"]
      firewall_subnet_prefix            = "10.0.0.0/24"
      firewall_management_subnet_prefix = "10.0.0.64/26"
      shared_subnet_prefix              = "10.0.1.0/24"
    }
  }
  expect_failures = [var.hub]
}

run "rejects_flow_to_unknown_spoke" {
  command = plan
  variables {
    allowed_flows = [{ from = "spoke1", to = "spoke9" }]
  }
  expect_failures = [var.allowed_flows]
}
