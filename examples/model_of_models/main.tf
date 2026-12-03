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
  name_suffix = var.name_suffix == null ? substr(sha1("${data.azapi_client_config.current.subscription_id}:model-of-models"), 0, 6) : var.name_suffix
}

resource "azapi_resource" "resource_group" {
  location  = "centralus"
  name      = "rg-hm-models-${local.name_suffix}"
  parent_id = data.azapi_client_config.current.subscription_resource_id
  type      = "Microsoft.Resources/resourceGroups@2024-11-01"
  body = {
    properties = {}
  }
  response_export_values = []
}

module "child" {
  source = "../.."

  location         = azapi_resource.resource_group.location
  name             = "hm-child-${local.name_suffix}"
  parent_id        = azapi_resource.resource_group.id
  enable_telemetry = var.enable_telemetry
}

module "parent" {
  source = "../.."

  location  = azapi_resource.resource_group.location
  name      = "hm-parent-${local.name_suffix}"
  parent_id = azapi_resource.resource_group.id
  authentication_settings = {
    system = {
      name                  = "auth-system"
      managed_identity_name = "SystemAssigned"
    }
  }
  enable_telemetry = var.enable_telemetry
  entities = {
    embedded_child = {
      name         = "embedded-child"
      display_name = "Child health model"
      signal_groups = {
        embedded_health_model = {
          authentication_setting = "auth-system"
          resource_id            = module.child.resource_id
        }
      }
    }
  }
  managed_identities = {
    system_assigned = true
  }
  relationships = {
    root_child = {
      name               = "root-child"
      parent_entity_name = "hm-parent-${local.name_suffix}"
      child_entity_name  = "embedded-child"
    }
  }
}
