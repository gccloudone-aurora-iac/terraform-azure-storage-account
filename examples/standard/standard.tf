#################
### Providers ###
#################

provider "azurerm" {
  features {}
}

variable "allowed_ip_addresses" {
  description = "Public IPv4 addresses and CIDR ranges allowed through the Storage Account firewall."
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.allowed_ip_addresses) > 0
    error_message = "Provide at least one public IPv4 address or CIDR range for this example."
  }
}

####################################
### Azure Resource Prerequisites ###
####################################

resource "azurerm_resource_group" "example" {
  name     = "example-storage-rg"
  location = "canada central"
}

########################
### Storage Account ####
########################

module "example_storage" {
  source = "../../"

  naming_convention = "gc"
  user_defined      = "example"

  azure_resource_attributes = {
    department_code = "Gc"
    owner           = "ABC"
    project         = "aur"
    environment     = "dev"
    location        = azurerm_resource_group.example.location
    instance        = 0
  }

  resource_group_name = azurerm_resource_group.example.name

  public_network_access_enabled = true
  network_default_action        = "Deny"
  ip_rules                      = var.allowed_ip_addresses

  hns_enabled = true
  containers = [
    "container1",
    "container2"
  ]

  tags = {
    env = "development"
  }
}
