variable "child_entity_name" {
  type        = string
  description = "The child entity name."
  nullable    = false
}

variable "name" {
  type        = string
  description = "The relationship name."
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{1,258}[a-zA-Z0-9]$", var.name))
    error_message = "`name` must be 3-260 alphanumeric or hyphen characters and start and end with an alphanumeric character."
  }
}

variable "parent_entity_name" {
  type        = string
  description = "The parent entity name."
  nullable    = false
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
    cloudhealth_healthmodels_relationships = optional(list(string), [])
  })
  default     = {}
  description = <<DESCRIPTION
Body-relative paths to ignore on the relationship. Paths use dot notation.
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
    cloudhealth_healthmodels_relationships = optional(string, "Microsoft.CloudHealth/healthmodels/relationships@2026-11-01")
  })
  default     = {}
  description = <<DESCRIPTION
Override the AzAPI resource type and API version used by this submodule.

- `cloudhealth_healthmodels_relationships` - The relationship resource managed by this submodule.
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
  description = "Tags stored in relationship properties."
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
