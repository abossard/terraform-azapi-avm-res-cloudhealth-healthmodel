variable "enable_telemetry" {
  type        = bool
  default     = true
  description = <<DESCRIPTION
This variable controls whether or not telemetry is enabled for the module.
For more information see <https://aka.ms/avm/telemetryinfo>.
If it is set to false, then no telemetry will be collected.
DESCRIPTION
}

variable "name_suffix" {
  type        = string
  default     = null
  description = "Optional six-character suffix for example names. The example derives the value from the active subscription."

  validation {
    condition     = var.name_suffix == null || can(regex("^[a-z0-9]{6}$", var.name_suffix))
    error_message = "`name_suffix` must contain exactly six lowercase letters or numbers."
  }
}
