variable "environment" {
  type = string
  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be one of dev, test or prod."
  }
}

variable "owner" {
  type = string
  validation {
    condition     = can(regex("^[A-Za-z0-9-]+$", var.owner))
    error_message = "owner may only contain letters, digits and hyphens."
  }
}

variable "costcentre" {
  type = string
  validation {
    condition     = can(regex("^[A-Za-z0-9-]+$", var.costcentre))
    error_message = "costcentre may only contain letters, digits and hyphens."
  }
}

variable "location" {
  type    = string
  default = "swedencentral"
  validation {
    condition     = contains(["swedencentral"], var.location)
    error_message = "location must be swedencentral for this workshop."
  }
}

variable "resource_group_name" {
  type = string
}

variable "hub" {
  type = object({
    name                              = string
    address_space                     = list(string)
    firewall_subnet_prefix            = string
    firewall_management_subnet_prefix = string
    shared_subnet_prefix              = string
  })
  validation {
    condition     = alltrue([for c in var.hub.address_space : can(cidrhost(c, 0))]) && can(regex("/26$", var.hub.firewall_subnet_prefix)) && can(regex("/26$", var.hub.firewall_management_subnet_prefix))
    error_message = "Hub address_space must be valid CIDRs, and both firewall subnets must be /26."
  }
}

variable "spokes" {
  type = map(object({
    address_space          = list(string)
    workload_subnet_prefix = string
    vm_size                = string
    admin_username         = string
  }))
  validation {
    condition     = length(var.spokes) >= 2 && alltrue([for s in var.spokes : alltrue([for c in s.address_space : can(cidrhost(c, 0))]) && can(cidrhost(s.workload_subnet_prefix, 0))])
    error_message = "Define at least two spokes with valid CIDR ranges."
  }
}

variable "allowed_flows" {
  type = list(object({
    from = string
    to   = string
  }))
  default = []
  validation {
    condition     = alltrue([for f in var.allowed_flows : f.from != f.to && contains(keys(var.spokes), f.from) && contains(keys(var.spokes), f.to)])
    error_message = "Each allowed flow must link two different existing spoke keys."
  }
}

variable "admin_ssh_public_key" {
  type = string
  validation {
    condition     = can(regex("^ssh-(ed25519|rsa) ", var.admin_ssh_public_key))
    error_message = "admin_ssh_public_key must be an OpenSSH public key."
  }
}
