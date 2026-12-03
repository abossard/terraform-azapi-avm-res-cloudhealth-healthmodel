# CloudHealth health model resource module

This module deploys Azure Monitor health models with AzAPI `2026-11-01`.
It manages one health model, its root entity, and typed CloudHealth child resources.
It does not use AzureRM for Azure control-plane resources.

This repository is a staging artifact. The Azure Verified Modules program has not approved or published it.

New Azure organization resource modules use the `terraform-azure-avm-res-*` repository pattern.
This staging repository keeps the `abossard/terraform-azapi-avm-res-cloudhealth-healthmodel` name until the proposal and re-home work complete.

## Shared ARM contract

`tests/cloudhealth-avm-contract.json` records the stable CloudHealth API, child resource inventory, and replacement paths.
Terraform and Bicep modules can use this contract for parity checks.

## Satellite API versions

The module uses stable CloudHealth APIs. Named diagnostic settings use `Microsoft.Insights/diagnosticSettings@2021-05-01-preview`.
No stable arbitrary-name diagnostic setting API exists for the current service. The deprecated `2016-09-01` API supports only singleton settings.
No approved AVM TFFR6 exception is on record. AVM approval remains an external gate.

## Identity and authorization

`role_assignments` grants access on the health model resource.
It does not grant the health model identity access to monitored resources.

The caller must grant each attached identity the roles that its signals need.
Metric, PromQL, and KQL calls can also need data-plane access.
Terraform can check the request shape. Terraform cannot prove that a metric or query returns data.

## Region availability

Check CloudHealth provider availability in the target subscription before deployment.
Choose a region that the provider supports.

## Release status

This repository has no public Terraform Registry entry.
The AVM proposal and Azure organization re-home must finish before publication.
Consumers must pin an approved Git release or registry version when one becomes available.
