---
name: avm-tf-telemetry
description: Use for AVM Terraform deployment telemetry, generated AzAPI telemetry resources, metadata IDs, enable_telemetry, state migration, and the SFR3 data-collection notice.
---

# AVM Terraform telemetry

Current AVM Terraform telemetry uses an empty AzAPI deployment at subscription scope.
`Avm.Authoring` owns the `main.telemetry.tf` content and keeps it current through transform.

## Read the current sources

Read the current [SFR3](https://azure.github.io/Azure-Verified-Modules/spec/SFR3/) and [SFR4](https://azure.github.io/Azure-Verified-Modules/spec/SFR4/) pages.
Read the installed `main_telemetry_tf.mptf.hcl` transform before you change generated telemetry.
Use [the AVM telemetry guide](https://aka.ms/avm/telemetry) for the consumer control contract.

## Current SFR3 transport

`main.telemetry.tf` must create an incremental `azapi_resource` with type `Microsoft.Resources/deployments@2025-04-01`.
The resource deploys an empty template at the active subscription scope.
The deployment name contains the `metadata.json` telemetry prefix, module version token, source token, and a stable instance token.
The generated template uses `plantimestamp()` in an output to create the expected telemetry update on a normal plan.
The resource must not send telemetry tags or add AzAPI headers to each resource.

Each instrumented root and child must have its own `metadata.json`.
The file contains the assigned `46d3xtrf` prefix and canonical ARM type.
`Avm.Authoring` generates and maintains the resource details. Do not copy a template into this skill or hand edit generated telemetry.

## Consumer control

Keep `enable_telemetry` enabled by default.
Pass the same value to local child modules.
Set the generated deployment location from the module's location contract.

```hcl
variable "enable_telemetry" {
  type        = bool
  default     = true
  nullable    = false
  description = <<DESCRIPTION
This variable controls whether or not telemetry is enabled for the module.
For more information see <https://aka.ms/avm/telemetryinfo>.
If it is set to false, then no telemetry will be collected.
DESCRIPTION
}
```

## Provider prohibition and state migration

TFFR3 prohibits the `Azure/modtm` provider in new AVM Terraform modules.
Do not add ModTM resources, data sources, provider requirements, or test mocks.
Do not add telemetry values to `User-Agent` on each resource.

A module with old telemetry state can keep declarative migration blocks that forget that state without a destroy operation:

```hcl
removed {
  from = modtm_telemetry.telemetry

  lifecycle {
    destroy = false
  }
}

removed {
  from = random_uuid.telemetry

  lifecycle {
    destroy = false
  }
}
```

These names serve state migration only. They do not authorize the old providers or generated resources.
Run `avm pre-commit` after a telemetry migration and inspect the generated `main.telemetry.tf` diff.

## Tests and documentation

Mock only providers that the module declares.
An AzAPI telemetry test checks `azapi_resource.telemetry` and type `Microsoft.Resources/deployments@2025-04-01`.
It does not create ModTM or Random mocks.

Keep the SFR3 data-collection notice in each managed `_footer.md`.
The example notice must link to <https://aka.ms/avm/telemetry>.
Generate README files with `avm docs` or `avm pre-commit`.

## Utility modules

A utility module that deploys no resources must not add telemetry.
A utility module that deploys resources follows the same generated AzAPI contract.
