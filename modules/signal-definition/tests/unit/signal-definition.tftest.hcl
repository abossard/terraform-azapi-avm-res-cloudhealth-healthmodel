mock_provider "azapi" {
  mock_data "azapi_client_config" {
    defaults = {
      subscription_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000000"
    }
  }
}

variables {
  enable_telemetry = false
  location         = "eastus2"
  name             = "metric-availability"
  parent_id        = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-health/providers/Microsoft.CloudHealth/healthmodels/hm-test"
  signal_kind      = "AzureResourceMetric"
  metric_namespace = "Microsoft.Storage/storageAccounts"
  metric_name      = "Availability"
  aggregation_type = "Average"
  time_grain       = "PT5M"
  evaluation_rules = {
    unhealthy_rule = {
      operator  = "LessThan"
      threshold = 99
    }
  }
}

run "metric_definition" {
  command = apply

  variables {
    resource_types = {
      cloudhealth_healthmodels_signaldefinitions = "Microsoft.CloudHealth/healthModels/signalDefinitions@2026-11-01"
    }
  }

  assert {
    condition     = length([azapi_resource.this]) == 1 && azapi_resource.this.body.properties.metricName == "Availability"
    error_message = "The submodule must create one Azure metric signal definition."
  }

  assert {
    condition     = azapi_resource.this.type == "Microsoft.CloudHealth/healthModels/signalDefinitions@2026-11-01"
    error_message = "The signal-definition resource type override must use its deterministic ARM-derived key."
  }

  assert {
    condition     = contains(try(azapi_resource.this.retry.error_message_regex, []), "ScopeLocked")
    error_message = "The submodule must retry only the lock-removal propagation error by default."
  }
}

run "missing_metric_name" {
  command = plan

  variables {
    metric_name = null
  }

  expect_failures = [
    azapi_resource.this,
  ]
}

run "valid_refresh_interval" {
  command = apply

  variables {
    refresh_interval = "PT2H"
  }

  assert {
    condition     = azapi_resource.this.body.properties.refreshInterval == "PT2H"
    error_message = "A supported refresh interval must reach the signal definition body."
  }
}

run "invalid_refresh_interval" {
  command = plan

  variables {
    refresh_interval = "PT3H"
  }

  expect_failures = [
    var.refresh_interval,
  ]
}

run "dynamic_unhealthy_rule" {
  command = apply

  variables {
    evaluation_rules = {
      unhealthy_rule = {
        operator    = "Dynamic"
        sensitivity = "High"
      }
    }
  }

  assert {
    condition = (
      azapi_resource.this.body.properties.evaluationRules.unhealthyRule.operator == "Dynamic" &&
      azapi_resource.this.body.properties.evaluationRules.unhealthyRule.sensitivity == "High" &&
      toset(keys(azapi_resource.this.body.properties.evaluationRules.unhealthyRule)) == toset(["operator", "sensitivity", "threshold"])
    )
    error_message = "A valid unhealthy Dynamic rule must preserve sensitivity and omit the removed look-back field."
  }
}

run "dynamic_rule_missing_configuration" {
  command = plan

  variables {
    evaluation_rules = {
      unhealthy_rule = {
        operator = "Dynamic"
      }
    }
  }

  expect_failures = [
    var.evaluation_rules,
  ]
}

run "dynamic_rule_rejects_threshold" {
  command = plan

  variables {
    evaluation_rules = {
      unhealthy_rule = {
        operator    = "Dynamic"
        sensitivity = "High"
        threshold   = 99
      }
    }
  }

  expect_failures = [
    var.evaluation_rules,
  ]
}

run "degraded_dynamic_rule" {
  command = plan

  variables {
    evaluation_rules = {
      degraded_rule = {
        operator = "Dynamic"
      }
      unhealthy_rule = {
        operator  = "LessThan"
        threshold = 99
      }
    }
  }

  expect_failures = [
    var.evaluation_rules,
  ]
}

run "static_rule_rejects_dynamic_fields" {
  command = plan

  variables {
    evaluation_rules = {
      unhealthy_rule = {
        operator    = "LessThan"
        threshold   = 99
        sensitivity = "High"
      }
    }
  }

  expect_failures = [
    var.evaluation_rules,
  ]
}

run "invalid_dynamic_rule_enums" {
  command = plan

  variables {
    evaluation_rules = {
      unhealthy_rule = {
        operator    = "Dynamic"
        sensitivity = "Extreme"
      }
    }
  }

  expect_failures = [
    var.evaluation_rules,
  ]
}

run "invalid_parent" {
  command = plan

  variables {
    parent_id = "/subscriptions/invalid"
  }

  expect_failures = [
    var.parent_id,
  ]
}
