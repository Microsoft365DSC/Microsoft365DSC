# The endpoint's own idle timeout is two hours, and it allows 25 concurrent shells per user.
$script:M365DSCSessionIdleTimeoutMilliseconds = 600000
$script:M365DSCModuleManifestPath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Microsoft365DSC.psd1'
$script:PSCoreSession = $null
$script:PSCoreSessionInitialized = $false
$script:RelayCollectionCacheConnection = $null
$script:RelayCollectionCacheExpiry = [System.DateTime]::MinValue

<#
.SYNOPSIS
    Invokes a method on a class-based DSC resource in a PowerShell 7 session.

.DESCRIPTION
    Marshals by class name plus method name plus the bound-parameter hashtable. Throws when the method
    fails in PowerShell 7.

.PARAMETER ClassName
    Specifies the name of the resource class, e.g. 'AADGroup'.

.PARAMETER MethodName
    Specifies the method to invoke. Must be passed as a literal by the caller:
    $MyInvocation.MyCommand.Name does not resolve to the enclosing method inside a class.

.PARAMETER Parameters
    Specifies the bound parameters, as returned by $this.GetBoundParameters().

.EXAMPLE
    Invoke-M365DSCClassResourceInPowerShellCore -ClassName 'AADGroup' -MethodName 'Get' -Parameters @{ DisplayName = 'Value' }

.FUNCTIONALITY
    Internal

.OUTPUTS
    Result of the invoked method. A Get returns a hashtable, not a resource instance.
#>
function Invoke-M365DSCClassResourceInPowerShellCore
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', 'ClassName', Justification = 'Using statement not detected')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', 'MethodName', Justification = 'Using statement not detected')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', 'Parameters', Justification = 'Using statement not detected')]
    param (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ClassName,

        [Parameter(Mandatory = $true)]
        [ValidateSet('Get', 'Set', 'Test', 'Export')]
        [System.String]
        $MethodName,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Parameters
    )

    if (-not (Test-M365DSCPowerShellSession -Session $script:PSCoreSession))
    {
        $script:PSCoreSessionInitialized = $false
        Initialize-PowerShellCoreSession
    }

    $partialExportFileName = $Global:PartialExportFileName

    $verbosePreferenceValue = $VerbosePreference
    $output = Invoke-Command -Session $Script:PSCoreSession -ErrorVariable sessionErrors -ScriptBlock {
        $Global:VerbosePreference = $using:verbosePreferenceValue
        $Global:PartialExportFileName = $using:partialExportFileName

        # Invoke-Command turns a terminating error of the method into a non-terminating one in the caller.
        try
        {
            Update-M365DSCRelayCollectionCache -MethodName $using:MethodName -Parameters $using:Parameters
            Invoke-M365DSCResourceMethod -ResourceName $using:ClassName `
                -MethodName $using:MethodName `
                -Parameters $using:Parameters
        }
        catch
        {
            [PSCustomObject]@{
                M365DSCRelayError = $_.Exception.Message
            }
        }

        [PSCustomObject]@{
            M365DSCRelayCompleted = $true
        }
    }

    $completed = @($output | Where-Object -FilterScript { $null -ne $_ -and $null -ne $_.PSObject.Properties['M365DSCRelayCompleted'] })
    if ($completed.Count -eq 0)
    {
        throw "The PowerShell 7 session ended before {$MethodName} of {$ClassName} was completed. $($sessionErrors -join ' ')"
    }
    $output = $output | Where-Object -FilterScript { $null -eq $_ -or $null -eq $_.PSObject.Properties['M365DSCRelayCompleted'] }

    $relayError = @($output | Where-Object -FilterScript {
        $null -ne $_ -and $null -ne $_.PSObject.Properties['M365DSCRelayError']
    })
    if ($relayError.Count -gt 0)
    {
        throw $relayError[-1].M365DSCRelayError
    }
    if ($MethodName -eq 'Test' -and $null -eq $output)
    {
        throw "The PowerShell 7 session did not return a result for {Test} of {$ClassName}."
    }

    return $output
}

<#
.SYNOPSIS
    Prepares the collection cache of the relay session for the next method call.

.DESCRIPTION
    Get and Test calls with the same connection share the cached collections for up to one minute.
    Every other method clears the cache and reads live data.

.PARAMETER MethodName
    Specifies the resource method that runs next.

.PARAMETER Parameters
    Specifies the bound parameters of the resource.

.EXAMPLE
    Update-M365DSCRelayCollectionCache -MethodName 'Test' -Parameters $parameters

.FUNCTIONALITY
    Internal

.OUTPUTS
    None
#>
function Update-M365DSCRelayCollectionCache
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $MethodName,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Parameters
    )

    $connection = @($Parameters.TenantId, $Parameters.ApplicationId, $Parameters.Credential.UserName) -join '|'
    $isReadOnlyMethod = $MethodName -in @('Get', 'Test')
    $isCacheValid = $connection -eq $script:RelayCollectionCacheConnection -and
        $script:RelayCollectionCacheExpiry -gt [System.DateTime]::UtcNow

    if ($isReadOnlyMethod -and $isCacheValid)
    {
        return
    }

    Initialize-M365DSCDllLoader -ErrorAction Stop
    [Microsoft365DSC.Cache.ExportCollectionCache]::Reset()
    $script:RelayCollectionCacheExpiry = [System.DateTime]::MinValue
    if ($isReadOnlyMethod)
    {
        [Microsoft365DSC.Cache.ExportCollectionCache]::Enable()
        $script:RelayCollectionCacheConnection = $connection
        $script:RelayCollectionCacheExpiry = [System.DateTime]::UtcNow.AddMinutes(1)
    }
}

<#
.SYNOPSIS
    Indicates whether a cached remote session is still usable.

.DESCRIPTION
    A session from an earlier run, or one whose idle timeout expired, is still held in the script
    scope but can no longer run anything.

.PARAMETER Session
    Specifies the session to check.

.EXAMPLE
    Test-M365DSCPowerShellSession -Session $script:PSCoreSession

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCPowerShellSession
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter()]
        [AllowNull()]
        [System.Management.Automation.Runspaces.PSSession]
        $Session
    )

    return ($null -ne $Session -and $Session.State -eq 'Opened')
}

<#
.SYNOPSIS
    Closes a cached remote session and clears the reference to it.

.DESCRIPTION
    Closing the session terminates the wsmprovhost process behind it. Left open, it survives until
    the endpoint's idle timeout expires and the per-user shell limit is reached.

.PARAMETER Session
    Specifies the session to close. Nothing happens when it is null.

.EXAMPLE
    Remove-M365DSCPowerShellSession -Session $script:PSCoreSession

.FUNCTIONALITY
    Internal

.OUTPUTS
    None
#>
function Remove-M365DSCPowerShellSession
{
    [CmdletBinding(SupportsShouldProcess)]
    param
    (
        [Parameter()]
        [AllowNull()]
        [System.Management.Automation.Runspaces.PSSession]
        $Session
    )

    if ($null -eq $Session)
    {
        return
    }

    if ($PSCmdlet.ShouldProcess($Session.Name, 'Remove-PSSession'))
    {
        try
        {
            Remove-PSSession -Session $Session -ErrorAction Stop
        }
        catch
        {
            Write-Verbose -Message "Could not close the remote session: $($_.Exception.Message)"
        }
    }
}

<#
.SYNOPSIS
    Closes every remote session this module opened.

.DESCRIPTION
    Called when the module is removed.

.EXAMPLE
    Close-M365DSCPowerShellSessions

.FUNCTIONALITY
    Internal

.OUTPUTS
    None
#>
function Close-M365DSCPowerShellSessions
{
    [CmdletBinding(SupportsShouldProcess)]
    param ()

    Remove-M365DSCPowerShellSession -Session $script:PSCoreSession
    $script:PSCoreSession = $null
    $script:PSCoreSessionInitialized = $false
}

<#
.SYNOPSIS
    Writes a warning when several versions of Microsoft365DSC are installed side by side.

.DESCRIPTION
    The Local Configuration Manager reads every installed version for each resource type of a
    configuration before the first resource runs.

.PARAMETER ModuleManifestPath
    Specifies the manifest of the loaded version.

.EXAMPLE
    Write-M365DSCInstalledVersionWarning -ModuleManifestPath $script:M365DSCModuleManifestPath

.FUNCTIONALITY
    Private
#>
function Write-M365DSCInstalledVersionWarning
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ModuleManifestPath
    )

    $moduleFolder = Split-Path -Path (Split-Path -Path $ModuleManifestPath -Parent) -Parent
    $manifests = @(Get-Item -Path (Join-Path -Path $moduleFolder -ChildPath '*/Microsoft365DSC.psd1') -ErrorAction SilentlyContinue)
    if ($manifests.Count -gt 1)
    {
        Write-Warning -Message "$($manifests.Count) versions of Microsoft365DSC are installed in '$moduleFolder'. Run Uninstall-M365DSCOutdatedDependencies to remove the outdated versions."
    }
}

<#
.DESCRIPTION
    Initializes a PowerShell Core session for use with Invoke-M365DSCClassResourceInPowerShellCore.

.FUNCTIONALITY
    Private

.EXAMPLE
    Initialize-PowerShellCoreSession
#>
function Initialize-PowerShellCoreSession
{
    [CmdletBinding()]
    param ()

    if ($script:PSCoreSessionInitialized -and (Test-M365DSCPowerShellSession -Session $script:PSCoreSession))
    {
        return
    }

    Remove-M365DSCPowerShellSession -Session $script:PSCoreSession
    $script:PSCoreSession = $null

    if ($PSEdition -eq 'Core' -and -not $IsWindows)
    {
        throw "The function 'Initialize-PowerShellCoreSession' is only supported on Windows."
    }

    if (-not (Test-M365DSCCurrentUserIsAdministrator))
    {
        throw "The function 'Initialize-PowerShellCoreSession' requires administrative privileges. Either run the current session with administrative privileges or run the command directly in PowerShell Core."
    }

    Write-M365DSCInstalledVersionWarning -ModuleManifestPath $script:M365DSCModuleManifestPath

    try
    {
        $script:PSCoreSession = New-PSSession -ComputerName localhost -ConfigurationName PowerShell.7 -EnableNetworkAccess `
            -SessionOption (New-PSSessionOption -IdleTimeout $script:M365DSCSessionIdleTimeoutMilliseconds) -ErrorAction Stop
        Invoke-Command -Session $script:PSCoreSession -ArgumentList $script:M365DSCModuleManifestPath -ErrorAction Stop -ScriptBlock {
            param ($ModuleManifestPath)

            # Workaround for https://github.com/PowerShell/PowerShell-Native/issues/114
            # A PowerShell update keeps the old plugin of an endpoint that is already registered
            $pipelinesPath = Join-Path -Path $PSHOME -ChildPath 'System.IO.Pipelines.dll'
            $pipelinesLoaded = [System.AppDomain]::CurrentDomain.GetAssemblies() | Where-Object -FilterScript { $_.GetName().Name -eq 'System.IO.Pipelines' }
            if ($null -eq $pipelinesLoaded -and (Test-Path -Path $pipelinesPath))
            {
                $null = [System.Runtime.Loader.AssemblyLoadContext]::Default.LoadFromAssemblyPath($pipelinesPath)
            }

            # MicrosoftPlaces needs the location of an entry assembly, which a remote session does not have
            [System.Reflection.Assembly]::SetEntryAssembly([System.Management.Automation.PSObject].Assembly)

            $previousVerbosePreference = $global:VerbosePreference
            $global:VerbosePreference = 'SilentlyContinue'
            try
            {
                Import-Module -Name $ModuleManifestPath -Function '*' -Alias @() -Cmdlet @() -Variable @() -DisableNameChecking -SkipEditionCheck -ErrorAction Stop
            }
            finally
            {
                $global:VerbosePreference = $previousVerbosePreference
            }
        }
        $script:PSCoreSessionInitialized = $true
    }
    catch [System.Management.Automation.Remoting.PSRemotingTransportException]
    {
        Close-M365DSCPowerShellSessions
        throw "The function 'Initialize-PowerShellCoreSession' requires PowerShell Core to be installed and WinRM to be configured. Please install PowerShell Core and run 'Enable-PSRemoting -Force -SkipNetworkProfileCheck'."
    }
    catch
    {
        Close-M365DSCPowerShellSessions
        throw
    }
}

Export-ModuleMember -Function @(
    'Close-M365DSCPowerShellSessions',
    'Initialize-PowerShellCoreSession',
    'Invoke-M365DSCClassResourceInPowerShellCore',
    'Update-M365DSCRelayCollectionCache'
)

$ExecutionContext.SessionState.Module.OnRemove = {
    Close-M365DSCPowerShellSessions
}
