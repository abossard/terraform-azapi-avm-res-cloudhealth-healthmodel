variable "evaluation_rules" {
  type = object({
    degraded_rule = optional(object({
      operator    = string
      threshold   = optional(number)
      sensitivity = optional(string)
    }))
    unhealthy_rule = object({
      operator    = string
      threshold   = optional(number)
      sensitivity = optional(string)
    })
  })
  description = "Static or dynamic degraded and unhealthy evaluation rules."
  nullable    = false

  validation {
    condition = alltrue([
      for rule in concat(
        var.evaluation_rules.degraded_rule == null ? [] : [var.evaluation_rules.degraded_rule],
        [var.evaluation_rules.unhealthy_rule],
      ) : contains(["GreaterThan", "LessThan", "LessThanOrEqual", "GreaterThanOrEqual", "Equal", "NotEqual", "Dynamic"], rule.operator)
    ])
    error_message = "Every evaluation operator must be supported by the CloudHealth API."
  }
  validation {
    condition     = var.evaluation_rules.degraded_rule == null || var.evaluation_rules.degraded_rule.operator != "Dynamic"
    error_message = "Dynamic is valid only for an unhealthy evaluation rule."
  }
  validation {
    condition = alltrue([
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
    error_message = "Dynamic rules require `sensitivity` (`Low`, `Medium`, or `High`) and must omit `threshold`; static rules must omit `sensitivity`."
  }
}

variable "name" {
  type        = string
  description = "The signal definition name."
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

variable "signal_kind" {
  type        = string
  description = "The signal kind."
  nullable    = false

  validation {
    condition     = contains(["AzureResourceMetric", "PrometheusMetricsQuery", "LogAnalyticsQuery"], var.signal_kind)
    error_message = "`signal_kind` must be `AzureResourceMetric`, `PrometheusMetricsQuery`, or `LogAnalyticsQuery`."
  }
}

variable "aggregation_type" {
  type        = string
  default     = null
  description = "The Azure metric aggregation type."

  validation {
    condition     = var.aggregation_type == null || contains(["None", "Average", "Count", "Minimum", "Maximum", "Total"], var.aggregation_type)
    error_message = "`aggregation_type` must be supported by the CloudHealth API."
  }
}

variable "data_unit" {
  type        = string
  default     = null
  description = "The signal result unit."
}

variable "dimension_filter" {
  type        = string
  default     = null
  description = "An optional Azure metric dimension filter."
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
    cloudhealth_healthmodels_signaldefinitions = optional(list(string), [])
  })
  default     = {}
  description = <<DESCRIPTION
Body-relative paths to ignore on the signal definition. Paths use dot notation.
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

variable "metric_name" {
  type        = string
  default     = null
  description = "The Azure metric name."
}

variable "metric_namespace" {
  type        = string
  default     = null
  description = "The Azure metric namespace."
}

variable "query_text" {
  type        = string
  default     = null
  description = "PromQL or KQL query text."
}

variable "refresh_interval" {
  type        = string
  default     = "PT1M"
  description = "The signal evaluation interval."

  validation {
    condition     = contains(["PT1M", "PT5M", "PT10M", "PT15M", "PT30M", "PT1H", "PT2H"], var.refresh_interval)
    error_message = "`refresh_interval` must be supported by the CloudHealth API."
  }
}

variable "resource_types" {
  type = object({
    cloudhealth_healthmodels_signaldefinitions = optional(string, "Microsoft.CloudHealth/healthmodels/signaldefinitions@2026-11-01")
  })
  default     = {}
  description = <<DESCRIPTION
Override the AzAPI resource type and API version used by this submodule.

- `cloudhealth_healthmodels_signaldefinitions` - The signal definition resource managed by this submodule.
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

variable "tags" {
  type        = map(string)
  default     = null
  description = "Tags stored in signal definition properties."
}

variable "time_grain" {
  type        = string
  default     = null
  description = "The signal time grain."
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

variable "value_column_name" {
  type        = string
  default     = null
  description = "The numeric KQL result column to evaluate."
}
