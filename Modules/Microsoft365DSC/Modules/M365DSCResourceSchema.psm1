$Script:M365DSCWorkloads = @('AAD', 'ADO', 'AZURE', 'COMMERCE', 'DEFENDER', 'EXO', 'FABRIC', 'INTUNE', 'O365', 'OD', 'PLACES', 'PLANNER', 'PP', 'SC', 'SENTINEL', 'SH', 'SPO', 'TEAMS', 'VIVA')
$Script:M365DSCModuleManifestPath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Microsoft365DSC.psd1'

<#
.SYNOPSIS
    Gets the authentication mode based on the specified parameters.

.DESCRIPTION
    This function gets the used authentication mode based on the specified parameters

.PARAMETER Parameters
    Specifies a hashtable of parameters to use for determining the authentication mode. The keys and values in the hashtable should match the parameters of the Connect-M365Tenant function.

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCAuthenticationMode
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Parameters
    )

    # Cache frequently accessed values to reduce hashtable lookups
    $applicationId = $Parameters.ApplicationId
    $tenantId = $Parameters.TenantId
    $credential = $Parameters.Credential

    # Check service principal authentication modes first (most common in automation)
    if ($applicationId -and $tenantId)
    {
        if ($Parameters.CertificateThumbprint)
        {
            return 'ServicePrincipalWithThumbprint'
        }
        if ($Parameters.ApplicationSecret)
        {
            return 'ServicePrincipalWithSecret'
        }
        if ($Parameters.CertificatePath -and $Parameters.CertificatePassword)
        {
            return 'ServicePrincipalWithPath'
        }
    }

    # Check credential-based authentication
    if ($credential)
    {
        if ($applicationId)
        {
            return 'CredentialsWithApplicationId'
        }
        if ($tenantId)
        {
            return 'CredentialsWithTenantId'
        }
        return 'Credentials'
    }

    # Check other authentication modes
    if ($Parameters.ManagedIdentity)
    {
        return 'ManagedIdentity'
    }

    if ($Parameters.AccessTokens)
    {
        return 'AccessTokens'
    }

    # Default to interactive
    return 'Interactive'
}

<#
.SYNOPSIS
    Converts a hashtable to Microsoft365DSC string format.

.DESCRIPTION
    Uses the Microsoft365DSC converter assembly to serialize a hashtable into the string representation used by logging and display helpers.

.PARAMETER Hashtable
    Specifies the hashtable to convert.

.FUNCTIONALITY
    Internal
#>
function Convert-M365DscHashtableToString
{
    param
    (
        [Parameter()]
        [System.Collections.Hashtable]
        $Hashtable
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop
    return [Microsoft365DSC.Converter.HashtableConverter]::ConvertToString($Hashtable)
}

<#
.SYNOPSIS
    Stores the DSC resource dictionary in module scope.

.DESCRIPTION
    Sets the cached dictionary of resource metadata used by other helper functions.

.PARAMETER DscResourceDictionary
    Specifies the resource dictionary to cache.

.FUNCTIONALITY
    Internal
#>
function Set-M365DSCResourcesDictionary
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        $DscResourceDictionary
    )

    $Script:AllM365DSCResources = $DscResourceDictionary
}

<#
.SYNOPSIS
    Returns the cached DSC resource dictionary.

.DESCRIPTION
    Returns the module-scoped dictionary containing loaded Microsoft365DSC resource metadata.

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCResourcesDictionary
{
    [CmdletBinding()]
    param()

    $Script:AllM365DSCResources
}

<#
.SYNOPSIS
    Initializes the cached DSC resource dictionary.

.DESCRIPTION
    Loads Microsoft365DSC resource metadata into a module-scoped dictionary when not already initialized.

.FUNCTIONALITY
    Internal
#>
function Initialize-M365DSCResourcesDictionary
{
    [CmdletBinding()]
    param()

    if ($null -eq $Script:AllM365DSCResources -and -not $Global:IsTestEnvironment)
    {
        $Script:AllM365DSCResources = [System.Collections.Concurrent.ConcurrentDictionary[System.String, System.Object]]::new(
            [System.StringComparer]::InvariantCultureIgnoreCase)
    }
}

<#
.SYNOPSIS
    Gets the metadata of a single Microsoft365DSC resource.

.DESCRIPTION
    Returns the resource definition from the cached dictionary, building and caching it on first
    request. Returns $null when the resource is unknown.

.PARAMETER ResourceName
    Specifies the name of the resource without the MSFT_ prefix.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Object
#>
function Get-M365DSCResourceDefinition
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourceName
    )

    Initialize-M365DSCResourcesDictionary
    if ($null -eq $Script:AllM365DSCResources)
    {
        return $null
    }

    $definition = $null
    if ($Script:AllM365DSCResources.TryGetValue($ResourceName, [ref] $definition))
    {
        return $definition
    }

    $definition = @(Get-M365DSCResourceSchema -ResourceName $ResourceName) | Select-Object -First 1
    if ($null -ne $definition)
    {
        $null = $Script:AllM365DSCResources.TryAdd($definition.Name, $definition)
    }

    return $definition
}

<#
.SYNOPSIS
    Loads SchemaDefinition.json into the process-wide schema cache.

.DESCRIPTION
    No-op once the cache contains a schema. The cache lives in Microsoft365DSC.Cache.CacheManager, so
    it is shared with every other caller in the process.

.FUNCTIONALITY
    Internal
#>
function Initialize-M365DSCSchemaCache
{
    [CmdletBinding()]
    param()

    Initialize-M365DSCDllLoader -ErrorAction Stop

    if ([Microsoft365DSC.Cache.CacheManager]::IsSchemaLoaded)
    {
        return
    }

    $schemaPath = Join-Path -Path $PSScriptRoot -ChildPath '../SchemaDefinition.json'
    if (-not (Test-Path -Path $schemaPath))
    {
        throw "SchemaDefinition.json not found at expected path: $schemaPath. Ensure that the schema was properly included during module build and that the module is not being run from a non-standard location."
    }

    $schemaContent = [System.IO.File]::ReadAllText($schemaPath) | ConvertFrom-Json
    [Microsoft365DSC.Cache.CacheManager]::LoadSchema($schemaContent)
}

<#
.SYNOPSIS
    Returns resource metadata from SchemaDefinition.json.

.DESCRIPTION
    Drop-in replacement for the Name/Properties part of Get-DscResourceV2 -Module 'Microsoft365DSC'.
    Discovery has to run the PowerShell parser over every generated class file and generate MOF for
    each class in them, which costs seconds per call; the same information ships with the module in
    SchemaDefinition.json and is already cached in process.

    Which classes are resources comes from the manifest's DscResourcesToExport: complex types have
    the same MSFT_ prefix in the schema, so the name alone cannot tell them apart.

.PARAMETER ResourceName
    Limits the result to one resource, without the MSFT_ prefix. Doesn't return anything for an unknown resource.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Object[]
#>
function Get-M365DSCResourceSchema
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter()]
        [System.String]
        $ResourceName
    )

    Initialize-M365DSCSchemaCache

    if ($PSBoundParameters.ContainsKey('ResourceName'))
    {
        $names = @($ResourceName)
    }
    else
    {
        $names = Get-M365DSCExportedResourceNames
    }

    $result = @()

    foreach ($name in $names)
    {
        $definition = [Microsoft365DSC.Cache.CacheManager]::FilterLoadedCimClassesByName("MSFT_$name")
        if ($null -eq $definition)
        {
            continue
        }

        $properties = [Microsoft365DSC.Cache.CacheManager]::GetResourceProperties($definition)

        # DSC injects these two into every resource keyword, so discovery reports them and the
        # schema does not. Configurations do use DependsOn, and callers that validate property
        # names against this list would reject it.
        $properties += @(
            [PSCustomObject] @{
                Name         = 'DependsOn'
                PropertyType = '[string[]]'
                IsMandatory  = $false
                Values       = [System.String[]] @()
                Option       = 'Write'
                Description  = ''
            },
            [PSCustomObject] @{
                Name         = 'PsDscRunAsCredential'
                PropertyType = '[PSCredential]'
                IsMandatory  = $false
                Values       = [System.String[]] @()
                Option       = 'Write'
                Description  = ''
            })

        # Typed return to mimic Get-DscResourceV2 returns without calling it
        $result += [PSCustomObject] @{
            Name                 = $name
            ResourceType         = "MSFT_$name"
            FriendlyName         = $null
            CompanyName          = 'Microsoft Corporation'
            Module               = $null
            Path                 = $script:M365DSCModuleManifestPath
            ParentPath           = Split-Path -Path $script:M365DSCModuleManifestPath -Parent
            ImplementedAs        = 'PowerShell'
            ImplementationDetail = 'ClassBased'
            Properties           = $properties
            Description          = $definition['Description']
        }
    }

    return $result
}

<#
.SYNOPSIS
    Returns all Microsoft365DSC resource names in the module.

.DESCRIPTION
    Enumerates resource module files and returns resource names without MSFT_ prefix.

.FUNCTIONALITY
    Public

.OUTPUTS
    System.String[]
#>
function Get-M365DSCAllResources
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param ()

    if ($Global:IsTestEnvironment)
    {
        return [System.String[]] @()
    }

    return [System.String[]] (Get-M365DSCExportedResourceNames)
}

<#
.SYNOPSIS
    Returns the resource names listed in the module manifest's DscResourcesToExport.

.DESCRIPTION
    Reads the manifest once per module instance and caches the names.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Object[]
#>
function Get-M365DSCExportedResourceNames
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param ()

    if ($null -eq $Script:M365DSCExportedResourceNames)
    {
        $Script:M365DSCExportedResourceNames = @((Import-PowerShellDataFile -Path $script:M365DSCModuleManifestPath).DscResourcesToExport)
    }

    return $Script:M365DSCExportedResourceNames
}

<#
.SYNOPSIS
    Derives workload names from resource names.

.DESCRIPTION
    Maps resource name prefixes to known workload identifiers and returns distinct workload values.

.PARAMETER ResourceName
    Specifies resource names to map to workloads.

.EXAMPLE
    PS> Get-M365DSCWorkloadForResource -ResourceName AADUser

.EXAMPLE
    PS> Get-M365DSCWorkloadForResource -ResourceName @('AADUser', 'AADGroup')

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String[]
#>
function Get-M365DSCWorkloadForResource
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter(Mandatory = $true, Position = 1)]
        [System.String[]]
        $ResourceName
    )

    $workloads = @()
    foreach ($resource in $ResourceName)
    {
        foreach ($workload in $Script:M365DSCWorkloads)
        {
            if ($resource -like "$($workload)*")
            {
                if ($workloads -notcontains $workload)
                {
                    $workloads += $workload
                    break
                }
            }
        }
    }

    return $workloads | Sort-Object
}

<#
.SYNOPSIS
    Removes authentication parameters from a bound parameter hashtable.

.DESCRIPTION
    Removes common authentication and runtime keys from a hashtable before comparison or serialization.

.PARAMETER BoundParameters
    Specifies the hashtable to sanitize.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable
#>
function Remove-M365DSCAuthenticationParameter
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $BoundParameters
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop

    $keysToRemove = [Microsoft365DSC.Utilities.Utilities]::AuthenticationPropertyNames + @('Ensure', 'Verbose')

    foreach ($key in $keysToRemove)
    {
        if ($BoundParameters.ContainsKey($key))
        {
            $BoundParameters.Remove($key) | Out-Null
        }
    }

    return $BoundParameters
}

<#
.SYNOPSIS
    Returns the authentication parameters from a bound parameter hashtable.

.DESCRIPTION
    Returns a new hashtable with every authentication parameter of the bound parameters that has a value.

.PARAMETER BoundParameters
    Specifies the hashtable to read the authentication parameters from.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable
#>
function Get-M365DSCAuthenticationParameter
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $BoundParameters
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop

    $result = @{}
    foreach ($key in [Microsoft365DSC.Utilities.Utilities]::AuthenticationPropertyNames)
    {
        if ($null -ne $BoundParameters[$key])
        {
            $result.Add($key, $BoundParameters[$key])
        }
    }

    return $result
}

<#
.SYNOPSIS
    Masks sensitive authentication values in a hashtable.

.DESCRIPTION
    Replaces sensitive authentication-related property values with placeholder text for safe logging and reporting.

.PARAMETER BoundParameters
    Specifies the hashtable whose sensitive values should be masked.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable
#>
function Set-M365DSCAuthenticationParameterMask
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param(
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $BoundParameters
    )

    Initialize-M365DSCDllLoader -ErrorAction Stop

    foreach ($key in [Microsoft365DSC.Utilities.Utilities]::SecretPropertyNames)
    {
        if ($BoundParameters.ContainsKey($key))
        {
            $BoundParameters[$key] = '***'
        }
    }

    return $BoundParameters
}

<#
.SYNOPSIS
    Retrieves custom comparison parameters for a resource.

.DESCRIPTION
    Returns the resource's GetCompareParameters() override so that reporting compares the same way
    Test() does. Resources without an override return an empty hashtable. Results are cached per
    resource.

.PARAMETER ResourceName
    Specifies the resource name to retrieve compare parameters for.

.EXAMPLE
    PS> Get-M365DSCResourceComparisonParameters -ResourceName 'AADRoleAssignmentScheduleRequest'

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable
#>
function Get-M365DSCResourceComparisonParameters
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourceName
    )

    if ($null -eq $Script:CompareParametersCache)
    {
        $Script:CompareParametersCache = @{}
    }

    if ($Script:CompareParametersCache.ContainsKey($ResourceName))
    {
        return $Script:CompareParametersCache[$ResourceName]
    }

    $compareParameters = @{}

    try
    {
        $compareParameters = Get-M365DSCResourceCompareParameters -ResourceName $ResourceName
    }
    catch
    {
        Write-Warning -Message "Failed to retrieve comparison parameters for $ResourceName : $_"
    }

    $Script:CompareParametersCache[$ResourceName] = $compareParameters

    return $compareParameters
}

Export-ModuleMember -Function @(
    'Convert-M365DscHashtableToString',
    'Get-M365DSCAllResources',
    'Get-M365DSCAuthenticationMode',
    'Get-M365DSCAuthenticationParameter',
    'Get-M365DSCResourceComparisonParameters',
    'Get-M365DSCResourceDefinition',
    'Get-M365DSCResourceSchema',
    'Get-M365DSCResourcesDictionary',
    'Get-M365DSCWorkloadForResource',
    'Initialize-M365DSCResourcesDictionary',
    'Initialize-M365DSCSchemaCache',
    'Remove-M365DSCAuthenticationParameter',
    'Set-M365DSCAuthenticationParameterMask',
    'Set-M365DSCResourcesDictionary'
)
