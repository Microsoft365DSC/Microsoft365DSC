<#
.SYNOPSIS
    Returns the custom Graph shim cmdlet entry of cmdlet-mapping-overrides.json.

.DESCRIPTION
    A custom entry defines a cmdlet the Graph SDK does not have. It contains its source module, API
    version, routes, permissions and parameters. The Graph shim generator turns it into a wrapper.

.PARAMETER Name
    Specifies the cmdlet name, for example 'Get-MgBetaCopilotAdminPolicySetting'.

.PARAMETER OverridesPath
    Specifies the overrides file. Defaults to Utilities\cmdlet-mapping-overrides.json in the repository.

.OUTPUTS
    The entry, or $null when the name has no custom entry.
#>
function Get-M365DSCCustomShimCmdlet
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Name,

        [Parameter()]
        [System.String]
        $OverridesPath = (Join-Path -Path $PSScriptRoot -ChildPath '../../../Utilities/cmdlet-mapping-overrides.json')
    )

    if (-not (Test-Path -Path $OverridesPath))
    {
        return $null
    }

    $entry = (Get-Content -Path $OverridesPath -Raw | ConvertFrom-Json).PSObject.Properties[$Name]
    if ($null -eq $entry -or $entry.Value.Custom -ne $true)
    {
        return $null
    }

    return $entry.Value
}

<#
.SYNOPSIS
    Converts a Graph route placeholder to the parameter name the shim wrapper declares for it.

.PARAMETER Placeholder
    Specifies the placeholder without braces, for example 'copilotPolicySetting-id'.
#>
function ConvertTo-M365DSCShimParameterName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Placeholder
    )

    return (($Placeholder.Split('-') | ForEach-Object -Process { $_.Substring(0, 1).ToUpper() + $_.Substring(1) }) -join '')
}

<#
.SYNOPSIS
    Returns the shim parameters a custom cmdlet's route substitutes.

.PARAMETER Entry
    Specifies the custom cmdlet entry.
#>
function Get-M365DSCCustomShimKeyParameter
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter()]
        [AllowNull()]
        [System.Object]
        $Entry
    )

    if ($null -eq $Entry)
    {
        return @()
    }

    $filteredRoutes = @($Entry.Variants | Where-Object -Property URI -Match '\{[^}]+\}$')
    $route = @($filteredRoutes | Select-Object -First 1).URI
    if ([System.String]::IsNullOrEmpty($route))
    {
        return @()
    }

    return @([regex]::Matches($route, '\{([^}]+)\}') | ForEach-Object -Process {
        ConvertTo-M365DSCShimParameterName -Placeholder $_.Groups[1].Value
    })
}

<#
.SYNOPSIS
    Imports the given custom cmdlets from the generated Graph shim.

.DESCRIPTION
    Only the requested functions are imported. The full shim would shadow the Graph SDK cmdlets that
    the generator inspects with Get-Command.

.PARAMETER Name
    Specifies the custom cmdlet names.

.PARAMETER ShimManifestPath
    Specifies the shim manifest. Defaults to the one in the repository.
#>
function Import-M365DSCCustomShimCmdlet
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String[]]
        $Name,

        [Parameter()]
        [System.String]
        $ShimManifestPath = (Join-Path -Path $PSScriptRoot -ChildPath '../../../Modules/Microsoft365DSC/Modules/M365DSCGraphShim.psd1')
    )

    $missing = @($Name | Where-Object -FilterScript { $null -eq (Get-Command -Name $_ -ErrorAction SilentlyContinue) })
    if ($missing.Count -eq 0)
    {
        return
    }

    $exported = @((Import-PowerShellDataFile -Path $ShimManifestPath).FunctionsToExport)
    $notInShim = @($missing | Where-Object -FilterScript { $_ -notin $exported })
    if ($notInShim.Count -gt 0)
    {
        throw "The Graph shim does not export $($notInShim -join ', '). Run Utilities\New-M365DSCGraphShimModule.ps1 after adding the custom entries."
    }

    Import-Module -Name $ShimManifestPath -Function $missing -Global -Force -DisableNameChecking -ErrorAction Stop
}

<#
.SYNOPSIS
    Collects the cmdlet information of a Graph resource backed by custom Graph shim cmdlets.

.DESCRIPTION
    Returns the same shape as Get-M365DSCGraphCmdletInfo. The routes and API version come from the
    custom entries, the key parameters from the route placeholders. Because the entity type cannot be read
    from an SDK output type, the FixActualType parameter is required.

.PARAMETER CmdLetNoun
    Specifies the cmdlet noun, for example 'MgBetaCopilotAdminPolicySetting'.

.PARAMETER FixActualType
    Specifies the Graph entity type the cmdlets return.

.PARAMETER OverridesPath
    Specifies the overrides file. Defaults to Utilities\cmdlet-mapping-overrides.json in the repository.
#>
function Get-M365DSCCustomShimCmdletInfo
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $CmdLetNoun,

        [Parameter()]
        [System.String]
        $FixActualType,

        [Parameter()]
        [System.String]
        $OverridesPath = (Join-Path -Path $PSScriptRoot -ChildPath '../../../Utilities/cmdlet-mapping-overrides.json')
    )

    $getCmdletName = "Get-$CmdLetNoun"
    $getEntry = Get-M365DSCCustomShimCmdlet -Name $getCmdletName -OverridesPath $OverridesPath
    if ($null -eq $getEntry)
    {
        throw "Cmdlet '$getCmdletName' was not found. Verify the noun and that the Microsoft.Graph modules are installed."
    }

    if ([System.String]::IsNullOrEmpty($FixActualType))
    {
        throw "Cmdlet '$getCmdletName' is a custom Graph shim cmdlet without an SDK output type. Pass -FixActualType with the Graph entity type it returns."
    }

    $entries = @{}
    foreach ($verb in @('New', 'Update', 'Set', 'Remove'))
    {
        $entries[$verb] = Get-M365DSCCustomShimCmdlet -Name "$verb-$CmdLetNoun" -OverridesPath $OverridesPath
    }

    $updateVerb = 'Update'
    if ($null -eq $entries['Update'] -and $null -ne $entries['Set'])
    {
        $updateVerb = 'Set'
    }

    $customNames = @("Get-$CmdLetNoun") + @(@('New', $updateVerb, 'Remove') | Where-Object -FilterScript { $null -ne $entries[$_] } | ForEach-Object -Process { "$_-$CmdLetNoun" })
    Import-M365DSCCustomShimCmdlet -Name $customNames

    $result = @{
        APIVersion          = $getEntry.ApiVersion
        GraphModule         = $getEntry.SourceModule
        ActualType          = Get-StringFirstCharacterToLower -Value $FixActualType
        GetCmdlet           = $getCmdletName
        NewCmdlet           = "New-$CmdLetNoun"
        UpdateCmdlet        = "$updateVerb-$CmdLetNoun"
        UpdateVerb          = $updateVerb
        RemoveCmdlet        = "Remove-$CmdLetNoun"
        GetKeyParameters    = @(Get-M365DSCCustomShimKeyParameter -Entry $getEntry)
        NewKeyParameters    = @(Get-M365DSCCustomShimKeyParameter -Entry $entries['New'])
        UpdateKeyParameters = @(Get-M365DSCCustomShimKeyParameter -Entry $entries[$updateVerb])
        RemoveKeyParameters = @(Get-M365DSCCustomShimKeyParameter -Entry $entries['Remove'])
        IsCustomShim        = $true
        HasAssignments      = $false
        Warnings            = @()
    }

    $result.SupportsRemove = $null -ne $entries['Remove']
    $result.SupportsNew = $null -ne $entries['New']
    if (-not $result.SupportsNew)
    {
        $result.NewCmdlet = $result.UpdateCmdlet
        $result.NewKeyParameters = $result.UpdateKeyParameters
    }

    # A route ending in a literal segment lists the collection.
    $listRoute = @($getEntry.Variants | Where-Object -Property 'URI' -NotMatch '\{[^}]+\}$').Count -gt 0
    $getParameters = @($getEntry.Parameters.Name)
    $result.SupportsAll = $listRoute -and $getParameters -contains 'All'
    $result.SupportsFilter = $listRoute -and $getParameters -contains 'Filter'

    return $result
}

<#
.SYNOPSIS
    Returns the assignment information of a resource backed by custom Graph shim cmdlets.

.DESCRIPTION
    Reads the assignments relationship of the entity type and its assign action from the CSDL.

.PARAMETER Schema
    Specifies the CSDL schema nodes from Get-M365DSCGraphCsdlMetadata.

.PARAMETER EntityType
    Specifies the entity type, for example 'deviceCustomAttributeShellScript'.

.PARAMETER GetEntry
    Specifies the custom entry of the Get cmdlet.

.OUTPUTS
    A hashtable with the assignment keys of the cmdlet information, or $null without assignments.
#>
function Get-M365DSCCustomShimAssignmentInfo
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $Schema,

        [Parameter(Mandatory = $true)]
        [System.String]
        $EntityType,

        [Parameter(Mandatory = $true)]
        [System.Object]
        $GetEntry
    )

    $listRoute = @($GetEntry.Variants | Where-Object -Property 'URI' -NotMatch '\{[^}]+\}$')[0].URI
    $entityNode = @($Schema.EntityType | Where-Object -Property Name -EQ $EntityType)[0]
    $relationship = $entityNode.NavigationProperty | Where-Object -Property Name -EQ 'assignments'
    if ($null -eq $relationship -or [System.String]::IsNullOrEmpty($listRoute))
    {
        return $null
    }

    $assignAction = $Schema.Action | Where-Object -FilterScript {
        $_.Name -eq 'assign' -and @($_.Parameter)[0].Type -eq "graph.$EntityType"
    } | Select-Object -First 1
    $rootParameter = $assignAction.Parameter | Where-Object -Property Type -EQ $relationship.Type | Select-Object -First 1
    if ($null -eq $rootParameter)
    {
        return $null
    }

    return @{
        HasAssignments           = $true
        AssignmentCmdlet         = $null
        AssignmentRepository     = $listRoute.TrimStart('/')
        AssignmentRootIdentifier = $rootParameter.Name
    }
}
