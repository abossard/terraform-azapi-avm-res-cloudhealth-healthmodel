resource "azapi_resource" "this" {
  name      = var.name
  parent_id = var.parent_id
  type      = var.resource_types.cloudhealth_healthmodels_signaldefinitions
  body = {
    properties = local.properties
  }
  ignore_body_changes    = length(var.ignore_body_changes.cloudhealth_healthmodels_signaldefinitions) > 0 ? var.ignore_body_changes.cloudhealth_healthmodels_signaldefinitions : null
  ignore_null_property   = true
  response_export_values = []
  retry                  = var.retry

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }

  lifecycle {
    precondition {
      condition = (
        (var.evaluation_rules.degraded_rule == null || var.evaluation_rules.degraded_rule.operator != "Dynamic") &&
        alltrue([
          for rule in concat(
            var.evaluation_rules.degraded_rule == null ? [] : [var.evaluation_rules.degraded_rule],
            [var.evaluation_rules.unhealthy_rule],
            ) : rule.operator == "Dynamic" ? (
            rule.sensitivity != null &&
            rule.threshold == null &&
            try(contains(["Low", "Medium", "High"], rule.sensitivity), false)
            ) : (
            rule.sensitivity == null
          )
        ])
      )
      error_message = "Dynamic rules are valid only for unhealthy evaluation, require sensitivity, and must omit threshold; static rules must omit sensitivity."
    }

    precondition {
      condition     = contains(["PT1M", "PT5M", "PT10M", "PT15M", "PT30M", "PT1H", "PT2H"], var.refresh_interval)
      error_message = "refresh_interval must be PT1M, PT5M, PT10M, PT15M, PT30M, PT1H, or PT2H."
    }

    precondition {
      condition = var.signal_kind == "AzureResourceMetric" ? (
        var.metric_namespace != null &&
        var.metric_name != null &&
        var.aggregation_type != null &&
        var.time_grain != null
        ) : (
        var.query_text != null
      )
      error_message = "AzureResourceMetric requires metric_namespace, metric_name, aggregation_type, and time_grain; query kinds require query_text."
    }
  }
}
