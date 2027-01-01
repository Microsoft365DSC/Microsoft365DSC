$Script:IsPowerShellCore = $PSVersionTable.PSEdition -eq 'Core'
$Script:IsPsResourceGetAvailable = $null -ne (Get-Module -Name Microsoft.PowerShell.PSResourceGet -ListAvailable)
$Script:M365DSCDependenciesValidated = $false
$Script:M365DSCGraphShimLoaded = $false
$Script:M365DSCVerboseScopeDepth = 0

<#
.DESCRIPTION
    Reads every resource's settings.json, keyed by resource name without the MSFT_ prefix. A built
    module carries them folded into ResourcePermissions.json. The individual files are only opened
    in a working tree that has not been built yet.

.FUNCTIONALITY
    Internal
#>
function Import-M365DSCResourceSettings
{
    [CmdletBinding()]
    param()

    $settings = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
    $aggregatePath = Join-Path -Path $PSScriptRoot -ChildPath '../ResourcePermissions.json'

    if (Test-Path -Path $aggregatePath)
    {
        $aggregate = [System.IO.File]::ReadAllText($aggregatePath) | ConvertFrom-Json
        foreach ($resource in $aggregate.PSObject.Properties)
        {
            $settings.Add($resource.Name, $resource.Value)
        }

        return , $settings
    }

    $dscResourcesFolder = Join-Path -Path $PSScriptRoot -ChildPath '../DscResources'
    if (-not (Test-Path -Path $dscResourcesFolder))
    {
        Write-Verbose -Message "Neither '$aggregatePath' nor '$dscResourcesFolder' exists, resource settings will be empty."
        return , $settings
    }

    Write-Verbose -Message "No aggregate at '$aggregatePath', reading each resource's settings.json instead."
    foreach ($file in (Get-ChildItem -Path $dscResourcesFolder -Filter 'settings.json' -Recurse -File))
    {
        $resourceName = (Split-Path -Path $file.DirectoryName -Leaf).Replace('MSFT_', '')
        $settings.Add($resourceName, ([System.IO.File]::ReadAllText($file.FullName) | ConvertFrom-Json))
    }

    return , $settings
}

<#
.DESCRIPTION
    This function performs the one-time initialization of the M365DSC dependency and resource-settings
    metadata used throughout this module. It is wrapped in a function (rather than run as top-level module
    code) so that the scratch/intermediate variables it uses are released once it returns, instead of being
    pinned for the lifetime of the session as module-scope variables.

.FUNCTIONALITY
    Internal
#>
function Initialize-M365DSCModuleMgmt
{
    [CmdletBinding()]
    param()

    if ($null -eq $Script:M365DSCDependencies)
    {
        $Script:M365DSCDependencies = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $Script:M365DSCDevDependencies = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $dependencies = (Import-PowerShellDataFile "$PSScriptRoot/../Dependencies/Manifest.psd1").Dependencies
        $devDependencies = (Import-PowerShellDataFile "$PSScriptRoot/../Dependencies/DevManifest.psd1").Dependencies
        foreach ($dependency in $dependencies)
        {
            # TODO: Review again once ModuleFast can work with additional properties
            # https://github.com/microsoft/Microsoft365DSC/pull/6726
            # https://github.com/ykuijs/M365DSC_CICD/issues/53
            if ($dependency.ModuleName -eq 'PnP.PowerShell')
            {
                $dependency.DependsOn = @('Microsoft.Graph.Authentication')
            }
            $Script:M365DSCDependencies.Add($dependency.ModuleName, $dependency)
        }

        foreach ($devDependency in $devDependencies)
        {
            $Script:M365DSCDevDependencies.Add($devDependency.ModuleName, $devDependency)
        }

        $commandToModuleMap = @{}
        $moduleToResourceMap = @{}
        $Script:M365DSCResourceSettings = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $allResourceSettings = Import-M365DSCResourceSettings

        foreach ($entry in $allResourceSettings.GetEnumerator()) {
            $jsonContent = $entry.Value
            foreach ($commandMap in ($jsonContent.commands | Where-Object -Property module -NotIn $Script:M365DSCDevDependencies.Keys)) {
                $commandToModuleMap[$commandMap.module] += @($commandMap.cmdlets)
                $moduleToResourceMap[$commandMap.module] += @($entry.Key)
            }
            $Script:M365DSCResourceSettings.Add($entry.Key, @{
                requiredModules = $jsonContent.requiredModules | Where-Object { $_ -notin $Script:M365DSCDevDependencies.Keys }
                mode = $jsonContent.mode
            })
        }

        Write-Verbose -Message "Loading current configuration from config.json"
        $Script:M365DSCValidatedDependencies = [System.Collections.Generic.List[System.String]]::new($Script:M365DSCDependencies.Count + $Script:M365DSCDevDependencies.Count)
        $configAsPsCustomObject = Get-Content -Path "$PSScriptRoot/../config.json" | ConvertFrom-Json
        $configAsHashtable = @{}
        foreach ($property in $configAsPsCustomObject.PSObject.Properties)
        {
            $configAsHashtable.Add($property.Name, $property.Value)
        }
        $Script:CurrentConfiguration = $configAsHashtable
        $globalRequiredModules = $Script:CurrentConfiguration.requiredModules
        $shimFunctions = $null
        foreach ($entry in $commandToModuleMap.GetEnumerator())
        {
            if (-not $Script:M365DSCDependencies.ContainsKey($entry.Key))
            {
                # The Graph shim may define custom cmdlets the Graph SDK does not ship in any module.
                if ($entry.Key -like 'Microsoft.Graph.*')
                {
                    if ($null -eq $shimFunctions)
                    {
                        $shimFunctions = @((Import-PowerShellDataFile -Path "$PSScriptRoot/M365DSCGraphShim.psd1").FunctionsToExport)
                    }
                    if (@($entry.Value | Where-Object -FilterScript { $_ -notin $shimFunctions }).Count -eq 0)
                    {
                        continue
                    }
                }


                $resourceNames = ($moduleToResourceMap[$entry.Key] | Sort-Object -Unique) -join ', '
                Write-Warning -Message "Module '$($entry.Key)' is referenced in the settings.json 'commands' of resource(s) {$resourceNames} but is missing from Dependencies/Manifest.psd1."
                continue
            }
            $sortedFunctions = @($globalRequiredModules.$($entry.Key)) + @($entry.Value) | Sort-Object -Unique
            $Script:M365DSCDependencies[$entry.Key].Commands = $sortedFunctions
        }
        $Script:M365DSCRequiredModules = @($globalRequiredModules.psobject.Properties.Name)
        $Script:M365DSCRequiredModulesLoaded = $false
    }
}
Initialize-M365DSCModuleMgmt

<#
.SYNOPSIS
    Returns resource settings metadata loaded by module management.

.DESCRIPTION
    Returns the in-memory dictionary of resource settings built from each resource settings.json file.
#>
function Get-M365DSCResourceSettings
{
    [CmdletBinding()]
    param()

    return $Script:M365DSCResourceSettings
}

<#
.SYNOPSIS
    Returns one resource's settings.json content.

.DESCRIPTION
    Returns everything a resource declares about itself, being its permissions, roles, required
    modules, commands and mode. Returns $null for a resource the module carries no settings for.

.PARAMETER ResourceName
    Name of the resource, with or without its MSFT_ prefix.
#>
function Get-M365DSCResourceSetting
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourceName
    )

    if ($null -eq $Script:M365DSCAllResourceSettings)
    {
        $Script:M365DSCAllResourceSettings = Import-M365DSCResourceSettings
    }

    $settings = $null
    $null = $Script:M365DSCAllResourceSettings.TryGetValue($ResourceName.Replace('MSFT_', ''), [ref] $settings)

    return $settings
}

<#
.SYNOPSIS
    Returns globally required module names for Microsoft365DSC.

.DESCRIPTION
    Returns the module names defined as required in the module configuration.
#>
function Get-M365DSCRequiredModules
{
    [CmdletBinding()]
    param()

    return $Script:M365DSCRequiredModules
}

<#
.SYNOPSIS
    Sets the required-modules-loaded state flag.

.DESCRIPTION
    Updates the module-scope flag used to track whether required modules were loaded in the current session.

.PARAMETER Value
    Specifies the new loaded state value.
#>
function Set-M365DSCRequiredModulesLoaded
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.Boolean]$Value
    )

    $Script:M365DSCRequiredModulesLoaded = $Value
}

<#
.SYNOPSIS
    Returns whether required modules are marked as loaded.

.DESCRIPTION
    Returns the module-scope boolean state indicating whether required modules were loaded.
#>
function Test-IsM365DSCRequiredModulesLoaded
{
    [CmdletBinding()]
    param()

    return $Script:M365DSCRequiredModulesLoaded
}

<#
.SYNOPSIS
    Returns the current Microsoft365DSC module configuration.

.DESCRIPTION
    Returns a cloned hashtable of the loaded module configuration values.

.OUTPUTS
    System.Collections.Hashtable
#>
function Get-M365DSCModuleConfiguration
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param()

    return $Script:CurrentConfiguration.Clone()
}

<#
.SYNOPSIS
    Updates a single Microsoft365DSC module configuration value.

.DESCRIPTION
    Sets a configuration entry in the current module configuration hashtable.

.PARAMETER Key
    Specifies the configuration key to update.

.PARAMETER Value
    Specifies the value to assign to the configuration key.
#>
function Set-M365DSCModuleConfiguration
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Key,

        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowEmptyString()]
        [AllowNull()]
        [System.Object]
        $Value
    )

    $Script:CurrentConfiguration.$Key = $Value
}

<#
.SYNOPSIS
    Validates that required Microsoft365DSC dependencies are installed.

.DESCRIPTION
    Checks dependency health and throws when required module versions are missing.
    Validation can be skipped by session flags already used by Microsoft365DSC.

.FUNCTIONALITY
    Internal
#>
function Confirm-M365DSCDependencies
{
    [CmdletBinding()]
    param()

    if (-not $Script:IsPowerShellCore)
    {
        Write-Verbose -Message 'Windows PowerShell relays every resource to PowerShell 7, which validates the dependencies.'
        return
    }

    if (-not $Script:M365DSCDependenciesValidated -and ($null -eq $Global:M365DSCSkipDependenciesValidation -or -not $Global:M365DSCSkipDependenciesValidation))
    {
        Write-Verbose -Message 'Dependencies were not already validated.'

        Test-CodePage
        $result = Update-M365DSCDependencies -ValidateOnly

        if ($result.Length -gt 0)
        {
            $ErrorMessage = "The following dependencies need updating:`r`n"
            foreach ($invalidDependency in $result)
            {
                $ErrorMessage += '    * ' + $invalidDependency.ModuleName + "`r`n"
            }
            $ErrorMessage += 'Please run Update-M365DSCDependencies as Administrator. '
            $Script:M365DSCDependenciesValidated = $false
            Add-M365DSCEvent -Message $ErrorMessage -EntryType 'Error' `
                -EventID 1 -Source $($MyInvocation.MyCommand.Source)
            throw $ErrorMessage
        }
        else
        {
            Write-Verbose -Message 'Dependencies were all successfully validated.'
            $Script:M365DSCDependenciesValidated = $true
        }
    }
    else
    {
        Write-Debug -Message 'Dependencies were already successfully validated.'
    }
}

<#
.SYNOPSIS
    Assigns $VerbosePreference inside a set of module scopes.

.DESCRIPTION
    Skips any scope that doesn't allow the assignment instead of failing the caller.

.PARAMETER Scope
    Specifies the modules whose session state receives the value.

.PARAMETER Preference
    Specifies the value to assign.

.FUNCTIONALITY
    Internal
#>
function Set-M365DSCVerbosePreferenceInScope
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Management.Automation.PSModuleInfo[]]
        $Scope,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Preference
    )

    $value = $Preference
    try
    {
        $value = [System.Management.Automation.ActionPreference] [System.Enum]::Parse(
            [System.Management.Automation.ActionPreference], $Preference, $true)
    }
    catch
    {
        $value = $Preference
    }

    foreach ($module in $Scope)
    {
        if ($null -eq $module.SessionState)
        {
            continue
        }

        try
        {
            $module.SessionState.PSVariable.Set('VerbosePreference', $value)
        }
        catch
        {
            continue
        }
    }
}

<#
.SYNOPSIS
    Confines the verbose stream to the Microsoft365DSC module scopes.

.DESCRIPTION
    Write-Verbose resolves $VerbosePreference through the scope chain of the module it runs in.
    Silencing the global scope and raising it again inside the Microsoft365DSC scopes keeps the
    messages Microsoft365DSC writes and drops those of every dependency.

    The ambient value comes from the global scope. The caller's own $VerbosePreference is unusable
    as the source because an outer call has already overridden it in every Microsoft365DSC scope.

    Restore levels the per-scope values with the global one. The values stay in place because
    an optimized module scope doesn't allow variable removal.

.PARAMETER Restore
    Specifies the previous preference to restore.

.EXAMPLE
    PS> $previous = Set-M365DSCVerboseScope
    PS> try { Invoke-Something } finally { $null = Set-M365DSCVerboseScope -Restore $previous }

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function Set-M365DSCVerboseScope
{
    [CmdletBinding(DefaultParameterSetName = 'Apply')]
    [OutputType([System.String])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Restore')]
        [AllowNull()]
        [System.String]
        $Restore
    )

    $rootModule = Get-Module -Name 'Microsoft365DSC'
    if ($null -eq $rootModule)
    {
        return $global:VerbosePreference
    }

    $scopes = @($rootModule) + @($rootModule.NestedModules)

    if ($PSCmdlet.ParameterSetName -eq 'Restore')
    {
        $Script:M365DSCVerboseScopeDepth--
        if ($Script:M365DSCVerboseScopeDepth -gt 0)
        {
            return $Restore
        }

        $global:VerbosePreference = $Restore
        Set-M365DSCVerbosePreferenceInScope -Scope $scopes -Preference $Restore
        return $Restore
    }

    $Script:M365DSCVerboseScopeDepth++
    if ($Script:M365DSCVerboseScopeDepth -gt 1)
    {
        return $global:VerbosePreference
    }

    $previous = $global:VerbosePreference
    $global:VerbosePreference = 'SilentlyContinue'
    Set-M365DSCVerbosePreferenceInScope -Scope $scopes -Preference $previous

    return $previous
}

<#
.SYNOPSIS
    Imports a module without its load-time output reaching the verbose stream.

.DESCRIPTION
    An imported module resolves $VerbosePreference from the global scope, so -Verbose:$false on
    Import-Module leaves every "Importing cmdlet" and "Exporting function" line in place. Lowering
    the global preference for the duration of the call is the only thing that silences them.

.PARAMETER Parameters
    Specifies the parameters to splat onto Import-Module.

.EXAMPLE
    PS> Import-M365DSCDependencyModule -Parameters @{ Name = 'Microsoft.Graph.Authentication' }

.FUNCTIONALITY
    Internal
#>
function Import-M365DSCDependencyModule
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Parameters
    )

    $VerbosePreference = 'SilentlyContinue'
    $previousVerbosePreference = $global:VerbosePreference
    $global:VerbosePreference = 'SilentlyContinue'
    try
    {
        Import-Module @Parameters
    }
    finally
    {
        $global:VerbosePreference = $previousVerbosePreference
    }
}

<#
.SYNOPSIS
    Loads the newest Microsoft.Identity.Client of ExchangeOnlineManagement and MicrosoftTeams.

.DESCRIPTION
    Only the first Microsoft.Identity.Client loaded into the default load context of PowerShell 7
    stays, and a module fails to load with an older version than its own. Doesn't do anything in
    Windows PowerShell or when Microsoft.Identity.Client is already loaded.

.EXAMPLE
    PS> Initialize-M365DSCIdentityClient

.FUNCTIONALITY
    Internal
#>
function Initialize-M365DSCIdentityClient
{
    [CmdletBinding()]
    param()

    if ($PSEdition -ne 'Core')
    {
        return
    }

    foreach ($assembly in [System.Runtime.Loader.AssemblyLoadContext]::Default.Assemblies)
    {
        if ($assembly.GetName().Name -eq 'Microsoft.Identity.Client')
        {
            return
        }
    }

    $candidates = @{
        ExchangeOnlineManagement = 'netCore/Microsoft.Identity.Client.dll'
        MicrosoftTeams           = 'netcoreapp3.1/Microsoft.Identity.Client.dll'
    }
    $identityClientPath = $null
    $identityClientVersion = $null
    foreach ($candidate in $candidates.GetEnumerator())
    {
        $requiredModule = @{
            ModuleName      = $candidate.Key
            RequiredVersion = $Script:M365DSCDependencies[$candidate.Key].RequiredVersion
        }
        $module = Get-Module -FullyQualifiedName $requiredModule -ListAvailable | Select-Object -First 1
        if ($null -eq $module)
        {
            continue
        }

        $path = Join-Path -Path $module.ModuleBase -ChildPath $candidate.Value
        if (-not (Test-Path -Path $path))
        {
            continue
        }

        $version = [System.Reflection.AssemblyName]::GetAssemblyName($path).Version
        if ($null -eq $identityClientVersion -or $version -gt $identityClientVersion)
        {
            $identityClientPath = $path
            $identityClientVersion = $version
        }
    }

    if ($null -eq $identityClientPath)
    {
        Write-Verbose -Message 'Neither ExchangeOnlineManagement nor MicrosoftTeams ships Microsoft.Identity.Client in the required version. Microsoft.Identity.Client is not preloaded.'
        return
    }

    $null = [System.Reflection.Assembly]::LoadFrom($identityClientPath)
    Write-Verbose -Message "Preloaded Microsoft.Identity.Client $identityClientVersion from '$identityClientPath'."
}

<#
.SYNOPSIS
    Ensures the module of a workload loads in the version the dependency manifest requires.

.DESCRIPTION
    Imports the required version only when PowerShell would auto-load another one. Warns when
    another version is already loaded.

.PARAMETER Workload
    Specifies the MSCloudLoginAssistant workload that is about to connect.

.EXAMPLE
    PS> Confirm-M365DSCWorkloadModule -Workload 'ExchangeOnline'

.FUNCTIONALITY
    Internal
#>
function Confirm-M365DSCWorkloadModule
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $Workload
    )

    $moduleName = switch ($Workload)
    {
        'ExchangeOnline' { 'ExchangeOnlineManagement' }
        'SecurityComplianceCenter' { 'ExchangeOnlineManagement' }
        'MicrosoftPlaces' { 'MicrosoftPlaces' }
        'MicrosoftTeams' { 'MicrosoftTeams' }
        'PnP' { 'PnP.PowerShell' }
    }

    if ($null -eq $moduleName -or $Script:M365DSCValidatedDependencies.Contains($moduleName))
    {
        return
    }

    $manifestModule = $Script:M365DSCDependencies[$moduleName]
    if ($null -eq $manifestModule -or ($manifestModule.PowerShellCore -and $PSEdition -ne 'Core'))
    {
        return
    }

    $requiredVersion = [System.Version]$manifestModule.RequiredVersion
    $loadedModule = Get-Module -Name $moduleName
    if ($null -ne $loadedModule)
    {
        if ($loadedModule.Version -ne $requiredVersion)
        {
            Write-Warning -Message "Module '$moduleName' is already loaded with version '$($loadedModule.Version)' instead of the required version '$requiredVersion'. Start a new PowerShell session to load the required version."
        }
        $Script:M365DSCValidatedDependencies.Add($moduleName)
        return
    }

    $autoloadVersion = $null
    $requiredManifestPath = $null
    foreach ($modulePath in ($env:PSModulePath -split [System.IO.Path]::PathSeparator))
    {
        $moduleFolder = Join-Path -Path $modulePath -ChildPath $moduleName
        if ([System.String]::IsNullOrEmpty($modulePath) -or -not (Test-Path -Path $moduleFolder))
        {
            continue
        }

        $highestVersion = $null
        foreach ($versionFolder in (Get-ChildItem -Path $moduleFolder -Directory))
        {
            $version = $null
            if (-not [System.Version]::TryParse($versionFolder.Name, [ref]$version) -or
                -not (Test-Path -Path (Join-Path -Path $versionFolder.FullName -ChildPath "$moduleName.psd1")))
            {
                continue
            }

            if ($null -eq $requiredManifestPath -and $version -eq $requiredVersion)
            {
                $requiredManifestPath = Join-Path -Path $versionFolder.FullName -ChildPath "$moduleName.psd1"
            }

            if ($null -eq $highestVersion -or $version -gt $highestVersion)
            {
                $highestVersion = $version
            }
        }

        if ($null -eq $autoloadVersion)
        {
            $autoloadVersion = $highestVersion
        }

        if ($null -ne $requiredManifestPath -and $null -ne $autoloadVersion)
        {
            break
        }
    }

    if ($null -eq $requiredManifestPath)
    {
        throw "Module '$moduleName' with the required version '$requiredVersion' is not installed. Please run Update-M365DSCDependencies."
    }

    if ($autoloadVersion -ne $requiredVersion)
    {
        Write-Warning -Message "Module '$moduleName' would auto-load with version '$autoloadVersion' instead of the required version '$requiredVersion'. Importing the required version. Run Uninstall-M365DSCOutdatedDependencies to remove the other versions."
        Import-M365DSCDependencyModule -Parameters @{
            Name                = $requiredManifestPath
            Global              = $true
            DisableNameChecking = $true
            ErrorAction         = 'Stop'
        }
    }

    $Script:M365DSCValidatedDependencies.Add($moduleName)
}

<#
.SYNOPSIS
    Ensures a dependency module is loaded at the required version.

.DESCRIPTION
    Loads dependency modules on demand, validates versions, and recursively validates dependency chains.
    For Graph typed modules, it applies the Microsoft365DSC Graph shim behavior.

.PARAMETER ModuleName
    Specifies the dependency module name to validate and load.

.EXAMPLE
    PS> Confirm-M365DSCLoadedModule -ModuleName 'Microsoft.Graph.Authentication'

.FUNCTIONALITY
    Internal
#>
function Confirm-M365DSCLoadedModule
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $ModuleName
    )

    if ($Script:M365DSCValidatedDependencies.Contains($ModuleName))
    {
        Write-Verbose -Message "Module '$ModuleName' has already been validated."
        return
    }

    # Graph Shim intercept: Replace typed Graph SDK
    # sub-modules with the lightweight M365DSCGraphShim module that wraps
    # Invoke-MgGraphRequest. Microsoft.Graph.Authentication is always loaded
    # natively because it provides Connect-MgGraph and the underlying HTTP client.
    if ($ModuleName -like 'Microsoft.Graph.*' -and
        $ModuleName -ne 'Microsoft.Graph.Authentication')
    {
        if (-not $Script:M365DSCGraphShimLoaded)
        {
            Write-Verbose -Message "Graph Shim enabled: importing M365DSCGraphShim instead of '$ModuleName'."
            # Ensure Microsoft.Graph.Authentication is loaded first
            Confirm-M365DSCLoadedModule -ModuleName 'Microsoft.Graph.Authentication'

            Import-M365DSCDependencyModule -Parameters @{
                Name                = "$PSScriptRoot/M365DSCGraphShim.psd1"
                Global              = $true
                Force               = $true
                DisableNameChecking = $true
                Function            = '*'
                Cmdlet              = @()
                Variable            = @()
                Alias               = @()
                ErrorAction         = 'Stop'
            }
            $Script:M365DSCGraphShimLoaded = $true
        }
        else
        {
            Write-Verbose -Message "Graph Shim already loaded, skipping import for '$ModuleName'."
        }

        $Script:M365DSCValidatedDependencies.Add($ModuleName)
        return
    }

    $manifestModule = $Script:M365DSCDependencies[$ModuleName]
    if ($null -eq $manifestModule)
    {
        Write-Warning -Message "Module '$ModuleName' is not declared in Dependencies/Manifest.psd1, loading the latest installed version. `nCheck the requiredModules and commands entries of the resource settings.json files and the requiredModules of config.json."
    }

    if ($null -ne $manifestModule.DependsOn -and $manifestModule.DependsOn.Count -gt 0)
    {
        foreach ($dependency in $manifestModule.DependsOn)
        {
            Write-Verbose -Message "Validating dependency '$dependency' for module '$ModuleName'."
            Confirm-M365DSCLoadedModule -ModuleName $dependency
        }
    }

    $loadedModule = Get-Module -Name $ModuleName
    if ($null -eq $manifestModule -and $null -ne $loadedModule)
    {
        Write-Verbose -Message "Module '$ModuleName' is not declared and already loaded with version '$($loadedModule.Version)'."
        if (-not $Script:M365DSCValidatedDependencies.Contains($ModuleName))
        {
            $Script:M365DSCValidatedDependencies.Add($ModuleName)
        }
        return
    }

    $importModuleSplat = @{
        Name                = $ModuleName
        Global              = $true
        Alias               = @()
        Cmdlet              = @()
        Variable            = @()
        DisableNameChecking = $true
        ErrorAction         = 'Stop'
    }

    if ($null -ne $manifestModule)
    {
        $importModuleSplat.Add('RequiredVersion', $manifestModule.RequiredVersion)
    }

    if ($manifestModule.Commands.Count -gt 0)
    {
        $importModuleSplat.Add('Function', $manifestModule.Commands)
        $importModuleSplat.Cmdlet = $manifestModule.Commands
    }

    if ($null -eq $loadedModule)
    {
        Write-Verbose -Message "Module '$ModuleName' is not loaded. Importing it now."
        Import-M365DSCDependencyModule -Parameters $importModuleSplat
        Write-Verbose -Message "Module '$ModuleName' with version '$($manifestModule.RequiredVersion)' has been imported."
    }
    elseif ($loadedModule.Version -ne $manifestModule.RequiredVersion)
    {
        Write-Verbose -Message "Module '$ModuleName' is loaded but the version '$($loadedModule.Version)' does not match the required version '$($manifestModule.RequiredVersion)'."
        $requiredModule = @{
            ModuleName      = $ModuleName
            RequiredVersion = $manifestModule.RequiredVersion
        }
        if ($null -eq (Get-Module -FullyQualifiedName $requiredModule -ListAvailable))
        {
            throw "Module '$ModuleName' with the required version '$($manifestModule.RequiredVersion)' is not installed. Please run Update-M365DSCDependencies."
        }
        Remove-Module -Name $ModuleName -Force -ErrorAction SilentlyContinue
        Write-Verbose -Message "Unloaded module '$ModuleName' with version '$($loadedModule.Version)'."
        Import-M365DSCDependencyModule -Parameters $importModuleSplat
        Write-Verbose -Message "Re-imported module '$ModuleName' with version '$($manifestModule.RequiredVersion)'."
    }
    else
    {
        Write-Verbose -Message "Module '$ModuleName' is already loaded."
    }

    if (-not $Script:M365DSCValidatedDependencies.Contains($ModuleName))
    {
        $Script:M365DSCValidatedDependencies.Add($ModuleName)
    }
}

<#
.SYNOPSIS
    Validates dependencies required by a DSC resource module.

.DESCRIPTION
    Resolves required modules from resource settings and validates each dependency before resource execution.

.PARAMETER ModuleName
    Specifies the DSC resource module name whose dependencies should be validated.

.EXAMPLE
    PS> Confirm-M365DSCModuleDependency -ModuleName 'MSFT_AADApplication'

.FUNCTIONALITY
    Internal
#>
function Confirm-M365DSCModuleDependency
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $ModuleName
    )

    if ($Global:IsTestEnvironment -or $Script:CurrentConfiguration.skipModuleDependencyValidation)
    {
        Write-Verbose -Message "Skipping module dependency validation in test environment for module '$ModuleName'."
        return
    }

    $modulesToCheck = $Script:M365DSCResourceSettings[$ModuleName.Replace('MSFT_', '')].requiredModules
    foreach ($module in $modulesToCheck)
    {
        Write-Verbose -Message "Validating module dependency: $($module)"
        Confirm-M365DSCLoadedModule -ModuleName $module
    }
    Write-Verbose -Message "All dependencies for module '$ModuleName' have been validated."
}

<#
.SYNOPSIS
    Checks whether newer versions exist for configured dependencies.

.DESCRIPTION
    Queries the gallery for each configured dependency and reports modules with newer available versions.

.EXAMPLE
    PS> Test-M365DSCDependenciesForNewVersions

.FUNCTIONALITY
    Public
#>
function Test-M365DSCDependenciesForNewVersions
{
    [CmdletBinding()]
    param ()

    $moduleNames = @($Script:M365DSCDependencies.Keys)

    $galleryVersions = @{}
    $galleryErrors = @()
    try
    {
        if ($Script:IsPsResourceGetAvailable)
        {
            $galleryModules = Find-PSResource -Name $moduleNames -ErrorAction SilentlyContinue -ErrorVariable galleryErrors
        }
        else
        {
            $galleryModules = Find-Module -Name $moduleNames -ErrorAction SilentlyContinue -ErrorVariable galleryErrors
        }
    }
    catch
    {
        Write-Error -Message "Could not query the gallery for dependency versions: $($_.Exception.Message)"
        return
    }

    if (@($galleryModules).Count -eq 0 -and @($galleryErrors).Count -gt 0)
    {
        Write-Error -Message "Could not query the gallery for dependency versions: $(@($galleryErrors)[0].Exception.Message)"
        return
    }

    foreach ($galleryModule in $galleryModules)
    {
        $galleryVersion = [System.Version]($galleryModule.Version.ToString())
        if (-not $galleryVersions.ContainsKey($galleryModule.Name) -or $galleryVersion -gt $galleryVersions[$galleryModule.Name])
        {
            $galleryVersions[$galleryModule.Name] = $galleryVersion
        }
    }

    foreach ($dependency in $Script:M365DSCDependencies.Values)
    {
        if (-not $galleryVersions.ContainsKey($dependency.ModuleName))
        {
            Write-Host "Module {$($dependency.ModuleName)} was not found in the gallery"
            continue
        }

        $galleryVersion = $galleryVersions[$dependency.ModuleName]
        $installedModule = Get-Module -Name $dependency.ModuleName -ListAvailable | Sort-Object -Property Version -Descending | Select-Object -First 1
        if ($null -eq $installedModule)
        {
            Write-Host "Module {$($dependency.ModuleName)} is not installed, latest version available is {$galleryVersion}"
        }
        elseif ($galleryVersion -gt $installedModule.Version)
        {
            Write-Host "New version of {$($dependency.ModuleName)} is available {$galleryVersion}"
        }
    }
}

<#
.SYNOPSIS
    Gets the newest version of Microsoft365DSC in a repository.

.DESCRIPTION
    Doesn't return anything when the repository cannot be queried.

.PARAMETER Repository
    Specifies the repository to query.

.PARAMETER Proxy
    Specifies the proxy server used for the query.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Version
#>
function Get-M365DSCRepositoryModuleVersion
{
    [CmdletBinding()]
    [OutputType([System.Version])]
    param(
        [Parameter()]
        [System.String]
        $Repository = 'PSGallery',

        [Parameter()]
        [System.String]
        $Proxy
    )

    try
    {
        if ($Script:IsPsResourceGetAvailable -and [System.String]::IsNullOrEmpty($Proxy))
        {
            $versions = (Find-PSResource -Name 'Microsoft365DSC' -Repository $Repository -ErrorAction Stop).Version
        }
        else
        {
            $params = @{}
            if (-not [System.String]::IsNullOrEmpty($Proxy))
            {
                $params.Add('Proxy', $Proxy)
            }
            $versions = (Find-Module -Name 'Microsoft365DSC' -Repository $Repository @params -ErrorAction Stop).Version
        }

        return $versions | ForEach-Object -Process { [System.Version]$_.ToString() } | Sort-Object -Descending | Select-Object -First 1
    }
    catch
    {
        Write-Verbose -Message "Could not query the repository {$Repository} for the newest version of Microsoft365DSC: $($_.Exception.Message)"
    }
}

<#
.SYNOPSIS
    Validates the installed Microsoft365DSC module version.

.DESCRIPTION
    Compares local and gallery module versions and reports when a newer Microsoft365DSC module is available.


.EXAMPLE
    PS> Test-M365DSCModuleValidity

.FUNCTIONALITY
    Public
#>
function Test-M365DSCModuleValidity
{
    [CmdletBinding()]
    param()

    if ($Script:IsM365DSCModuleValidated)
    {
        Write-Verbose -Message 'The Microsoft365DSC module has already been validated in this session.'
        Write-Verbose -Message 'If you have updated the module, please restart your PowerShell session to re-validate.'
        return
    }

    if ($env:AZUREPS_HOST_ENVIRONMENT -like 'AzureAutomation*')
    {
        $message = 'Skipping check for newer version of Microsoft365DSC due to Azure Automation Environment restrictions.'
        Write-Verbose -Message $message
        return
    }

    $latestVersion = Get-M365DSCRepositoryModuleVersion
    $localVersion = (Get-Module -Name 'Microsoft365DSC').Version

    if ($null -ne $latestVersion -and $latestVersion -gt $localVersion)
    {
        Write-Host "There is a newer version of the 'Microsoft365DSC' module available on the gallery."
        Write-Host "To update the module and it's dependencies, run the following command:"
        Write-Host 'Update-M365DSCModule' -ForegroundColor Blue
    }

    $Script:IsM365DSCModuleValidated = $true
}

<#
.SYNOPSIS
    Tests whether a module folder or its parent folder is a junction or symbolic link.

.DESCRIPTION
    A linked module folder usually points to a working copy of the source code. Neither an update
    nor a removal may write through it.

.PARAMETER Path
    Specifies the base folder of the module.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCLinkedModulePath
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String]
        $Path
    )

    foreach ($folder in @($Path, (Split-Path -Path $Path -Parent)))
    {
        $item = Get-Item -LiteralPath $folder -Force -ErrorAction SilentlyContinue
        if ($null -ne $item -and ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint))
        {
            return $true
        }
    }

    return $false
}

<#
.SYNOPSIS
    Removes one installed module version.

.DESCRIPTION
    Deletes the folder of one installed module version. Errors are logged and reported without stopping
    the caller. Access-denied errors on a module under Program Files from a non-elevated session add a
    hint to run as local administrator.

.PARAMETER Module
    Specifies the installed module version to remove.

.FUNCTIONALITY
    Internal
#>
function Remove-M365DSCInstalledModuleVersion
{
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.PSModuleInfo]
        $Module
    )

    if (Test-M365DSCLinkedModulePath -Path $Module.ModuleBase)
    {
        Write-Warning -Message "$($Module.Name) Version $($Module.Version) in $($Module.ModuleBase) is a link to another folder and is not uninstalled."
        return
    }

    try
    {
        Write-Information -MessageData "Uninstalling $($Module.Name) Version {$($Module.Version)}"
        if (Test-Path -Path $Module.Path)
        {
            Remove-Item -Path $Module.ModuleBase -Force -Recurse -ErrorAction Stop
        }
    }
    catch
    {
        $message = "Could not uninstall $($Module.Name) Version $($Module.Version)"
        $isAccessDenied = $_.Exception -is [System.UnauthorizedAccessException] -or $_.Exception.Message -like '*Access to the path*denied*'
        if ($isAccessDenied -and ($PSEdition -eq 'Desktop' -or $IsWindows) -and
            -not [System.String]::IsNullOrEmpty($env:ProgramFiles) -and $Module.ModuleBase -like "$($env:ProgramFiles)*" -and
            -not (Test-M365DSCCurrentUserIsAdministrator))
        {
            $message += '. You need to run this command as a local administrator.'
        }
        New-M365DSCLogEntry -Message $message `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source)
        Write-Error -Message $message -ErrorAction Continue
    }
}

<#
.SYNOPSIS
    Removes outdated Microsoft365DSC module and dependency versions.

.DESCRIPTION
    Scans installed module versions and removes outdated Microsoft365DSC and dependency versions while preserving required versions.

.EXAMPLE
    PS> Uninstall-M365DSCOutdatedDependencies

.FUNCTIONALITY
    Public
#>
function Uninstall-M365DSCOutdatedDependencies
{
    [CmdletBinding()]
    param()

    try
    {
        $InformationPreference = 'Continue'

        [array]$microsoft365DscModules = Get-Module Microsoft365DSC -ListAvailable
        # The dependencies are pruned to the manifest of the loaded version, which has to be the newest one
        $loadedVersion = (Get-Module -Name Microsoft365DSC | Sort-Object -Property Version -Descending | Select-Object -First 1).Version
        $newestVersion = ($microsoft365DscModules | Sort-Object -Property Version -Descending | Select-Object -First 1).Version
        if ($null -ne $loadedVersion -and $null -ne $newestVersion -and $loadedVersion -lt $newestVersion)
        {
            Write-Warning -Message "The loaded Microsoft365DSC version $loadedVersion is older than the installed version $newestVersion. Start a new PowerShell session with version $newestVersion before removing outdated dependencies."
            return
        }

        $outdatedMicrosoft365DscModules = $microsoft365DscModules | Where-Object -Property Version -LT $newestVersion

        foreach ($module in $outdatedMicrosoft365DscModules)
        {
            Remove-M365DSCInstalledModuleVersion -Module $module
        }

        $allDependenciesExceptAuth = $Script:M365DSCDependencies.Values.GetEnumerator().Where({ $_.ModuleName -ne 'Microsoft.Graph.Authentication' })

        $i = 0
        foreach ($dependency in $allDependenciesExceptAuth)
        {
            $i++
            Write-Progress -Activity 'Scanning Dependencies' -PercentComplete ($i / $allDependenciesExceptAuth.Count * 100)
            try
            {
                if ($dependency.PowerShellCore -and -not $Script:IsPowerShellCore)
                {
                    Write-Verbose -Message "Skipping module {$($dependency.ModuleName)} as it is managed by PowerShell Core."
                    continue
                }
                $found = Get-Module $dependency.ModuleName -ListAvailable | Where-Object -Property Version -NE $dependency.RequiredVersion
                foreach ($foundModule in $found)
                {
                    Remove-M365DSCInstalledModuleVersion -Module $foundModule
                }
            }
            catch
            {
                Write-Error -Message "Could not uninstall {$($dependency.ModuleName)}" -ErrorAction Continue
            }
        }
        Write-Progress -Activity 'Scanning Dependencies' -Completed
    }
    catch
    {
        New-M365DSCLogEntry -Message 'Error uninstalling outdated dependencies:' `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source)
        Write-Error $_
    }

    $authModule = $Script:M365DSCDependencies['Microsoft.Graph.Authentication']
    try
    {
        Write-Information -MessageData 'Checking Microsoft.Graph.Authentication'
        $found = Get-Module $authModule.ModuleName -ListAvailable | Where-Object -Property Version -NE $authModule.RequiredVersion
        foreach ($foundModule in $found)
        {
            Remove-M365DSCInstalledModuleVersion -Module $foundModule
        }
    }
    catch
    {
        Write-Error -Message "Could not uninstall {$($authModule.ModuleName)}" -ErrorAction Continue
    }
}

<#
.SYNOPSIS
    Determines whether a module version is present on the module path.

.DESCRIPTION
    Probes every PSModulePath root for the manifest of the requested module version. This answers the
    common case without enumerating the metadata of every installed module.

.PARAMETER ModuleName
    Specifies the name of the module to look for.

.PARAMETER RequiredVersion
    Specifies the version the module directory must carry.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCDependencyManifestPath
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ModuleName,

        [Parameter(Mandatory = $true)]
        [System.String]
        $RequiredVersion
    )

    if ($null -eq $Script:M365DSCModulePathRoots)
    {
        $Script:M365DSCModulePathRoots = @($env:PSModulePath -split [System.IO.Path]::PathSeparator |
                Where-Object -FilterScript { -not [System.String]::IsNullOrWhiteSpace($_) })
    }

    foreach ($root in $Script:M365DSCModulePathRoots)
    {
        if (Test-Path -Path (Join-Path -Path $root -ChildPath "$ModuleName\$RequiredVersion\$ModuleName.psd1"))
        {
            return $true
        }
    }

    return $false
}

<#
.SYNOPSIS
    Installs or validates Microsoft365DSC dependencies.

.DESCRIPTION
    Validates, installs, or force-refreshes dependency modules according to manifest requirements and selected installation options.
    Warns in Windows PowerShell, because only PowerShell 7 loads the dependencies.

.PARAMETER Force
    Indicates that dependencies should be reinstalled even when required versions are present.

.PARAMETER ValidateOnly
    Indicates that only validation should run and missing dependencies should be returned.

.PARAMETER Scope
    Specifies the installation scope for dependency modules.

.PARAMETER Proxy
    Specifies the proxy server used for module installation requests.

.PARAMETER Repository
    Specifies the repository used to install dependencies.

.PARAMETER UsePowerShellGet
    Indicates that Install-Module should be used instead of Install-PSResource.

.PARAMETER Development
    Indicates that development dependencies should also be processed.

.EXAMPLE
    PS> Update-M365DSCDependencies

.EXAMPLE
    PS> Update-M365DSCDependencies -Force

.EXAMPLE
    PS> Update-M365DSCDependencies -Scope CurrentUser

.FUNCTIONALITY
    Public
#>
function Update-M365DSCDependencies
{
    [CmdletBinding()]
    param
    (
        [Parameter()]
        [Switch]
        $Force,

        [Parameter()]
        [Switch]
        $ValidateOnly,

        [Parameter()]
        [ValidateSet("CurrentUser", "AllUsers")]
        $Scope = "AllUsers",

        [Parameter()]
        [System.String]
        $Proxy,

        [Parameter()]
        [System.String]
        $Repository = 'PSGallery',

        [Parameter()]
        [switch]
        $UsePowerShellGet,

        [Parameter()]
        [Switch]
        $Development
    )

    try
    {
        $InformationPreference = 'Continue'
        $i = 0

        $returnValue = @()

        if (-not $Script:IsPowerShellCore -and -not $ValidateOnly)
        {
            Write-Warning -Message 'The dependencies are only needed in PowerShell 7. Run Update-M365DSCDependencies from an elevated PowerShell 7 console instead.'
        }

        $params = @{}
        if (-not [System.String]::IsNullOrEmpty($Proxy))
        {
            $params.Add('Proxy', $Proxy)
        }

        # Check if PSResourceGet is installed or not
        if (-not $Script:IsPsResourceGetAvailable -and -not $ValidateOnly)
        {
            Write-Warning -Message 'Microsoft.PowerShell.PSResourceGet is not installed, installing it now...'
            try
            {
                Install-Module -Name Microsoft.PowerShell.PSResourceGet -Scope $Scope -AllowClobber @params -Force -ErrorAction Stop -Repository PSGallery
                $Script:IsPsResourceGetAvailable = $true
            }
            catch
            {
                Write-Warning -Message "Failed to install Microsoft.PowerShell.PSResourceGet, continuing without it..."
            }
        }

        $scopedIsPsResourceGetAvailable = $Script:IsPsResourceGetAvailable
        if ($params.ContainsKey('Proxy'))
        {
            Write-Information -MessageData "Falling back to Install-Module because Install-PSResource does not support a proxy"
            $scopedIsPsResourceGetAvailable = $false
        }

        $dependencies = @($Script:M365DSCDependencies.Values)
        if ($Development)
        {
            $dependencies += @($Script:M365DSCDevDependencies.Values)
        }

        $isAdministratorRequired = -not $ValidateOnly -and ($PSEdition -eq 'Desktop' -or $IsWindows) -and $Scope -eq 'AllUsers' -and -not (Test-M365DSCCurrentUserIsAdministrator)
        $isAdministratorMissing = $false
        foreach ($dependency in $dependencies)
        {
            $i++
            $found = $null
            if (-not $ValidateOnly)
            {
                Write-Progress -Activity 'Scanning dependencies' -PercentComplete ($i / $dependencies.Count * 100)
            }
            try
            {
                if (-not $Force)
                {
                    if ($dependency.PowerShellCore -and -not $Script:IsPowerShellCore)
                    {
                        Write-Verbose -Message "The dependency {$($dependency.ModuleName)} requires PowerShell Core. Skipping."
                        continue
                    }
                    $found = Test-M365DSCDependencyManifestPath -ModuleName $dependency.ModuleName -RequiredVersion $dependency.RequiredVersion
                    if (-not $found)
                    {
                        $found = Get-Module $dependency.ModuleName -ListAvailable | Where-Object -Property Version -EQ $dependency.RequiredVersion
                    }
                    if (-not $found -and $Script:IsPsResourceGetAvailable)
                    {
                        $found = Get-PSResource -Name $dependency.ModuleName -Version $dependency.RequiredVersion -Scope $Scope -ErrorAction SilentlyContinue
                    }
                }

                if ((-not $found -or $Force) -and -not $ValidateOnly)
                {
                    # Stop at the first dependency to install when an AllUsers install is not elevated
                    if ($isAdministratorRequired)
                    {
                        $isAdministratorMissing = $true
                        break
                    }

                    if ($dependency.PowerShellCore -and -not $Script:IsPowerShellCore)
                    {
                        Write-Warning "The dependency {$($dependency.ModuleName)} requires PowerShell Core. Please run Update-M365DSCDependencies in PowerShell Core."
                        continue
                    }

                    Remove-Module $dependency.ModuleName -Force -ErrorAction SilentlyContinue
                    if ($dependency.ModuleName -like 'Microsoft.Graph*')
                    {
                        Remove-Module 'Microsoft.Graph.Authentication' -Force -ErrorAction SilentlyContinue
                    }

                    if ($scopedIsPsResourceGetAvailable -and -not $UsePowerShellGet)
                    {
                        Write-Information -MessageData "Using Install-PSResource to install $($dependency.ModuleName) with version {$($dependency.RequiredVersion)}"
                        Install-PSResource -Name $dependency.ModuleName -Version $dependency.RequiredVersion -Scope $Scope -AcceptLicense -SkipDependencyCheck -TrustRepository -Repository $Repository
                    }
                    else
                    {
                        Write-Information -MessageData "Using Install-Module to install $($dependency.ModuleName) with version {$($dependency.RequiredVersion)}"
                        Install-Module $dependency.ModuleName -RequiredVersion $dependency.RequiredVersion -AllowClobber -Force -Scope "$Scope" @Params -Repository $Repository
                    }
                }

                if (-not $found -and $validateOnly)
                {
                    $returnValue += $dependency
                }
            }
            catch
            {
                Write-Error -Message "Could not update or import {$($dependency.ModuleName)}: $($_.Exception.Message)" -ErrorAction Continue
            }
        }

        # The progress bar seems to hang sometimes. Make sure it is no longer displayed.
        Write-Progress -Activity 'Scanning dependencies' -Completed

        if ($isAdministratorMissing)
        {
            Write-Error -Message 'Cannot update the dependencies for Microsoft365DSC. You need to run this command as a local administrator.'
        }

        if ($ValidateOnly)
        {
            return $returnValue
        }
    }
    catch
    {
        New-M365DSCLogEntry -Message 'Error updating dependencies:' `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source)
        Write-Error $_ -ErrorAction Continue
    }
}

<#
.SYNOPSIS
    Tests whether Microsoft365DSC is installed in a Windows PowerShell module path.

.DESCRIPTION
    Looks in the all users and current user module paths of Windows PowerShell for any version of
    Microsoft365DSC. Always false outside of Windows.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCWindowsPowerShellModuleInstalled
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param()

    if ($PSVersionTable.PSEdition -eq 'Core' -and -not $IsWindows)
    {
        return $false
    }

    $modulePaths = @(
        (Join-Path -Path $env:ProgramFiles -ChildPath 'WindowsPowerShell\Modules\Microsoft365DSC')
        (Join-Path -Path ([System.Environment]::GetFolderPath('MyDocuments')) -ChildPath 'WindowsPowerShell\Modules\Microsoft365DSC')
    )

    foreach ($modulePath in $modulePaths)
    {
        if ((Test-Path -Path (Join-Path -Path $modulePath -ChildPath 'Microsoft365DSC.psd1')) -or
            (Test-Path -Path (Join-Path -Path $modulePath -ChildPath '*\Microsoft365DSC.psd1')))
        {
            return $true
        }
    }

    return $false
}

<#
.SYNOPSIS
    Gets the installed dependency versions that differ from the required versions.

.DESCRIPTION
    Searches every module path. On Windows, PowerShell 7 also reads the Windows PowerShell module paths.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Management.Automation.PSModuleInfo
#>
function Get-M365DSCOtherDependencyVersion
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSModuleInfo])]
    param()

    $requiredVersions = @{}
    foreach ($dependency in $Script:M365DSCDependencies.Values)
    {
        $requiredVersions[$dependency.ModuleName] = $dependency.RequiredVersion
    }

    if ($requiredVersions.Count -eq 0)
    {
        return
    }

    Get-Module -Name @($requiredVersions.Keys) -ListAvailable | Where-Object -FilterScript {
        $_.Version -ne $requiredVersions[$_.Name]
    }
}

<#
.SYNOPSIS
    Updates Microsoft365DSC and refreshes dependency state.

.DESCRIPTION
    Updates the Microsoft365DSC module, reloads the latest installed version, updates dependencies, and optionally removes outdated versions.
    In Windows PowerShell, only the Microsoft365DSC module is updated, because the Local Configuration Manager
    relays every resource to PowerShell 7. In PowerShell 7, the Microsoft365DSC module is not updated when it
    is installed in a Windows PowerShell module path, which PowerShell 7 also reads. It is also not updated when
    the repository has no newer version, or when any installed version is a junction or symbolic link.
    In PowerShell 7, it warns about other installed versions of the dependencies and where they are installed.

.PARAMETER Scope
    Specifies the installation scope used for update operations.

.PARAMETER Proxy
    Specifies the proxy server used for update operations.

.PARAMETER BaseRepository
    Specifies the repository used to update the Microsoft365DSC module.

.PARAMETER DependencyRepository
    Specifies the repository used to update dependencies.

.PARAMETER NoUninstall
    Indicates that outdated module and dependency versions should not be removed.

.EXAMPLE
    PS> Update-M365DSCModule

.EXAMPLE
    PS> Update-M365DSCModule -Scope CurrentUser

.EXAMPLE
    PS> Update-M365DSCModule -Scope AllUsers

.FUNCTIONALITY
    Public
#>
function Update-M365DSCModule
{
    [CmdletBinding()]
    param(
        [Parameter()]
        [ValidateSet("CurrentUser", "AllUsers")]
        $Scope = "AllUsers",

        [Parameter()]
        [System.String]
        $Proxy,

        [Parameter()]
        [System.String]
        $BaseRepository = 'PSGallery',

        [Parameter()]
        [System.String]
        $DependencyRepository = 'PSGallery',

        [Parameter()]
        [switch]
        $NoUninstall
    )

    $params = @{}
    $updateModule = $true

    if (-not [System.String]::IsNullOrEmpty($proxy))
    {
        $params.Add('Proxy', $Proxy)
    }

    $installedModules = @(Get-Module -Name 'Microsoft365DSC' -ListAvailable | Sort-Object -Property Version -Descending)
    $linkedModule = $installedModules | Where-Object -FilterScript {
        Test-M365DSCLinkedModulePath -Path $_.ModuleBase
    } | Select-Object -First 1

    if ($Script:IsPowerShellCore -and (Test-M365DSCWindowsPowerShellModuleInstalled))
    {
        Write-Warning -Message 'Microsoft365DSC is installed in Windows PowerShell and is not updated in PowerShell 7. Run Update-M365DSCModule from an elevated Windows PowerShell console to update it.'
        $updateModule = $false
    }
    elseif ($null -ne $linkedModule)
    {
        Write-Warning -Message "Microsoft365DSC is not updated, because $($linkedModule.ModuleBase) is a link to another folder."
        $updateModule = $false
    }
    elseif ($installedModules.Count -gt 0)
    {
        $repositoryVersion = Get-M365DSCRepositoryModuleVersion -Repository $BaseRepository -Proxy $Proxy
        if ($null -ne $repositoryVersion -and $installedModules[0].Version -ge $repositoryVersion)
        {
            Write-Verbose -Message "Microsoft365DSC {$($installedModules[0].Version)} is already the newest version in {$BaseRepository}."
            $updateModule = $false
        }
    }

    if ($updateModule)
    {
        try
        {
            Update-Module -Name 'Microsoft365DSC' @Params -ErrorAction Stop
        }
        catch
        {
            $updateError = $_
            if ($updateError.Exception.Message -like "*Module 'Microsoft365DSC' was not installed by using Install-Module*")
            {
                Write-Verbose -Message "The Microsoft365DSC module might have been installed with Install-PSResource"
                if ($Script:IsPsResourceGetAvailable)
                {
                    Write-Verbose -Message "Updating the Microsoft365DSC module using Update-PSResource..."
                    try
                    {
                        Update-PSResource -Name 'Microsoft365DSC' -Scope $Scope `
                            -TrustRepository -AcceptLicense -SkipDependencyCheck `
                            -Repository $BaseRepository -ErrorAction Stop
                    }
                    catch
                    {
                        if ($_.Exception.Message -like "*No installed packages*")
                        {
                            Write-Verbose -Message "Microsoft365DSC was neither installed using Install-Module nor Install-PSResource. Trying to install it now..."
                            Install-PSResource -Name 'Microsoft365DSC' -Scope $Scope `
                                -TrustRepository -AcceptLicense -SkipDependencyCheck `
                                -Repository $BaseRepository -ErrorAction Stop
                        }
                        else
                        {
                            New-M365DSCLogEntry -Message 'Error Updating Module:' `
                                -Exception $_ `
                                -Source $($MyInvocation.MyCommand.Source)
                            throw
                        }
                    }
                }
                else
                {
                    New-M365DSCLogEntry -Message 'Error Updating Module:' `
                        -Exception $updateError `
                        -Source $($MyInvocation.MyCommand.Source)
                    throw $updateError
                }
            }
            elseif ($updateError.Exception.Message -like "*was not updated because no valid module was found*")
            {
                Write-Verbose -Message "No valid module was found to update."
                $updateModule = $false
            }
            else
            {
                New-M365DSCLogEntry -Message 'Error Updating Module:' `
                    -Exception $updateError `
                    -Source $($MyInvocation.MyCommand.Source)
                throw $updateError
            }
        }
    }

    try
    {
        if ($updateModule)
        {
            Write-Verbose -Message "Unloading all instances of the Microsoft365DSC module from the current PowerShell session."
            Remove-Module Microsoft365DSC -Force
        }

        Write-Verbose -Message "Retrieving all versions of the Microsoft365DSC installed on the machine."
        [Array]$instances = Get-Module Microsoft365DSC -ListAvailable | Sort-Object -Property Version -Descending
        if ($instances.Length -gt 0)
        {
            Write-Verbose -Message "Loading version {$($instances[0].Version.ToString())} of the Microsoft365DSC module from {$($instances[0].ModuleBase)}"
            Import-Module Microsoft365DSC -RequiredVersion $instances[0].Version.ToString() -Force
        }
    }
    catch
    {
        New-M365DSCLogEntry -Message 'Error Updating Module:' `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source)
        throw $_
    }

    if ($Script:IsPowerShellCore)
    {
        Update-M365DSCDependencies -Scope $Scope -Proxy $Proxy -Repository $DependencyRepository
    }
    else
    {
        Write-Warning -Message 'The dependencies are only needed in PowerShell 7. Run Update-M365DSCModule or Update-M365DSCDependencies from an elevated PowerShell 7 console as well. Microsoft365DSC is not installed again in PowerShell 7 if any version of it is installed in Windows PowerShell.'
    }

    if (-not $NoUninstall)
    {
        Uninstall-M365DSCOutdatedDependencies
    }

    if ($Script:IsPowerShellCore)
    {
        $otherVersions = @(Get-M365DSCOtherDependencyVersion)
        if ($otherVersions.Count -gt 0)
        {
            $moduleLines = $otherVersions | ForEach-Object -Process { "    * $($_.Name) $($_.Version) in $($_.ModuleBase)" }
            $message = @('Other versions of the following dependencies are still installed. Run Uninstall-M365DSCOutdatedDependencies from an elevated PowerShell 7 console to remove them.') + $moduleLines
            Write-Warning -Message ($message -join [System.Environment]::NewLine)
        }
    }
}

<#
.SYNOPSIS
    Installs the Microsoft365DSC Dev branch package.

.DESCRIPTION
    Downloads the Dev branch archive from GitHub, installs required dependencies, and updates the local Microsoft365DSC module files.

.PARAMETER Scope
    Specifies the installation scope of the dependencies and of the module files. CurrentUser
    installs the module to the PowerShell modules folder of the user profile, AllUsers to the one
    in Program Files.

.EXAMPLE
    Install-M365DSCDevBranch

.EXAMPLE
    Install-M365DSCDevBranch -Scope CurrentUser

.FUNCTIONALITY
    Public
#>
function Install-M365DSCDevBranch
{
    [CmdletBinding()]
    param(
        [Parameter()]
        [ValidateSet('CurrentUser', 'AllUsers')]
        [System.String]
        $Scope = 'AllUsers'
    )

    if ($PSEdition -eq 'Core' -and -not $IsWindows)
    {
        throw 'Install-M365DSCDevBranch is only supported on Windows.'
    }

    $downloadPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath "M365DSCDev_$([System.Guid]::NewGuid())"
    try
    {
        $longPathsEnabled = (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem').LongPathsEnabled -eq 1
        if (-not $longPathsEnabled)
        {
            $message = 'Long paths are not enabled on this system. You may encounter issues with the installation of Microsoft365DSC because of long file names.'
            $message += 'To enable long paths, set the registry LongPathsEnabled DWORD entry to 1 in HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\FileSystem.'
            Write-Warning -Message $message
        }

        #region Download and Extract Dev branch's ZIP
        Write-Host 'Downloading the Zip package...' -NoNewline
        $url = 'https://github.com/microsoft/Microsoft365DSC/archive/Dev.zip'
        $null = New-Item -Path $downloadPath -ItemType Directory -Force
        $output = Join-Path -Path $downloadPath -ChildPath 'dev.zip'
        $extractPath = Join-Path -Path $downloadPath -ChildPath 'O365Dev'

        Invoke-WebRequest -Uri $url -OutFile $output -UseBasicParsing

        Expand-Archive $output -DestinationPath $extractPath -Force
        Write-Host 'Done' -ForegroundColor Green
        #endregion

        $sourcePath = Join-Path -Path $extractPath -ChildPath 'Microsoft365DSC-Dev\Modules\Microsoft365DSC'
        $manifest = Import-PowerShellDataFile (Join-Path -Path $sourcePath -ChildPath 'Microsoft365DSC.psd1')
        if (-not (Test-M365DSCCurrentUserIsAdministrator) -and $Scope -eq 'AllUsers')
        {
            throw 'Cannot install the Dev branch for all users. You need to run this command as a local administrator.'
        }

        #region Install M365DSC
        Write-Host 'Updating the Core Microsoft365DSC module...' -NoNewline
        $modulesRoot = Join-Path -Path $env:ProgramFiles -ChildPath 'PowerShell\Modules'
        if ($Scope -eq 'CurrentUser')
        {
            $modulesRoot = Join-Path -Path ([System.Environment]::GetFolderPath('MyDocuments')) -ChildPath 'PowerShell\Modules'
        }
        $defaultPath = Join-Path -Path $modulesRoot -ChildPath 'Microsoft365DSC'
        if (-not (Test-Path -LiteralPath $defaultPath))
        {
            $null = New-Item -Path $defaultPath -ItemType Directory -Force
        }
        $currentVersionPath = Join-Path -Path $defaultPath -ChildPath ([System.Version]$($manifest.ModuleVersion)).ToString()

        # Removes files and folders of a previous Dev branch install that no longer exist on Dev.
        # Version folders of installed releases are kept.
        $version = $null
        $installedItems = @()
        foreach ($rootItem in (Get-ChildItem -LiteralPath $defaultPath))
        {
            if ($rootItem.PSIsContainer -and [System.Version]::TryParse($rootItem.Name, [ref]$version))
            {
                continue
            }
            $installedItems += $rootItem
            if ($rootItem.PSIsContainer)
            {
                $installedItems += Get-ChildItem -LiteralPath $rootItem.FullName -Recurse
            }
        }
        foreach ($installedItem in $installedItems)
        {
            $relativePath = $installedItem.FullName.Substring($defaultPath.Length).TrimStart('\', '/')
            if (-not (Test-Path -LiteralPath (Join-Path -Path $sourcePath -ChildPath $relativePath)) -and
                (Test-Path -LiteralPath $installedItem.FullName))
            {
                try
                {
                    Remove-Item -LiteralPath $installedItem.FullName -Recurse -Force -ErrorAction Stop
                }
                catch
                {
                    Write-Verbose -Message $_
                }
            }
        }

        Copy-Item -Path (Join-Path -Path $sourcePath -ChildPath '*') `
            -Destination $defaultPath -Recurse -Force

        Import-Module -Name (Join-Path -Path $defaultPath -ChildPath 'Microsoft365DSC.psd1') -Force | Out-Null
        $oldModule = Get-Module 'Microsoft365DSC' | Where-Object -Property ModuleBase -EQ $currentVersionPath
        if ($null -ne $oldModule)
        {
            Remove-Module -ModuleInfo $oldModule -Force | Out-Null
        }
        if (Test-Path $currentVersionPath)
        {
            try
            {
                Remove-Item $currentVersionPath -Recurse -Confirm:$false -Force `
                    -ErrorAction Stop
            }
            catch
            {
                Write-Verbose -Message $_
            }
        }
        Write-Host 'Done' -ForegroundColor Green
        #endregion

        # Installs the dependencies of the installed Dev branch
        Update-M365DSCDependencies -Scope $Scope -ErrorAction Stop
    }
    catch
    {
        New-M365DSCLogEntry -Message 'Error installing Dev Branch:' `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source)
        Write-Error $_
    }
    finally
    {
        Remove-Item -LiteralPath $downloadPath -Recurse -Force -ErrorAction SilentlyContinue
    }
}

Export-ModuleMember -Function @(
    'Confirm-M365DSCDependencies',
    'Confirm-M365DSCLoadedModule',
    'Confirm-M365DSCModuleDependency',
    'Get-M365DSCModuleConfiguration',
    'Get-M365DSCRequiredModules',
    'Get-M365DSCResourceSetting',
    'Get-M365DSCResourceSettings',
    'Import-M365DSCDependencyModule',
    'Confirm-M365DSCWorkloadModule',
    'Initialize-M365DSCIdentityClient',
    'Set-M365DSCVerboseScope',
    'Set-M365DSCModuleConfiguration',
    'Set-M365DSCRequiredModulesLoaded',
    'Test-IsM365DSCRequiredModulesLoaded',
    'Test-M365DSCDependenciesForNewVersions',
    'Test-M365DSCModuleValidity',
    'Uninstall-M365DSCOutdatedDependencies',
    'Update-M365DSCDependencies',
    'Update-M365DSCModule',
    'Install-M365DSCDevBranch'
)
