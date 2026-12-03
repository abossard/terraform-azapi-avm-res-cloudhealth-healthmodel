terraform {
  required_version = ">= 1.11.0, < 2.0.0"

  required_providers {
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.14, < 3.0"
    }
  }
}

provider "azapi" {}

data "azapi_client_config" "current" {}

locals {
  name_suffix = var.name_suffix == null ? substr(sha1("${data.azapi_client_config.current.subscription_id}:defaults"), 0, 6) : var.name_suffix
}

resource "azapi_resource" "resource_group" {
  location  = "centralus"
  name      = "rg-hm-default-${local.name_suffix}"
  parent_id = data.azapi_client_config.current.subscription_resource_id
  type      = "Microsoft.Resources/resourceGroups@2024-11-01"
  body = {
    properties = {}
  }
  response_export_values = []
}

module "health_model" {
  source = "../.."

  location         = azapi_resource.resource_group.location
  name             = "hm-default-${local.name_suffix}"
  parent_id        = azapi_resource.resource_group.id
  enable_telemetry = var.enable_telemetry
}
