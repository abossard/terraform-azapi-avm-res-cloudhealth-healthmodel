# Glossary of Technical Nouns and Technical Verbs

This glossary defines product terms for Azure Monitor Health Models, Azure MCP Server, and Azure Verified Modules. All terms follow ASD-STE100 Issue 9 Section 1 and Section 2 rules.

Adding a term to this glossary does not exempt a sentence from ASD-STE100 grammar, tense, length, or ordinary vocabulary rules.

## Technical Nouns (TN)

| Term | Category | Approved meaning |
|---|---|---|
| Activity Log | System/service name | Azure platform log that records control-plane operations in a subscription. |
| Application Insights | System/service name | Azure Monitor feature that collects application telemetry and topology data. |
| ARM | Abbreviation (Azure Resource Manager) | Azure deployment and management service. Write "Azure Resource Manager (ARM)" at first use. |
| ASD-STE100 | Standard name | Simplified Technical English specification, Issue 9. |
| authentication setting | Resource type (`authenticationsettings`) | CloudHealth child resource that links a managed identity to a health model. |
| AVM | Abbreviation (Azure Verified Modules) | Microsoft program for standardized Bicep and Terraform modules. Write "Azure Verified Modules (AVM)" at first use. |
| AzAPI | Provider name | Terraform provider (`Azure/azapi`) that calls Azure Resource Manager APIs directly. |
| Azure CLI | Tool name | Command-line tool (`az`) for Azure management. |
| Azure MCP Server | Product name | Local or self-hosted Model Context Protocol server for Azure services. |
| Azure Monitor | Service name | Azure service for logs, metrics, traces, alerts, and health models. |
| Azure Monitor health models | Service name | Azure Monitor feature (`Microsoft.CloudHealth/healthmodels`) that models workload health. Short form after first use: "health model". |
| Azure Monitor workspace | Resource type (`Microsoft.Monitor/accounts`) | Azure resource that stores Prometheus metrics and Trace Store data. |
| Azure PowerShell | Tool name | PowerShell modules for Azure management. |
| Azure Resource Graph | Service name | Azure service that queries resources with KQL. |
| Azure Resource Manager | Service name | Azure deployment and management layer. |
| AzureRM | Provider name | Terraform provider (`hashicorp/azurerm`) for Azure resources. |
| bearer token | Auth artifact | OAuth access token sent in an HTTP Authorization header. |
| Bicep | Language name | Language that compiles to ARM JSON templates. |
| child module | Module structure | Reusable module folder for one ARM child resource type. |
| CloudHealth | Resource provider (`Microsoft.CloudHealth`) | ARM resource provider namespace for Azure Monitor health models. |
| Container Apps | Service name | Azure service (`Microsoft.App/containerApps`) that runs containerized HTTP services. |
| diagnostic setting | Resource type (`Microsoft.Insights/diagnosticSettings`) | Azure resource that sends platform logs to a destination. |
| discovery rule | Resource type (`discoveryrules`) | CloudHealth child resource that creates entities from a query or topology. |
| entity | Resource type (`entities`) | Node in a health model that represents a workload component or Azure resource. |
| Entra ID | Service name | Microsoft Entra ID identity service. Write "Microsoft Entra ID" at first use. |
| evaluation rule | Schema object | Threshold rule (`degradedRule` or `unhealthyRule`) that sets signal health state. |
| Git | Tool name | Version control system. |
| GitHub | Service name | Platform that stores Git repositories. |
| health model | Resource type (`healthmodels`) | Root CloudHealth resource that holds entities, signals, rules, and relationships. |
| health objective | Schema property | Target percentage of time that an entity stays healthy (0 to 100). |
| health state | Schema enum | Computed status of an entity or signal: `Healthy`, `Degraded`, `Unhealthy`, or `Unknown`. |
| HTTP | Protocol name | Hypertext Transfer Protocol. |
| HTTPS | Protocol name | HTTP over TLS. |
| JSON | Data format | JavaScript Object Notation. |
| KQL | Language name | Kusto Query Language. |
| Log Analytics workspace | Resource type (`Microsoft.OperationalInsights/workspaces`) | Azure Monitor store for log data. |
| managed identity | Azure identity | Entra ID identity assigned to an Azure resource (system-assigned or user-assigned). |
| MCP | Abbreviation (Model Context Protocol) | Protocol that connects AI clients to external tools. Write "Model Context Protocol (MCP)" at first use. |
| MCP client | Software role | Application, for example Visual Studio Code, that connects to an MCP server. |
| MCP server | Software role | Process or service that gives MCP clients access to tools. |
| Microsoft Foundry | Product name | Hosted Microsoft AI platform with a separate MCP endpoint (`https://mcp.ai.azure.com`). |
| Microsoft Learn | Website name | Public Microsoft product documentation site. |
| namespace | Tool grouping | Service group in Azure MCP Server, for example `monitor`. |
| OAuth | Protocol name | Open authorization standard for token access. |
| On-Behalf-Of | Auth flow | Entra ID token exchange flow that keeps the caller identity downstream. |
| OpenAPI | Specification format | Machine-readable REST API schema format. |
| Pester | Tool name | PowerShell test framework. |
| PromQL | Language name | Prometheus Query Language. |
| PSRule | Tool name | Static analysis tool used in Bicep AVM validation. |
| RBAC | Abbreviation (Role-Based Access Control) | Azure access control system. Write "Azure role-based access control (RBAC)" at first use. |
| relationship | Resource type (`relationships`) | CloudHealth child resource that links a parent entity to a child entity. |
| resource group | Azure scope | Container for related Azure resources in a subscription. |
| resource lock | Resource type (`Microsoft.Authorization/locks`) | Azure lock (`CanNotDelete` or `ReadOnly`) on a resource. |
| resource provider | ARM concept | Azure service namespace, for example `Microsoft.CloudHealth`. |
| role assignment | Resource type (`Microsoft.Authorization/roleAssignments`) | RBAC rule that grants a role to a principal at a scope. |
| root entity | Resource instance | Default top entity that Azure creates with the same name as the health model. |
| schema | Data definition | Formal description of allowed resource properties and types. |
| signal | Health input | Metric, log query, Prometheus query, or external input evaluated on an entity. |
| signal aggregation group | Schema object (`signalAggregationGroups`) | Named group of signals on an entity with its own rollup rule. |
| signal definition | Resource type (`signaldefinitions`) | Reusable signal template in a health model. |
| signal group | Schema object (`signalGroups`) | Entity block that links signals to an Azure resource, workspace, or dependencies. |
| stdio | Transport name | Standard input and standard output stream transport for local processes. |
| submodule | Module structure | Terraform child module under `modules/<name>/`. |
| subscription | Azure scope | Billing and access boundary in Azure. |
| telemetry | Operational data | Usage signal or monitoring data (logs, metrics, traces). |
| Terraform | Tool name | Infrastructure as code tool by HashiCorp. |
| TFLint | Tool name | Linter for Terraform files. |
| Trace Store | Feature name | Preview trace storage feature on an Azure Monitor workspace. |
| TypeSpec | Language name | API specification language used to generate Azure OpenAPI schemas. |
| URL | Standard abbreviation | Uniform Resource Locator. |
| Visual Studio Code | Product name | Code editor with MCP client support. |
| worktree | Git feature | Linked folder attached to a Git repository. |

## Technical Verbs (TV)

Use an approved ASD-STE100 dictionary verb whenever one fits the exact action (for example: `check`, `create`, `delete`, `get`, `install`, `list`, `read`, `remove`, `run`, `set`, `start`, `stop`, `test`, `update`, `use`, `write`).

Only these subject-field technical verbs apply when no dictionary verb fits:

| Verb | Approved forms | Approved meaning |
|---|---|---|
| authenticate | authenticate, authenticates, authenticated | Check an identity and get a valid credential or token. |
| deploy | deploy, deploys, deployed | Provision Azure resources from a Bicep or Terraform configuration. |
| lint | lint, lints, linted | Run static syntax and policy checks on source files. |
| onboard | onboard, onboards, onboarded | Start a preview feature for an Azure workspace or component. |
| query | query, queries, queried | Send a KQL, PromQL, or trace request to read monitoring data. |
| validate | validate, validates, validated | Check input or a template against a schema or rule set. |

## Abbreviations and Multi-Word Noun Rule (Rule 2.1 / 2.2)

- Keep ordinary noun clusters to three words or fewer.
- Write official product names longer than three words in full on first use, then use the approved short form or abbreviation from this glossary.
- Keep exact code identifiers, CLI flags, API versions, JSON keys, and Azure resource type strings inside backticks (`...`). Do not alter their spelling or case.
