resource "azapi_update_resource" "root_entity" {
  resource_id = "${azapi_resource.this.id}/entities/${var.name}"
  type        = local.root_entity_resource_type
  body = {
    properties = local.root_entity_properties
  }
  locks                  = [azapi_resource.this.id]
  response_export_values = []
  retry                  = var.retry

  dynamic "timeouts" {
    for_each = var.timeouts == null ? [] : [var.timeouts]

    content {
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}
