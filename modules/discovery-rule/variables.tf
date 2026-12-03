variable "add_recommended_signals" {
  type        = string
  description = "Controls whether CloudHealth adds recommended signals."
  nullable    = false

  validation {
    condition     = contains(["Enabled", "Disabled"], var.add_recommended_signals)
    error_message = "`add_recommended_signals` must be `Enabled` or `Disabled`."
  }
}

variable "authentication_setting" {
  type        = string
  description = "The authentication setting name used by the discovery rule."
  nullable    = false
}

variable "discover_relationships" {
  type        = string
  description = "Controls whether CloudHealth discovers relationships."
  nullable    = false

  validation {
    condition     = contains(["Enabled", "Disabled"], var.discover_relationships)
    error_message = "`discover_relationships` must be `Enabled` or `Disabled`."
  }
}

variable "name" {
  type        = string
  description = "The discovery rule name."
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{1,258}[a-zA-Z0-9]$", var.name))
    error_message = "`name` must be 3-260 alphanumeric or hyphen characters and start and end with an alphanumeric character."
  }
}

variable "parent_id" {
  type        = string
  description = "The parent health model resource ID."
  nullable    = false

  validation {
    condition     = can(provider::azapi::parse_resource_id("Microsoft.CloudHealth/healthmodels", var.parent_id))
    error_message = "`parent_id` must be a valid CloudHealth health model resource ID."
  }
}

variable "specification" {
  type = object({
    kind                             = string
    resource_graph_query             = optional(string)
    application_insights_resource_id = optional(string)
  })
  description = "A Resource Graph query or Application Insights topology specification."
  nullable    = false

  validation {
    condition = var.specification.kind == "ResourceGraphQuery" ? (
      var.specification.resource_graph_query != null &&
      var.specification.application_insights_resource_id == null
      ) : var.specification.kind == "ApplicationInsightsTopology" ? (
      var.specification.application_insights_resource_id != null &&
      var.specification.resource_graph_query == null
    ) : false
    error_message = "ResourceGraphQuery requires only `resource_graph_query`; ApplicationInsightsTopology requires only `application_insights_resource_id`."
  }
  validation {
    condition     = var.specification.application_insights_resource_id == null || can(provider::azapi::parse_resource_id("Microsoft.Insights/components", var.specification.application_insights_resource_id))
    error_message = "`application_insights_resource_id` must identify a `Microsoft.Insights/components` resource."
  }
}

variable "add_resource_health_signal" {
  type        = string
  default     = null
  description = "Controls whether CloudHealth adds Resource Health signals."

  validation {
    condition     = var.add_resource_health_signal == null || contains(["Enabled", "Disabled"], var.add_resource_health_signal)
    error_message = "`add_resource_health_signal` must be `Enabled` or `Disabled`."
  }
}

variable "display_name" {
  type        = string
  default     = null
  description = "The display name."
}

variable "enable_telemetry" {
  type        = bool
  default     = true
  description = <<DESCRIPTION
This variable controls whether or not telemetry is enabled for the module.
For more information see <https://aka.ms/avm/telemetryinfo>.
If it is set to false, then no telemetry will be collected.
DESCRIPTION
  nullable    = false
}

variable "ignore_body_changes" {
  type = object({
    cloudhealth_healthmodels_discoveryrules = optional(list(string), [])
  })
  default     = {}
  description = <<DESCRIPTION
Body-relative paths to ignore on the discovery rule. Paths use dot notation.
The provider applies these private changes after apply. Remove a path to send the
value to Azure.
DESCRIPTION
  nullable    = false
}

variable "location" {
  type        = string
  default     = null
  description = "The Azure region for the telemetry deployment."

  validation {
    condition     = !var.enable_telemetry || var.location != null
    error_message = "The location must not be null when telemetry is enabled."
  }
}

variable "resource_types" {
  type = object({
    cloudhealth_healthmodels_discoveryrules = optional(string, "Microsoft.CloudHealth/healthmodels/discoveryrules@2026-11-01")
  })
  default     = {}
  description = <<DESCRIPTION
Override the AzAPI resource type and API version used by this submodule.

- `cloudhealth_healthmodels_discoveryrules` - The discovery rule resource managed by this submodule.
DESCRIPTION
  nullable    = false
}

variable "retry" {
  type = object({
    error_message_regex  = optional(list(string), ["ScopeLocked"])
    interval_seconds     = optional(number, 15)
    max_interval_seconds = optional(number, 60)
  })
  default     = {}
  description = "Retry configuration for the AzAPI resource. By default, AzAPI retries only `ScopeLocked` at 15-second intervals up to 60 seconds while Azure propagates management-lock removal."
}

variable "timeouts" {
  type = object({
    create = optional(string)
    read   = optional(string)
    update = optional(string)
    delete = optional(string)
  })
  default     = null
  description = "Operation timeouts for the AzAPI resource."
}
