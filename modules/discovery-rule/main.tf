resource "azapi_resource" "this" {
  name      = var.name
  parent_id = var.parent_id
  type      = var.resource_types.cloudhealth_healthmodels_discoveryrules
  body = {
    properties = {
      addRecommendedSignals   = var.add_recommended_signals
      addResourceHealthSignal = var.add_resource_health_signal
      authenticationSetting   = var.authentication_setting
      discoverRelationships   = var.discover_relationships
      displayName             = var.display_name
      specification           = local.specification
    }
  }
  ignore_body_changes    = length(var.ignore_body_changes.cloudhealth_healthmodels_discoveryrules) > 0 ? var.ignore_body_changes.cloudhealth_healthmodels_discoveryrules : null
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
}
