<#
.SYNOPSIS
    Throws when Azure rejected a request.

.DESCRIPTION
    Invoke-AzRestMethod returns a rejected request like a successful one.
    This function throws for each response with a status code of 400 or higher.
    With AllowNotFound, it does not throw when the object does not exist.

.PARAMETER Response
    Specifies the response of Invoke-AzRestMethod.

.PARAMETER Operation
    Specifies the text that describes the request in the error message.

.PARAMETER AllowNotFound
    Accepts a response with the status code 404.

.EXAMPLE
    Assert-M365DSCAzureResponse -Response $response -Operation "Removing the watchlist {$alias}"

.FUNCTIONALITY
    Internal
#>
function Assert-M365DSCAzureResponse
{
    [CmdletBinding()]
    param(
        [Parameter()]
        [System.Object]
        $Response,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Operation,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $AllowNotFound
    )

    $statusCode = [System.Int32]$Response.StatusCode
    if ($AllowNotFound -and $statusCode -eq 404)
    {
        return
    }

    if ($statusCode -ge 400)
    {
        $errorDetails = $Response.Content
        try
        {
            $errorContent = ConvertFrom-Json $Response.Content -ErrorAction Stop
            if ($null -ne $errorContent.error)
            {
                $errorDetails = "$($errorContent.error.code) $($errorContent.error.message)"
            }
        }
        catch
        {
            Write-Verbose -Message "Could not parse the error response: $_"
        }
        $statusText = "$statusCode $([System.Enum]::GetName([System.Net.HttpStatusCode], $statusCode))".TrimEnd()
        throw "$Operation failed ($statusText): $errorDetails"
    }
}

<#
.SYNOPSIS
    Returns the items of an Azure list from all pages.

.DESCRIPTION
    Throws when Azure rejected the request for one of the pages.

.PARAMETER Response
    Specifies the response of Invoke-AzRestMethod with the first page.

.PARAMETER Operation
    Specifies the text that describes the request in the error message.

.PARAMETER AllowNotFound
    Doesn't return anything when the first page has the status code 404.

.EXAMPLE
    $subscriptions = Get-M365DSCAzureResponseItem -Response $response -Operation 'Reading the subscriptions'

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Object[]
#>
function Get-M365DSCAzureResponseItem
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter()]
        [System.Object]
        $Response,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Operation,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $AllowNotFound
    )

    Assert-M365DSCAzureResponse -Response $Response -Operation $Operation -AllowNotFound:$AllowNotFound

    $items = @()
    $page = $Response
    while (-not [System.String]::IsNullOrEmpty($page.Content))
    {
        $content = ConvertFrom-Json $page.Content -DateKind String
        $items += $content.value

        # The list of management groups uses the second name
        $nextLink = $content.nextLink
        if ([System.String]::IsNullOrEmpty($nextLink))
        {
            $nextLink = $content.'@nextLink'
        }
        if ([System.String]::IsNullOrEmpty($nextLink))
        {
            break
        }

        $page = Invoke-AzRestMethod -Uri $nextLink -Method GET
        Assert-M365DSCAzureResponse -Response $page -Operation $Operation
    }

    return $items | Where-Object -FilterScript { $null -ne $_ }
}

<#
.SYNOPSIS
    Sends a request to the Azure Billing REST API.

.DESCRIPTION
    Calls Invoke-AzRestMethod against the Azure management endpoint and returns the parsed response.
    For GET list requests, follows the nextLink of each page and returns all items in the value property.

.PARAMETER Method
    Specifies the HTTP method.

.PARAMETER Path
    Specifies the request path and query string, relative to the Azure management endpoint.

.PARAMETER Body
    Specifies the request payload, sent as JSON.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Object
#>
function Invoke-M365DSCAzureBillingRequest
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('GET', 'PUT', 'POST', 'DELETE')]
        [System.String]
        $Method,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Path,

        [Parameter()]
        [System.Collections.Hashtable]
        $Body
    )

    $requestParams = @{
        Method = $Method
        Uri    = "$((Get-MSCloudLoginConnectionProfile -Workload Azure).ManagementUrl)$Path"
    }
    if ($PSBoundParameters.ContainsKey('Body'))
    {
        $requestParams.Payload = ConvertTo-Json $Body -Depth 10 -Compress
    }

    $operation = "Azure Billing $Method $Path"
    $response = Invoke-AzRestMethod @requestParams
    Assert-M365DSCAzureResponse -Response $response -Operation $operation

    if ([System.String]::IsNullOrEmpty($response.Content))
    {
        return $null
    }

    $result = ConvertFrom-Json $response.Content
    if ($Method -eq 'GET' -and -not [System.String]::IsNullOrEmpty($result.nextLink))
    {
        $result.value = @(Get-M365DSCAzureResponseItem -Response $response -Operation $operation)
    }
    return $result
}

<#
.SYNOPSIS
    Gets Azure billing accounts.

.DESCRIPTION
    Retrieves the list of Azure billing accounts for the current authenticated context.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Get-M365DSCAzureBillingAccount
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param()

    return Invoke-M365DSCAzureBillingRequest -Method GET `
        -Path 'providers/Microsoft.Billing/billingAccounts?api-version=2024-04-01&includeAll=true'
}

<#
.SYNOPSIS
    Gets the billing profiles of a billing account.

.DESCRIPTION
    Retrieves the billing profiles of a specific Azure billing account.
    Only billing accounts with a Microsoft Customer Agreement or a Microsoft Partner Agreement have billing profiles.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Get-M365DSCAzureBillingProfile
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId
    )

    return Invoke-M365DSCAzureBillingRequest -Method GET `
        -Path "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/billingProfiles?api-version=2024-04-01"
}

<#
.SYNOPSIS
    Gets the subscriptions of a billing profile or an invoice section.

.DESCRIPTION
    Retrieves the subscriptions that are billed to a specific billing profile or invoice section.

.PARAMETER ScopeId
    Specifies the full identifier of the billing profile or the invoice section.

.OUTPUTS
    System.Management.Automation.PSCustomObject

.EXAMPLE
    Get-M365DSCAzureBillingSubscription -ScopeId $billingProfile.id
#>
function Get-M365DSCAzureBillingSubscription
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $ScopeId
    )

    return Invoke-M365DSCAzureBillingRequest -Method GET `
        -Path "$($ScopeId.Trim('/'))/billingSubscriptions?api-version=2024-04-01"
}

<#
.SYNOPSIS
    Gets associated tenants for a billing account.

.DESCRIPTION
    Retrieves the tenants currently associated to a specific Azure billing account.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Get-M365DSCAzureBillingAccountsAssociatedTenant
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId
    )

    return Invoke-M365DSCAzureBillingRequest -Method GET `
        -Path "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/associatedTenants?api-version=2024-04-01"
}

<#
.SYNOPSIS
    Removes an associated tenant from a billing account.

.DESCRIPTION
    Deletes the association between an Azure billing account and an associated tenant.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.PARAMETER AssociatedTenantId
    Specifies the associated tenant identifier to remove.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Remove-M365DSCAzureBillingAccountsAssociatedTenant
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $AssociatedTenantId
    )

    return Invoke-M365DSCAzureBillingRequest -Method DELETE `
        -Path "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/associatedTenants/$($AssociatedTenantId)?api-version=2024-04-01"
}

<#
.SYNOPSIS
    Creates or updates an associated tenant for a billing account.

.DESCRIPTION
    Creates or updates the associated tenant relationship for an Azure billing account using the provided request body.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.PARAMETER AssociatedTenantId
    Specifies the associated tenant identifier to create or update.

.PARAMETER Body
    Specifies the request payload sent to the Azure Billing API.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function New-M365DSCAzureBillingAccountsAssociatedTenant
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $AssociatedTenantId,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Body
    )

    return Invoke-M365DSCAzureBillingRequest -Method PUT `
        -Path "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/associatedTenants/$($AssociatedTenantId)?api-version=2024-04-01" `
        -Body $Body
}

<#
.SYNOPSIS
    Gets billing role assignments for a billing account.

.DESCRIPTION
    Retrieves all billing role assignments for a specific Azure billing account.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Get-M365DSCAzureBillingAccountsRoleAssignment
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId
    )

    return Invoke-M365DSCAzureBillingRequest -Method GET `
        -Path "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/billingRoleAssignments?api-version=2024-04-01"
}

<#
.SYNOPSIS
    Gets billing role definitions for a billing account.

.DESCRIPTION
    Retrieves billing role definitions for a specific Azure billing account, or a single role definition when an identifier is provided.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.PARAMETER RoleDefinitionId
    Specifies the role definition identifier. When omitted, all role definitions are returned.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Get-M365DSCAzureBillingAccountsRoleDefinition
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId,

        [Parameter()]
        [System.String]
        $RoleDefinitionId
    )

    if ([System.String]::IsNullOrEmpty($RoleDefinitionId))
    {
        $path = "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/billingRoleDefinitions?api-version=2024-04-01"
    }
    else
    {
        $path = "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/billingRoleDefinitions/$($RoleDefinitionId)?api-version=2024-04-01"
    }
    return Invoke-M365DSCAzureBillingRequest -Method GET -Path $path
}

<#
.SYNOPSIS
    Creates a billing role assignment.

.DESCRIPTION
    Creates a new billing role assignment for a specific Azure billing account using the provided request body.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.PARAMETER Body
    Specifies the request payload sent to the Azure Billing API.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function New-M365DSCAzureBillingAccountsRoleAssignment
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Body
    )

    return Invoke-M365DSCAzureBillingRequest -Method POST `
        -Path "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/createBillingRoleAssignment?api-version=2024-04-01" `
        -Body $Body
}

<#
.SYNOPSIS
    Removes a billing role assignment.

.DESCRIPTION
    Deletes a billing role assignment from a specific Azure billing account.

.PARAMETER BillingAccountId
    Specifies the billing account identifier.

.PARAMETER AssignmentId
    Specifies the billing role assignment identifier to remove.

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Remove-M365DSCAzureBillingAccountsRoleAssignment
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $BillingAccountId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $AssignmentId
    )

    return Invoke-M365DSCAzureBillingRequest -Method DELETE `
        -Path "providers/Microsoft.Billing/billingAccounts/$($BillingAccountId)/billingRoleAssignments/$($AssignmentId)?api-version=2024-04-01"
}

<#
.SYNOPSIS
    Sends a request to the Microsoft Sentinel REST API of a workspace.

.PARAMETER SubscriptionId
    Specifies the subscription of the workspace.

.PARAMETER ResourceGroupName
    Specifies the resource group of the workspace.

.PARAMETER WorkspaceName
    Specifies the name of the workspace.

.PARAMETER TenantId
    Specifies the tenant that decides which cloud is used.

.PARAMETER Path
    Specifies the path below Microsoft.SecurityInsights, including the API version.

.PARAMETER Operation
    Specifies the text that describes the request in the error message.

.PARAMETER Source
    Specifies the name of the resource for the log entry of an error.

.PARAMETER Method
    Specifies the HTTP method.

.PARAMETER Body
    Specifies the request payload, sent as JSON.

.OUTPUTS
    System.Object. Doesn't return anything when the object of a GET request does not exist.

.EXAMPLE
    PS> Invoke-M365DSCSentinelRequest @workspace -Path "alertrules/$($id)?api-version=2023-12-01-preview" -Operation "Reading the alert rule {$id}" -Source 'SentinelAlertRule'

.FUNCTIONALITY
    Internal
#>
function Invoke-M365DSCSentinelRequest
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $SubscriptionId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourceGroupName,

        [Parameter(Mandatory = $true)]
        [System.String]
        $WorkspaceName,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Path,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Operation,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Source,

        [Parameter()]
        [ValidateSet('GET', 'PUT', 'POST', 'DELETE')]
        [System.String]
        $Method = 'GET',

        [Parameter()]
        [System.Collections.Hashtable]
        $Body
    )

    try
    {
        $requestParameters = @{
            Method = $Method
            Uri    = (Get-M365DSCAPIEndpoint -TenantId $TenantId).AzureManagement +
                "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName" +
                "/providers/Microsoft.OperationalInsights/workspaces/$WorkspaceName/providers/Microsoft.SecurityInsights/$Path"
        }
        if ($null -ne $Body)
        {
            $requestParameters.Payload = ConvertTo-Json $Body -Depth 10 -Compress
            Write-Verbose -Message "Sending $Method to {$($requestParameters.Uri)} with payload:`r`n$($requestParameters.Payload)"
        }

        $response = Invoke-AzRestMethod @requestParameters
        Assert-M365DSCAzureResponse -Response $response -Operation $Operation -AllowNotFound:($Method -eq 'GET')
        if ($Method -eq 'GET' -and $response.StatusCode -ne 404)
        {
            $result = ConvertFrom-Json $response.Content
            if (-not [System.String]::IsNullOrEmpty($result.nextLink))
            {
                $result.value = @(Get-M365DSCAzureResponseItem -Response $response -Operation $Operation)
            }
            return $result
        }
    }
    catch
    {
        Write-Verbose -Message $_
        New-M365DSCLogEntry -Message "$Operation failed:" `
            -Exception $_ `
            -Source $Source `
            -TenantId $TenantId

        throw
    }
}

<#
.SYNOPSIS
    Reads an Azure scope and leaves it out with a warning when the account has no access to it.

.DESCRIPTION
    Runs the scriptblock and returns its output. An error about missing permissions becomes a warning
    that names the scope, because an account often has access to some scopes only.
    Every other error is thrown.

.PARAMETER Scope
    Specifies the scope that the warning names.

.PARAMETER ScriptBlock
    Specifies the command that reads the scope.

.EXAMPLE
    Invoke-M365DSCAzureScopeRead -Scope $scope -ScriptBlock { Get-AzRoleAssignmentSchedule -Scope $scope -ErrorAction Stop }

.FUNCTIONALITY
    Internal
#>
function Invoke-M365DSCAzureScopeRead
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $Scope,

        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ScriptBlock]
        $ScriptBlock
    )

    try
    {
        return & $ScriptBlock
    }
    catch
    {
        if ($_.Exception.Message -notmatch 'InsufficientPermissions|AuthorizationFailed|does not have authorization')
        {
            throw
        }

        Write-Warning -Message "The account has no access to the Azure scope {$Scope}. The result does not contain this scope."
    }
}

<#
.SYNOPSIS
    Returns the Azure Policy objects of all management groups and subscriptions.

.DESCRIPTION
    Returns each object once, at the scope that it was created in. Built-in definitions are left out.
    A management group or subscription without access is left out with a warning.

.PARAMETER Type
    Specifies the type of the policy objects.

.PARAMETER ApiVersion
    Specifies the version of the API for this type.

.EXAMPLE
    Get-M365DSCAzurePolicyObject -Type 'policyDefinitions' -ApiVersion '2023-04-01'

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Object[]
#>
function Get-M365DSCAzurePolicyObject
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('policyAssignments', 'policyDefinitions', 'policyExemptions', 'policySetDefinitions')]
        [System.String]
        $Type,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ApiVersion
    )

    $scopes = @()
    $managementGroups = Invoke-M365DSCAzureScopeRead -Scope '/providers/Microsoft.Management/managementGroups' -ScriptBlock {
        $response = Invoke-AzRestMethod -Path '/providers/Microsoft.Management/managementGroups?api-version=2021-04-01' -Method GET
        Get-M365DSCAzureResponseItem -Response $response -Operation 'Reading the management groups'
    }
    foreach ($managementGroup in $managementGroups)
    {
        $scopes += $managementGroup.id
    }

    $response = Invoke-AzRestMethod -Path '/subscriptions?api-version=2022-12-01' -Method GET
    $subscriptions = Get-M365DSCAzureResponseItem -Response $response -Operation 'Reading the subscriptions'
    foreach ($subscription in $subscriptions)
    {
        $scopes += $subscription.id
    }

    $policyObjects = @()
    foreach ($scope in $scopes)
    {
        $query = "api-version=$ApiVersion"
        if ($Type -in @('policyDefinitions', 'policySetDefinitions'))
        {
            $query += "&`$filter=policyType eq 'Custom'"
        }
        elseif ($scope -like '/providers/Microsoft.Management/managementGroups/*')
        {
            $query += '&$filter=atExactScope()'
        }

        # The list of a scope also contains the objects of its parent management groups
        $scopeObjects = Invoke-M365DSCAzureScopeRead -Scope $scope -ScriptBlock {
            $response = Invoke-AzRestMethod -Path "$scope/providers/Microsoft.Authorization/$($Type)?$query" -Method GET
            Get-M365DSCAzureResponseItem -Response $response -Operation "Reading the $Type of the scope {$scope}"
        }
        $policyObjects += $scopeObjects | Where-Object -Property id -Like "$scope/*"
    }

    return $policyObjects
}

<#
.SYNOPSIS
    Converts an open ended object of Azure Policy to JSON.

.DESCRIPTION
    Returns the desired JSON when it has the same content, regardless of the format, the order and the case.

.PARAMETER InputObject
    Specifies the object that the service returned.

.PARAMETER DesiredJson
    Specifies the JSON of the configuration.

.PARAMETER ExcludeProperty
    Specifies the names of the values that are left out.

.EXAMPLE
    ConvertTo-M365DSCAzurePolicyJson -InputObject $instance.properties.policyRule -DesiredJson $this.PolicyRule

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function ConvertTo-M365DSCAzurePolicyJson
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param(
        [Parameter()]
        [System.Object]
        $InputObject,

        [Parameter()]
        [System.String]
        $DesiredJson,

        [Parameter()]
        [System.String[]]
        $ExcludeProperty = @()
    )

    $json = '{}'
    if ($null -ne $InputObject)
    {
        $json = ConvertTo-Json -InputObject ($InputObject | Select-Object -ExcludeProperty $ExcludeProperty) -Depth 100 -Compress
    }

    if (-not [System.String]::IsNullOrEmpty($DesiredJson))
    {
        # The conversion also gives dates the same format
        $nodes = @()
        foreach ($jsonText in @($json, $DesiredJson))
        {
            $content = ConvertFrom-Json $jsonText | Select-Object -ExcludeProperty $ExcludeProperty
            $normalizedJson = ConvertTo-Json -InputObject $content -Depth 100 -Compress
            $nodes += , [System.Text.Json.Nodes.JsonNode]::Parse($normalizedJson.ToLowerInvariant())
        }
        if ([System.Text.Json.Nodes.JsonNode]::DeepEquals($nodes[0], $nodes[1]))
        {
            return $DesiredJson
        }
    }

    if ($json -ne '{}')
    {
        return $json
    }
}

<#
.SYNOPSIS
    Returns the display names of the Azure Policy objects that can be used at a scope by their id.

.PARAMETER Type
    Specifies the types of the policy objects.

.PARAMETER ScopeId
    Specifies the scope of the object that references the policy objects.

.PARAMETER Cache
    Specifies the hashtable that keeps the names for the next call.

.EXAMPLE
    Get-M365DSCAzurePolicyNameTable -Type 'policyDefinitions' -ScopeId $this.ScopeId -Cache $this.ResourceCache

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable
#>
function Get-M365DSCAzurePolicyNameTable
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [ValidateSet('policyAssignments', 'policyDefinitions', 'policySetDefinitions')]
        [System.String[]]
        $Type,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ScopeId,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Cache
    )

    $cacheKey = "$ScopeId|$($Type -join ',')"
    if ($Cache.ContainsKey($cacheKey))
    {
        return $Cache[$cacheKey]
    }

    # The list of a subscription contains the objects of its resource groups and resources
    $listScope = $ScopeId -replace '^(/subscriptions/[^/]+)/.*$', '$1'

    $paths = @()
    foreach ($currentType in $Type)
    {
        $path = "$listScope/providers/Microsoft.Authorization/$($currentType)?api-version=2023-04-01"
        if ($currentType -ne 'policyAssignments')
        {
            $paths += "/providers/Microsoft.Authorization/$($currentType)?api-version=2023-04-01"
            $path += "&`$filter=policyType eq 'Custom'"
        }
        elseif ($listScope -like '/providers/Microsoft.Management/managementGroups/*')
        {
            $path += '&$filter=atScope()'
        }
        $paths += $path
    }

    $names = @{}
    foreach ($path in $paths)
    {
        if (-not $Cache.ContainsKey($path))
        {
            $response = Invoke-AzRestMethod -Path $path -Method GET
            $Cache[$path] = Get-M365DSCAzureResponseItem -Response $response -Operation "Reading the names of the Azure Policy objects at the scope {$listScope}" |
                Select-Object -Property @('id', @{ Name = 'displayName'; Expression = { $_.properties.displayName } })
        }

        foreach ($policyObject in $Cache[$path])
        {
            # An object of another resource group or resource can't be used at the scope
            $objectScope = $policyObject.id -replace '/providers/Microsoft\.Authorization/[^/]+/[^/]+$'
            if ($objectScope -notlike "$listScope/*" -or "$ScopeId/" -like "$objectScope/*")
            {
                $names[$policyObject.id] = $policyObject.displayName
            }
        }
    }
    $Cache[$cacheKey] = $names

    return $names
}

<#
.SYNOPSIS
    Returns the display name of an Azure Policy object.

.DESCRIPTION
    Returns the id when the object has no display name or when another object at the scope has the same name.
    Returns the desired reference when it is the id of the object.

.PARAMETER Id
    Specifies the id of the policy object.

.PARAMETER DesiredReference
    Specifies the name or the id in the configuration.

.PARAMETER Type
    Specifies the types that the policy object can have.

.PARAMETER ScopeId
    Specifies the scope of the object that references the policy object.

.PARAMETER Cache
    Specifies the hashtable that keeps the names for the next call.

.PARAMETER SkipUniqueCheck
    Returns the display name also when it is not unique. Reads the policy object only and not all objects at the scope.

.EXAMPLE
    Get-M365DSCAzurePolicyName -Id $id -Type 'policyDefinitions' -ScopeId $this.ScopeId -Cache $this.ResourceCache

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function Get-M365DSCAzurePolicyName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $Id,

        [Parameter()]
        [System.String]
        $DesiredReference,

        [Parameter(Mandatory = $true)]
        [ValidateSet('policyAssignments', 'policyDefinitions', 'policySetDefinitions')]
        [System.String[]]
        $Type,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ScopeId,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Cache,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $SkipUniqueCheck
    )

    if ($DesiredReference -eq $Id)
    {
        return $DesiredReference
    }

    $displayName = ''
    if ($SkipUniqueCheck -and -not $Cache.ContainsKey($Id))
    {
        $response = Invoke-AzRestMethod -Path "$($Id)?api-version=2023-04-01" -Method GET
        if ($response.StatusCode -eq 403)
        {
            # An account without access to a management group can only list its objects
            $names = Get-M365DSCAzurePolicyNameTable -Type $Type -ScopeId $ScopeId -Cache $Cache
            $Cache[$Id] = $names[$Id]
        }
        else
        {
            Assert-M365DSCAzureResponse -Response $response -Operation "Reading the Azure Policy object {$Id}" -AllowNotFound
            $Cache[$Id] = (ConvertFrom-Json "$($response.Content)").properties.displayName
        }
    }

    if ($SkipUniqueCheck)
    {
        $displayName = $Cache[$Id]
    }
    else
    {
        $names = Get-M365DSCAzurePolicyNameTable -Type $Type -ScopeId $ScopeId -Cache $Cache
        if (@($names.Values -eq $names[$Id]).Count -eq 1)
        {
            $displayName = $names[$Id]
        }
    }

    if ([System.String]::IsNullOrEmpty($displayName))
    {
        return $Id
    }

    return $displayName
}

<#
.SYNOPSIS
    Returns the id of an Azure Policy object by its display name.

.DESCRIPTION
    Returns an id without a check. Throws when no object or more than one object at the scope has the name.

.PARAMETER Reference
    Specifies the name or the id of the policy object.

.PARAMETER Type
    Specifies the types that the policy object can have.

.PARAMETER ScopeId
    Specifies the scope of the object that references the policy object.

.PARAMETER Cache
    Specifies the hashtable that keeps the names for the next call.

.EXAMPLE
    Get-M365DSCAzurePolicyId -Reference $name -Type 'policyDefinitions' -ScopeId $this.ScopeId -Cache $this.ResourceCache

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function Get-M365DSCAzurePolicyId
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $Reference,

        [Parameter(Mandatory = $true)]
        [ValidateSet('policyAssignments', 'policyDefinitions', 'policySetDefinitions')]
        [System.String[]]
        $Type,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ScopeId,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Cache
    )

    if ($Reference -match '^/(.*/)?providers/Microsoft\.Authorization/')
    {
        return $Reference
    }

    $names = Get-M365DSCAzurePolicyNameTable -Type $Type -ScopeId $ScopeId -Cache $Cache
    $ids = @($names.Keys | Where-Object -FilterScript { $names[$_] -eq $Reference })
    if ($ids.Count -eq 0)
    {
        throw "Could not find an Azure Policy object with the display name {$Reference} at the scope {$ScopeId}."
    }
    if ($ids.Count -gt 1)
    {
        throw "Multiple Azure Policy objects with the display name {$Reference} were found at the scope {$ScopeId}. Specify one of the ids {$($ids -join ', ')}."
    }

    return $ids[0]
}

<#
.SYNOPSIS
    Returns the Azure objects of a type from all subscriptions.

.DESCRIPTION
    A subscription without access is left out with a warning.

.PARAMETER Type
    Specifies the resource provider and the type of the objects.

.PARAMETER ApiVersion
    Specifies the version of the API for this type.

.EXAMPLE
    Get-M365DSCAzureSubscriptionObject -Type 'Microsoft.Security/securityContacts' -ApiVersion '2023-12-01-preview'

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Object[]
#>
function Get-M365DSCAzureSubscriptionObject
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $Type,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ApiVersion
    )

    $response = Invoke-AzRestMethod -Path '/subscriptions?api-version=2022-12-01' -Method GET
    $subscriptions = Get-M365DSCAzureResponseItem -Response $response -Operation 'Reading the subscriptions'

    $azureObjects = @()
    foreach ($subscription in $subscriptions)
    {
        $scope = $subscription.id
        $azureObjects += Invoke-M365DSCAzureScopeRead -Scope $scope -ScriptBlock {
            $response = Invoke-AzRestMethod -Path "$scope/providers/$($Type)?api-version=$ApiVersion" -Method GET
            Get-M365DSCAzureResponseItem -Response $response -Operation "Reading the objects of the type {$Type} in the subscription {$scope}"
        }
    }

    return $azureObjects
}

Export-ModuleMember -Function @(
    'Assert-M365DSCAzureResponse',
    'ConvertTo-M365DSCAzurePolicyJson',
    'Get-M365DSCAzureBillingAccount',
    'Get-M365DSCAzureBillingAccountsAssociatedTenant',
    'Get-M365DSCAzureBillingAccountsRoleAssignment',
    'Get-M365DSCAzureBillingAccountsRoleDefinition',
    'Get-M365DSCAzureBillingProfile',
    'Get-M365DSCAzureBillingSubscription',
    'Get-M365DSCAzurePolicyId',
    'Get-M365DSCAzurePolicyName',
    'Get-M365DSCAzurePolicyObject',
    'Get-M365DSCAzureResponseItem',
    'Get-M365DSCAzureSubscriptionObject',
    'Invoke-M365DSCAzureScopeRead',
    'Invoke-M365DSCSentinelRequest',
    'New-M365DSCAzureBillingAccountsAssociatedTenant',
    'New-M365DSCAzureBillingAccountsRoleAssignment',
    'Remove-M365DSCAzureBillingAccountsAssociatedTenant',
    'Remove-M365DSCAzureBillingAccountsRoleAssignment'
)
