variable "name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tags" {
  type = map(string)
}

variable "address_space" {
  type = list(string)
}

variable "firewall_subnet_prefix" {
  type = string
}

variable "firewall_management_subnet_prefix" {
  type = string
}

variable "shared_subnet_prefix" {
  type = string
}

variable "icmp_allow_rules" {
  type = list(object({
    name        = string
    source      = string
    destination = string
  }))
  default = []
}
