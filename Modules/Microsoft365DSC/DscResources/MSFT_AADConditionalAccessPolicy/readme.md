# AADConditionalAccessPolicy

## Description

This resource configures an Azure Active Directory Conditional Access Policy.

## Agent identities

Use `IncludeAgentIdServicePrincipals` and `ExcludeAgentIdServicePrincipals` for agent
identities. Specify object IDs or display names. Use `All` to include every agent
identity. Use the object ID if an agent is named `All` or if its name is a GUID.

`AgentIdRiskLevels` accepts a list of `low`, `medium`, and `high`. To filter agents
by custom security attributes, set both `AgentIdServicePrincipalFilterMode`
(`include` or `exclude`) and `AgentIdServicePrincipalFilterRule`. The attribute must
exist before you apply the filter.

The agent example blocks high-risk agents from all resources and excludes one agent
by display name. The policy starts disabled. Review the exclusion before enabling it.

Entra keeps the existing exclusions when `ExcludeAgentIdServicePrincipals` is
missing. Use an empty list to remove them. An empty `AgentIdRiskLevels` counts as
missing, so it does not remove the risk levels of an existing policy.

Agent conditions use Microsoft Graph beta. See [Target agents in Conditional
Access policies](https://learn.microsoft.com/entra/identity/conditional-access/howto-target-agent-identities)
for licensing requirements and supported controls.
