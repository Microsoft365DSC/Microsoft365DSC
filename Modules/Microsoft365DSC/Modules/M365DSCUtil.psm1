#region Session Objects
$Global:SessionSecurityCompliance = $null
#endregion

#region Push Notifications
$Global:M365DSCPushNotificationsURI = $null
$Global:M365DSCPushNotificationsHeaders = $null
$Global:M365DSCPushNotificationsBody = $null
#endregion

$Script:M365DSCWorkloads = @('AAD', 'ADO', 'AZURE', 'COMMERCE', 'DEFENDER', 'EXO', 'FABRIC', 'INTUNE', 'O365', 'OD', 'PLACES', 'PLANNER', 'PP', 'SC', 'SENTINEL', 'SH', 'SPO', 'TEAMS', 'VIVA')
$Script:M365DSCMgxBatchCommand = $null
$Script:M365DSCMgxBatchCommandResolved = $false

<#
.Description
The Get-TemporaryPath function will return the temporary
path specific to the OS. It will return $env:TEMP when run
on Windows OS, '/tmp' when run in Linux and $env:TMPDIR when
run on MacOS.

.Example
Get-TemporaryPath

Get the temporary path (which will differ between operating system).

.Functionality
Internal,Hidden
#>
function Get-TemporaryPath
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param ()

    $temporaryPath = $null

    switch ($true)
    {
        (-not (Test-Path -Path variable:IsWindows) -or ((Get-Variable -Name 'IsWindows' -ValueOnly -ErrorAction SilentlyContinue) -eq $true))
        {
            # Windows PowerShell or PowerShell 6+
            $temporaryPath = (Get-Item -Path env:TEMP).Value
            break
        }

        ((Get-Variable -Name 'IsMacOs' -ValueOnly -ErrorAction SilentlyContinue) -eq $true)
        {
            $temporaryPath = (Get-Item -Path env:TMPDIR).Value
            break
        }

        ((Get-Variable -Name 'IsLinux' -ValueOnly -ErrorAction SilentlyContinue) -eq $true)
        {
            $temporaryPath = '/tmp'
            break
        }

        default
        {
            throw 'Cannot set the temporary path. Unknown operating system.'
        }
    }

    return $temporaryPath
}

$env:TEMP = Get-TemporaryPath

<#
.SYNOPSIS
    Retrieves a Microsoft Teams team by display name.

.DESCRIPTION
    Queries Teams for a team matching the provided display name.
    Optionally retries to account for eventual consistency and returns null when the team cannot be resolved.

.PARAMETER TeamName
    Specifies the URL-encoded display name of the team to resolve.

.PARAMETER RetryCount
    Specifies how many additional lookups to make, 5 seconds apart, when the team is not found. Defaults to 0.

.FUNCTIONALITY
    Internal

.OUTPUTS
    Hashtable
#>
function Get-TeamByName
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $TeamName,

        [Parameter()]
        [ValidateRange(0, [System.Int32]::MaxValue)]
        [System.Int32]
        $RetryCount = 0
    )

    try
    {
        $displayName = [System.Net.WebUtility]::UrlDecode($TeamName)
        $team = $null
        for ($i = 0; $i -le $RetryCount; $i++)
        {
            $team = Get-Team -DisplayName $displayName | Where-Object -Property DisplayName -EQ $displayName
            if ($null -ne $team)
            {
                break
            }
            if ($i -lt $RetryCount)
            {
                Start-Sleep -Seconds 5
            }
        }

        if ($null -eq $team)
        {
            Write-Verbose -Message "Team with Name {$displayName} doesn't exist in tenant"
            return $null
        }

        if (@($team).Count -gt 1)
        {
            Write-Warning -Message "More than one Team with name {$displayName} was found. This could prevent your configuration from compiling properly."
        }
        return $team
    }
    catch
    {
        New-M365DSCLogEntry -Message "Error resolving team {$([System.Net.WebUtility]::UrlDecode($TeamName))}:" `
            -Exception $_ `
            -Source $($MyInvocation.MyCommand.Source)
        throw
    }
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
    Tests whether an imported cmdlet is available in the current session.

.DESCRIPTION
    Checks command discovery for a cmdlet name and returns a boolean result.

.PARAMETER CmdletName
    Specifies the cmdlet name to look up.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Boolean
#>
function Confirm-ImportedCmdletIsAvailable
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $CmdletName
    )

    try
    {
        $CmdletIsAvailable = (Get-Command -Name $CmdletName -ErrorAction SilentlyContinue)
        if ($CmdletIsAvailable)
        {
            return $true
        }
        else
        {
            return $false
        }
    }
    catch
    {
        return $false
    }
}

<#
.SYNOPSIS
    Normalizes an enumerable property value into a typed array.

.DESCRIPTION
    Creates an array of the requested element type from the provided property value.
    Used to ensure stable array typing in generated and compared values.

.PARAMETER PropertyValue
    Specifies the input value to convert to an array.

.PARAMETER ElementType
    Specifies the element type to use for the output array.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Array
#>
function Get-M365DSCArrayFromProperty
{
    [CmdletBinding()]
    [OutputType([System.Array])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowNull()]
        [System.Object]
        $PropertyValue,

        [Parameter(Mandatory = $false)]
        [System.Type]
        $ElementType = [System.Object]
    )

    $items = @()
    if (-not [System.String]::IsNullOrEmpty($PropertyValue))
    {
        foreach ($item in $PropertyValue)
        {
            $items += $item
        }
    }

    $array = [System.Management.Automation.LanguagePrimitives]::ConvertTo($items, $ElementType.MakeArrayType())
    ,$array
}

<#
.SYNOPSIS
    Replaces location parameters with the parameters that add and remove the differences.

.DESCRIPTION
    The update cmdlets of Security and Compliance do not accept a full list of locations. The function removes each
    location from the parameters and adds Add<Location> and Remove<Location> for the values that differ.

.PARAMETER Parameters
    Specifies the parameters of the update cmdlet. The function changes this hashtable.

.PARAMETER CurrentValues
    Specifies the current values of the policy.

.PARAMETER DesiredValues
    Specifies the resource instance with the desired values.

.PARAMETER LocationNames
    Specifies the names of the location properties.

.EXAMPLE
    PS> Update-M365DSCLocationParameter -Parameters $parameters -CurrentValues $currentPolicy -DesiredValues $this -LocationNames @('ExchangeLocation')

.FUNCTIONALITY
    Internal
#>
function Update-M365DSCLocationParameter
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Parameters,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $CurrentValues,

        [Parameter(Mandatory = $true)]
        [System.Object]
        $DesiredValues,

        [Parameter(Mandatory = $true)]
        [System.String[]]
        $LocationNames
    )

    foreach ($locationName in $LocationNames)
    {
        $currentLocations = $CurrentValues.$locationName
        $desiredLocations = $DesiredValues.$locationName
        if ($null -eq $desiredLocations)
        {
            $Parameters.Remove($locationName)
            continue
        }

        $locationsToRemove = $currentLocations | Where-Object -FilterScript { $desiredLocations -notcontains $_ }
        if ($null -ne $locationsToRemove)
        {
            Write-Verbose -Message "Adding the Remove$locationName property."
            $Parameters.Add("Remove$locationName", $locationsToRemove)
        }

        $locationsToAdd = $desiredLocations | Where-Object -FilterScript { $currentLocations -notcontains $_ }
        if ($null -ne $locationsToAdd)
        {
            Write-Verbose -Message "Adding the Add$locationName property."
            $Parameters.Add("Add$locationName", $locationsToAdd)
        }

        $Parameters.Remove($locationName)
    }
}

<#
.SYNOPSIS
    Tests whether the current Windows identity is a local administrator.

.DESCRIPTION
    Returns $false on platforms other than Windows.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCCurrentUserIsAdministrator
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param()

    if ($PSEdition -eq 'Core' -and -not $IsWindows)
    {
        return $false
    }

    $principal = [System.Security.Principal.WindowsPrincipal] [System.Security.Principal.WindowsIdentity]::GetCurrent()
    return $principal.IsInRole([System.Security.Principal.WindowsBuiltInRole]::Administrator)
}

<#
.SYNOPSIS
    Maps a localized LCM state detail to the operation it describes.

.DESCRIPTION
    Returns ConsistencyCheck, ManualTestDSCConfiguration or Initial for the known LCMStateDetail
    values of the Local Configuration Manager, and $null for any other value.

.PARAMETER LCMStateDetail
    Specifies the LCMStateDetail value returned by Get-DscLocalConfigurationManager.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function ConvertTo-M365DSCLCMStateName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [System.String]
        $LCMStateDetail
    )

    $stateMap = @{
        'LCM is performing a consistency check.'             = 'ConsistencyCheck'
        'LCM exécute une vérification de cohérence.'         = 'ConsistencyCheck'
        'LCM führt gerade eine Konsistenzüberprüfung durch.' = 'ConsistencyCheck'
        'LCM is testing node against the configuration.'     = 'ManualTestDSCConfiguration'
        'LCM is applying a new configuration.'               = 'Initial'
        'LCM applique une nouvelle configuration.'           = 'Initial'
    }

    if (-not [System.String]::IsNullOrEmpty($LCMStateDetail) -and $stateMap.ContainsKey($LCMStateDetail))
    {
        return $stateMap[$LCMStateDetail]
    }

    return $null
}

<#
.SYNOPSIS
    Returns the current LCM state used in drift event payloads.

.DESCRIPTION
    Queries the Local Configuration Manager on every call and maps its localized LCMStateDetail
    to ConsistencyCheck, ManualTestDSCConfiguration or Initial. Returns Unauthorized when the
    current user is not an administrator and $null on non-Windows platforms or on failure.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function Get-M365DSCLCMState
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param()

    if ($PSEdition -eq 'Core' -and -not $IsWindows)
    {
        return $null
    }

    try
    {
        if (-not (Test-M365DSCCurrentUserIsAdministrator))
        {
            return 'Unauthorized'
        }

        $lcmInfo = Get-DscLocalConfigurationManager -ErrorAction Stop
        $stateName = ConvertTo-M365DSCLCMStateName -LCMStateDetail $lcmInfo.LCMStateDetail
        if ($null -ne $stateName)
        {
            return $stateName
        }
    }
    catch
    {
        Write-Verbose -Message $_.Exception
    }

    return $null
}

<#
.SYNOPSIS
    Escapes a value for use as XML element text or attribute value.

.PARAMETER Value
    Specifies the value to escape.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function ConvertTo-M365DSCXmlEscapedString
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Position = 0)]
        [AllowNull()]
        [System.Object]
        $Value
    )

    # Characters that XML 1.0 does not allow, including surrogates without their other half
    # Examples are control characters, vertical tabs, and other non-printable characters.
    $invalidCharacters = '[\x00-\x08\x0B\x0C\x0E-\x1F\uFFFE\uFFFF]|[\uD800-\uDBFF](?![\uDC00-\uDFFF])|(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]'
    return [System.Security.SecurityElement]::Escape([System.String]$Value -replace $invalidCharacters)
}

<#
.SYNOPSIS
    Compares desired and current parameter values for drift.

.DESCRIPTION
    Performs drift evaluation between desired and current values, records drift details, emits telemetry, and can write event log entries for drift and non-drift states.

.PARAMETER CurrentValues
    Specifies the current values retrieved from the tenant.

.PARAMETER DesiredValues
    Specifies the desired values to compare against.

.PARAMETER ValuesToCheck
    Specifies the property names that should be compared.

.PARAMETER Source
    Specifies the resource/source name used for logging and telemetry.

.PARAMETER IncludedDrifts
    Specifies precomputed drift details to include in comparison output.

.PARAMETER NoEventMessage
    Indicates that event log messages should not be written.

.PARAMETER NoDriftReset
    Indicates that global drift collections should not be reset before comparison.

.PARAMETER ExcludedProperties
    Specifies property names to skip during comparison.

.FUNCTIONALITY
    Public

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCParameterState
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true, Position = 1)]
        [System.Collections.Hashtable]
        $CurrentValues,

        [Parameter(Mandatory = $true, Position = 2)]
        [System.Object]
        $DesiredValues,

        [Parameter(Position = 3)]
        [System.Array]
        $ValuesToCheck,

        [Parameter(Position = 4)]
        [System.String]
        $Source = 'Generic',

        [Parameter(Position = 5)]
        [System.Collections.Hashtable]
        $IncludedDrifts,

        [Parameter(Position = 6)]
        [switch]
        $NoEventMessage,

        [Parameter(Position = 7)]
        [switch]
        $NoDriftReset,

        [Parameter(Position = 8)]
        [System.String[]]
        $ExcludedProperties
    )

    $startTime = [System.DateTime]::Now
    if ($null -eq $Global:AllDrifts -or -not $NoDriftReset)
    {
        $Global:AllDrifts = @{
            DriftInfo     = @()
            CurrentValues = @{}
            DesiredValues = @{}
        }
        $Global:PotentialDrifts = @()
    }

    $returnValue = $true
    $TenantName = Get-M365DSCTenantNameFromParameterSet -ParameterSet $DesiredValues

    #region Telemetry
    if (Test-IsM365DSCTelemetryEnabled)
    {
        $dataEvaluation = [System.Collections.Generic.Dictionary[[System.String], [System.Object]]]::new()
        $dataEvaluation.Add('Resource', "$Source")
        $dataEvaluation.Add('Method', 'Test-TargetResource')
        $dataEvaluation.Add('Tenant', $TenantName)

        $ConnectionMode = Get-M365DSCAuthenticationMode $DesiredValues
        $dataEvaluation.Add('ConnectionMode', $ConnectionMode)
        $dataEvaluation.Add('Parameters', $ValuesToCheck -join "`r`n")
        $dataEvaluation.Add('ParametersCount', $ValuesToCheck.Length)
        Add-M365DSCTelemetryEvent -Type 'DriftEvaluation' -Data $dataEvaluation
    }

    Initialize-M365DSCDllLoader -ErrorAction Stop
    $compareResult = [Microsoft365DSC.Compare.SimpleObjectComparer]::Compare($CurrentValues, $DesiredValues, $ValuesToCheck, $IncludedDrifts, $NoEventMessage, $NoDriftReset, $ExcludedProperties)
    $driftedParameters = $compareResult.DriftedParameters
    $driftObject = $compareResult.DriftObject
    $returnValue = $compareResult.TestResult

    $includeNonDriftsInformation = $false
    try
    {
        $includeNonDriftsInformation = [System.Environment]::GetEnvironmentVariable('M365DSCEventLogIncludeNonDrifted', `
                [System.EnvironmentVariableTarget]::Machine)
    }
    catch
    {
        Write-Verbose -Message $_
    }

    $maskedCurrentValues = Set-M365DSCAuthenticationParameterMask -BoundParameters $CurrentValues.Clone()
    $maskedDesiredValues = Set-M365DSCAuthenticationParameterMask -BoundParameters ([System.Collections.Hashtable]$DesiredValues).Clone()

    if ($returnValue -eq $false -or $DriftedParameters.Keys.Length -gt 0)
    {
        $EventMessage = [System.Text.StringBuilder]::new()
        $EventMessage.Append("<M365DSCEvent>`r`n") | Out-Null
        Write-Verbose -Message "Found Tenant Name: $TenantName"

        $LCMState = Get-M365DSCLCMState
        $EventMessage.Append("    <ConfigurationDrift Source=`"$(ConvertTo-M365DSCXmlEscapedString -Value $Source)`" TenantId=`"$(ConvertTo-M365DSCXmlEscapedString -Value $TenantName)`"") | Out-Null
        if (-not [System.String]::IsNullOrEmpty($LCMState))
        {
            $EventMessage.Append(" LCMState=`"" + $LCMState + "`"") | Out-Null
        }
        $EventMessage.Append(">`r`n") | Out-Null
        $EventMessage.Append("        <ParametersNotInDesiredState>`r`n") | Out-Null

        $DriftObject.Add('Tenant', $TenantName)
        $DriftObject.Add('Resource', $source.Split('_')[1])

        #endregion
        $telemetryDriftedParameters = ''
        foreach ($key in $DriftedParameters.Keys)
        {
            Write-Verbose -Message "Detected Drifted Parameter [$Source]$key"
            $telemetryDriftedParameters += $key + "`r`n"
            $driftText = $DriftedParameters.$key
            if ([Microsoft365DSC.Utilities.Utilities]::IsSecretProperty($key))
            {
                $driftText = '<CurrentValue>***</CurrentValue><DesiredValue>***</DesiredValue>'
            }
            $EventMessage.Append("            <Param Name=`"$(ConvertTo-M365DSCXmlEscapedString -Value $key)`">" + (ConvertTo-M365DSCXmlEscapedString -Value $driftText) + "</Param>`r`n") | Out-Null
        }

        if (Test-IsM365DSCTelemetryEnabled)
        {
            $driftedData = [System.Collections.Generic.Dictionary[[System.String], [System.Object]]]::new()
            $driftedData.Add('Resource', $source.Split('_')[1])
            $driftedData.Add('Tenant', $TenantName)

            # If custom App Insights is specified, allow for the current and desired values to be captured;
            # ISSUE #1222
            if ($null -ne $env:M365DSCTelemetryInstrumentationKey -and `
                    $env:M365DSCTelemetryInstrumentationKey -ne 'bc5aa204-0b1e-4499-a955-d6a639bdb4fa' -and `
                    $env:M365DSCTelemetryInstrumentationKey -ne 'e670af5d-fd30-4407-a796-8ad30491ea7a')
            {
                $driftedData.Add('CurrentValues', (Convert-M365DscHashtableToString -Hashtable $maskedCurrentValues))
                $driftedData.Add('DesiredValues', (Convert-M365DscHashtableToString -Hashtable $maskedDesiredValues))
            }
            $driftedData.Add('Parameters', $telemetryDriftedParameters)
            Add-M365DSCTelemetryEvent -Type 'DriftInfo' -Data $driftedData
        }
        $EventMessage.Append("        </ParametersNotInDesiredState>`r`n") | Out-Null
        $EventMessage.Append("    </ConfigurationDrift>`r`n") | Out-Null
        $EventMessage.Append("    <DesiredValues>`r`n") | Out-Null
        foreach ($Key in $DesiredValues.Keys)
        {
            $Value = $DesiredValues.$Key
            if ([System.String]::IsNullOrEmpty($Value))
            {
                $Value = "`$null"
            }
            $eventValue = Convert-M365DSCDriftValueToString -Value $maskedDesiredValues.$Key
            if ([System.String]::IsNullOrEmpty($eventValue))
            {
                $eventValue = "`$null"
            }
            $EventMessage.Append("        <Param Name=`"$(ConvertTo-M365DSCXmlEscapedString -Value $key)`">$(ConvertTo-M365DSCXmlEscapedString -Value $eventValue)</Param>`r`n") | Out-Null
            $DriftObject.DesiredValues.Add($key, $value)
        }
        $EventMessage.Append("    </DesiredValues>`r`n") | Out-Null
        $EventMessage.Append("    <CurrentValues>`r`n") | Out-Null
        foreach ($Key in $CurrentValues.Keys)
        {
            $Value = $CurrentValues.$Key
            if ([System.String]::IsNullOrEmpty($Value))
            {
                $Value = "`$null"
            }
            $eventValue = Convert-M365DSCDriftValueToString -Value $maskedCurrentValues.$Key
            if ([System.String]::IsNullOrEmpty($eventValue))
            {
                $eventValue = "`$null"
            }
            $EventMessage.Append("        <Param Name=`"$(ConvertTo-M365DSCXmlEscapedString -Value $key)`">$(ConvertTo-M365DSCXmlEscapedString -Value $eventValue)</Param>`r`n") | Out-Null
            $DriftObject.CurrentValues.Add($key, $value)
        }
        $EventMessage.Append("    </CurrentValues>`r`n") | Out-Null
        $EventMessage.Append('</M365DSCEvent>') | Out-Null
        foreach ($drift in $DriftObject.DriftInfo)
        {
            $Global:AllDrifts.DriftInfo += @{
                PropertyName = $drift.PropertyName
                CurrentValue = $drift.CurrentValue
                DesiredValue = $drift.DesiredValue
            }
        }
        if (-not $NoEventMessage)
        {
            Add-M365DSCEvent -Message $EventMessage.ToString() -EventType 'Drift' -EntryType 'Warning' `
                -EventID 1 -Source $Source
        }
        $Global:CCMCurrentDriftInfo = $DriftObject
    }
    elseif ($includeNonDriftsInformation -eq $true)
    {
        # Include details about non-drifted resources.
        $EventMessage = [System.Text.StringBuilder]::new()
        $EventMessage.Append("<M365DSCEvent>`r`n") | Out-Null
        $EventMessage.Append("    <ConfigurationDrift Source=`"$(ConvertTo-M365DSCXmlEscapedString -Value $Source)`" />`r`n") | Out-Null
        $EventMessage.Append("    <DesiredValues>`r`n") | Out-Null
        foreach ($Key in $maskedDesiredValues.Keys)
        {
            $Value = Convert-M365DSCDriftValueToString -Value $maskedDesiredValues.$Key
            if ([System.String]::IsNullOrEmpty($Value))
            {
                $Value = "`$null"
            }
            $EventMessage.Append("        <Param Name=`"$(ConvertTo-M365DSCXmlEscapedString -Value $key)`">$(ConvertTo-M365DSCXmlEscapedString -Value $Value)</Param>`r`n") | Out-Null
        }
        $EventMessage.Append("    </DesiredValues>`r`n") | Out-Null
        $EventMessage.Append('</M365DSCEvent>') | Out-Null
        Add-M365DSCEvent -Message $EventMessage.ToString() -EventType 'NonDrift' -EntryType 'Information' `
            -EventID 2 -Source $Source
    }

    if (Test-IsM365DSCTelemetryEnabled)
    {
        $timeTaken = [System.DateTime]::Now.Subtract($startTime).TotalMilliseconds
        $data = [System.Collections.Generic.Dictionary[[System.String], [System.Object]]]::new()
        $data.Add('Resource', $Source)
        $data.Add('Method', 'Test-M365DSCParameterState')
        $data.Add('TimeTakenMilliseconds', $timeTaken)
        $data.Add('Tenant', $TenantName)
        $data.Add('ParametersCount', $ValuesToCheck.Count)

        Add-M365DSCTelemetryEvent -Type 'ResourceTesting' `
            -Data $data
    }
    return $returnValue
}

<#
.SYNOPSIS
    Executes standardized target resource testing for a DSC resource.

.DESCRIPTION
    Retrieves current resource state, compares it with desired values, and returns the test result.
    Optionally returns a detailed pass-through object and writes drift details to event logs.

.PARAMETER DesiredValues
    Specifies desired parameter values passed to the target resource.

.PARAMETER ResourceName
    Specifies the DSC resource name to test.

.PARAMETER ExcludedProperties
    Specifies property names to exclude from comparison.

.PARAMETER IncludedProperties
    Specifies the explicit property names to compare.

.PARAMETER CurrentValues
    Mandatory. Specifies the current state to compare against.

.PARAMETER PostProcessing
    Specifies an optional callback to transform compare inputs before evaluation.

.PARAMETER PostProcessingArgs
    Specifies arguments passed to the post-processing callback.

.PARAMETER CompareRules
    Specifies the declarative compare rules applied before the post-processing callback.

.PARAMETER PassThru
    Indicates that a detailed result object should be returned instead of only a boolean.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Boolean
    System.Collections.Hashtable
#>
function Test-M365DSCTargetResource
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    [OutputType([System.Collections.Hashtable], ParameterSetName = 'PassThru')]
    param(
        [Parameter()]
        $DesiredValues,

        [Parameter()]
        [System.String]
        $ResourceName,

        [Parameter()]
        [System.String[]]
        $ExcludedProperties,

        [Parameter()]
        [System.String[]]
        $IncludedProperties,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $CurrentValues,

        [Parameter()]
        [System.Func[System.Collections.Hashtable, System.Collections.Hashtable, System.Collections.Hashtable, [System.Object[]], System.Tuple[System.Collections.Hashtable, System.Collections.Hashtable, System.Collections.Hashtable]]]
        $PostProcessing,

        [Parameter()]
        [System.Object[]]
        $PostProcessingArgs = @(),

        [Parameter()]
        [System.Object[]]
        $CompareRules,

        [Parameter(
            ParameterSetName = 'PassThru'
        )]
        [switch]
        $PassThru
    )

    $Global:AllDrifts = @{
        DriftInfo     = @()
        CurrentValues = @{}
        DesiredValues = @{}
    }
    $Global:PotentialDrifts = @()

    #Ensure the proper dependencies are installed in the current environment.
    Confirm-M365DSCDependencies
    Initialize-M365DSCDllLoader -ErrorAction Stop

    # Retrieve the primary keys of the given resource and remove them from the list of values to check.
    Initialize-M365DSCSchemaCache
    $resourceDefinition = [Microsoft365DSC.Cache.CacheManager]::FilterLoadedCimClassesByName("MSFT_$ResourceName")
    $resourceKeys = $resourceDefinition.Parameters | Where-Object -Property Option -EQ 'Key'

    $keyStrings = @()
    foreach ($resourceKey in $resourceKeys)
    {
        $keyName = $resourceKey.Name
        $keyStrings += "$keyName {$($DesiredValues.$keyName)}"
    }
    $finalString = $keyStrings -join ' and '

    Write-Verbose -Message "Testing configuration of the $ResourceName with $finalString"

    $testTargetResource = Compare-M365DSCResourceState -ResourceName $ResourceName `
        -DesiredValues $DesiredValues `
        -CurrentValues $CurrentValues `
        -ExcludedProperties $ExcludedProperties `
        -IncludedProperties $IncludedProperties `
        -PostProcessing $PostProcessing `
        -PostProcessingArgs $PostProcessingArgs `
        -CompareRules $CompareRules `
        -Verbose:$VerbosePreference

    if (-not $testTargetResource)
    {
        $TenantName = Get-M365DSCTenantNameFromParameterSet -ParameterSet $DesiredValues
        Write-M365DSCDriftsToEventLog -Drifts $Global:AllDrifts `
            -ResourceName $ResourceName `
            -TenantName $TenantName `
            -CurrentValues $CurrentValues `
            -DesiredValues $DesiredValues
    }

    Write-Verbose -Message "Test-M365DSCTargetResource returned $testTargetResource"

    if ($PassThru)
    {
        return @{
            ResourceName       = $ResourceName
            CurrentValues      = $CurrentValues
            DesiredValues      = $DesiredValues
            TestTargetResource = $testTargetResource
        }
    }

    return $testTargetResource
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
    No-op once the cache holds a schema. The cache lives in Microsoft365DSC.Cache.CacheManager, so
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

    Which classes are resources comes from the manifest's DscResourcesToExport: complex types carry
    the same MSFT_ prefix in the schema, so the name alone cannot tell them apart.

.PARAMETER ResourceName
    Limits the result to one resource, without the MSFT_ prefix. Returns nothing when unknown.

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
    Warns when the system code page is not UTF-8.

.DESCRIPTION
    Checks the ANSI code page of Windows and emits guidance when UTF-8 is not configured, because non-UTF8 sessions can cause Unicode issues in exported content. Does nothing on other platforms.

.EXAMPLE
    PS> Test-CodePage

.FUNCTIONALITY
    Private
#>
function Test-CodePage
{
    if ($PSEdition -eq 'Core' -and -not $IsWindows)
    {
        return
    }

    $codePage = $null
    try
    {
        $codePage = (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Nls\CodePage' -Name 'ACP' -ErrorAction Stop).ACP
    }
    catch
    {
        Write-Verbose -Message "Could not read the system code page: $($_.Exception.Message)"
        return
    }

    if ($codePage -ne '65001')
    {
        Write-Warning -Message 'The code page of the current session is not set to UTF-8. This may cause issues with Unicode characters.
         To change the code page to UTF-8, you have the following options:
         * Using the control panel: intl.cpl --> Administrative --> Change system locale --> Beta: Use Unicode UTF-8 for worldwide language support
         * Using PowerShell: Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Nls\CodePage" -Name "ACP" -Value 65001
         After that, you need to restart the PowerShell session.'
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

<#
.SYNOPSIS
    Retrieves package files from the SharePoint tenant app catalog.

.DESCRIPTION
    Connects to SharePoint Online, enumerates app catalog package files, and returns package metadata used by export and validation routines.

.PARAMETER Credential
    Specifies delegated credentials used for SharePoint connection.

.PARAMETER ApplicationId
    Specifies the application id used for app-based authentication.

.PARAMETER TenantId
    Specifies the tenant id or tenant domain used for authentication.

.PARAMETER CertificatePath
    Specifies the certificate path used for app-based authentication.

.PARAMETER CertificatePassword
    Specifies the certificate password used for app-based authentication.

.PARAMETER CertificateThumbprint
    Specifies the certificate thumbprint used for app-based authentication.

.PARAMETER ManagedIdentity
    Indicates that managed identity authentication should be used.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable[]
#>
function Get-AllSPOPackages
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential,

        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.String]
        $CertificatePath,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $CertificatePassword,

        [Parameter()]
        [System.String]
        $CertificateThumbprint,

        [Parameter()]
        [Switch]
        $ManagedIdentity
    )

    try
    {
        $null = New-M365DSCConnection -Workload 'PnP' `
            -InboundParameters $PSBoundParameters

        $tenantAppCatalogUrl = Get-PnPTenantAppCatalogUrl -ErrorAction Stop

        $null = New-M365DSCConnection -Workload 'PnP' `
            -InboundParameters $PSBoundParameters `
            -Url $tenantAppCatalogUrl

        $filesToDownload = @()
        $allFiles = @()
        if ($null -ne $tenantAppCatalogUrl)
        {
            try
            {
                [System.Array]$spfxFiles = @(Find-PnPFile -List 'AppCatalog' -Match '*.sppkg' -ErrorAction Stop)
                [System.Array]$appFiles = @(Find-PnPFile -List 'AppCatalog' -Match '*.app' -ErrorAction Stop)

                $allFiles = $spfxFiles + $appFiles

                foreach ($file in $allFiles)
                {
                    $filesToDownload += @{
                        Name  = $file.Name
                        Site  = $tenantAppCatalogUrl
                        Title = $file.Title
                    }
                }
            }
            catch
            {
                New-M365DSCLogEntry -Message $_.Exception.Message `
                    -Exception $_ `
                    -Source $($MyInvocation.MyCommand.Source) `
                    -TenantId $TenantId `
                    -Credential $Credential
            }
        }

        return $filesToDownload
    }
    catch
    {
        Write-Verbose -Message $_
    }

    return $null
}

<#
.SYNOPSIS
    Removes null or empty values from a hashtable.

.DESCRIPTION
    Scans a hashtable and removes keys whose values are null or empty strings.

.PARAMETER Hash
    Specifies the hashtable to clean.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable
#>
function Remove-NullEntriesFromHashtable
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.COllections.HashTable]
        $Hash
    )

    $keysToRemove = @()
    foreach ($key in $Hash.Keys)
    {
        if ([System.String]::IsNullOrEmpty($Hash.$key))
        {
            $keysToRemove += $key
        }
    }

    foreach ($key in $keysToRemove)
    {
        $Hash.Remove($key) | Out-Null
    }

    return $Hash
}

<#
.SYNOPSIS
    Compares a tenant export against a blueprint configuration.

.DESCRIPTION
    Downloads or opens a blueprint file, exports matching tenant resources, and generates a delta report showing drift between blueprint and tenant state.

.PARAMETER BluePrintUrl
    Specifies the blueprint URL or local path.

.PARAMETER OutputReportPath
    Specifies the output path of the generated report.

.PARAMETER Credentials
    Specifies delegated credentials used for authentication.

.PARAMETER ApplicationId
    Specifies the application id used for app-based authentication.

.PARAMETER TenantId
    Specifies the tenant id or tenant domain used for authentication.

.PARAMETER ApplicationSecret
    Specifies the application secret used for app-based authentication.

.PARAMETER CertificatePath
    Specifies the certificate path used for app-based authentication.

.PARAMETER CertificatePassword
    Specifies the certificate password used for app-based authentication.

.PARAMETER CertificateThumbprint
    Specifies the certificate thumbprint used for app-based authentication.

.PARAMETER ManagedIdentity
    Indicates that managed identity authentication should be used.

.PARAMETER AccessTokens
    Specifies access tokens used for authentication.

.PARAMETER HeaderFilePath
    Specifies a custom report header file path.

.PARAMETER Type
    Specifies the delta report output type.

.PARAMETER ExcludedProperties
    Specifies property names to exclude from comparison.

.PARAMETER ExcludedResources
    Specifies resource names to exclude from comparison.

.PARAMETER DriftOnly
    Indicates that only drifts should be included in the report. A resource of the blueprint that is
    missing in the tenant is a drift.

.PARAMETER KeepExport
    Indicates that the temporary export should be retained. The folder of the export is shown
    when the assessment completes.

.PARAMETER UseVariableSubstitution
    Indicates that variable substitution should be applied during comparison.

.PARAMETER SourceConfigurationDataPath
    Specifies source configuration data for variable substitution.

.PARAMETER DestinationConfigurationDataPath
    Specifies destination configuration data for variable substitution.

.PARAMETER ExcludedSubstitutionProperties
    Specifies properties excluded from substitution.

.PARAMETER Parallel
    Indicates that export should run in parallel.

.PARAMETER ThrottleLimit
    Specifies the number of parallel workers. Requires Parallel. Default: 3.

.PARAMETER TokenReplacement
    Specifies token replacement mappings applied to exported content.

.PARAMETER WithStatistics
    Indicates whether export statistics should be collected.

.EXAMPLE
    PS> Assert-M365DSCBlueprint -BluePrintUrl 'C:\DS\blueprint.m365' -OutputReportPath 'C:\DSC\BlueprintReport.html'

.EXAMPLE
    PS> Assert-M365DSCBlueprint -BluePrintUrl 'C:\DS\blueprint.m365' -OutputReportPath 'C:\DSC\BlueprintReport.html' -Credentials $credentials -HeaderFilePath 'C:\DSC\ReportCustomHeader.html'

.EXAMPLE
    PS> Assert-M365DSCBlueprint -BluePrintUrl 'C:\DS\blueprint.m365' -OutputReportPath 'C:\DSC\BlueprintReport.html' -ApplicationId $clientid -TenantId $tenantId -CertificateThumbprint $certthumbprint -HeaderFilePath 'C:\DSC\ReportCustomHeader.html'

.EXAMPLE
    PS> Assert-M365DSCBlueprint -BluePrintUrl 'C:\DS\blueprint.m365' -OutputReportPath 'C:\DSC\BlueprintReport.html' -KeepExport $true

.EXAMPLE
    PS> Assert-M365DSCBlueprint -BluePrintUrl 'C:\DS\blueprint.m365' -OutputReportPath 'C:\DSC\BlueprintReport.html' -KeepExport $true -Parallel -ThrottleLimit 2

.EXAMPLE
    PS> Assert-M365DSCBlueprint -BluePrintUrl 'C:\DS\blueprint.m365' -OutputReportPath 'C:\DSC\BlueprintReport.html' -TokenReplacement @{ 'alternate-email.onmicrosoft.com' = 'AlternateEmail' }

.FUNCTIONALITY
    Public

#>
function Assert-M365DSCBlueprint
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $BluePrintUrl,

        [Parameter(Mandatory = $true)]
        [System.String]
        $OutputReportPath,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credentials,

        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $ApplicationSecret,

        [Parameter()]
        [System.String]
        $CertificatePath,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $CertificatePassword,

        [Parameter()]
        [System.String]
        $CertificateThumbprint,

        [Parameter()]
        [Switch]
        $ManagedIdentity,

        [Parameter()]
        [System.String[]]
        $AccessTokens,

        [Parameter()]
        [System.String]
        $HeaderFilePath,

        [Parameter()]
        [System.String]
        [ValidateSet('HTML', 'JSON')]
        $Type = 'HTML',

        [Parameter()]
        [System.String[]]
        $ExcludedProperties,

        [Parameter()]
        [System.String[]]
        $ExcludedResources,

        [Parameter()]
        [System.Boolean]
        $DriftOnly = $true,

        [Parameter()]
        [System.Boolean]
        $KeepExport = $false,

        [Parameter()]
        [Switch]
        $UseVariableSubstitution,

        [Parameter()]
        [System.String]
        $SourceConfigurationDataPath,

        [Parameter()]
        [System.String]
        $DestinationConfigurationDataPath,

        [Parameter()]
        [System.String[]]
        $ExcludedSubstitutionProperties,

        [Parameter()]
        [Switch]
        $Parallel,

        [Parameter()]
        [ValidateRange(1, [System.Int32]::MaxValue)]
        [System.Int32]
        $ThrottleLimit = 3,

        [Parameter()]
        [System.Collections.Hashtable]
        $TokenReplacement,

        [Parameter()]
        [Switch]
        $WithStatistics
    )

    #Ensure the proper dependencies are installed in the current environment.
    Confirm-M365DSCDependencies

    #region Telemetry
    $data = [System.Collections.Generic.Dictionary[[System.String], [System.Object]]]::new()
    $data.Add('Event', 'AssertBlueprint')
    $data.Add('BluePrintSource', $(if ($BluePrintUrl -match '^https?://') { 'Url' } else { 'File' }))
    Add-M365DSCTelemetryEvent -Data $data
    #endregion

    $TempBluePrintName = 'TempBlueprint_' + (New-Guid).ToString() + '.M365'
    $LocalBluePrintPath = Join-Path -Path $env:TEMP -ChildPath $TempBluePrintName
    try
    {
        # Download the BluePrint locally in a temp location
        Invoke-WebRequest -Uri $BluePrintUrl -OutFile $LocalBluePrintPath -UseBasicParsing
    }
    catch
    {
        # If the download failed, we assume the provided Url was a local path
        # and we try copying the item instead.
        $downloadError = $_
        try
        {
            Copy-Item -Path $BluePrintUrl -Destination $LocalBluePrintPath -ErrorAction Stop
        }
        catch
        {
            throw "Could not download or copy the blueprint {$BluePrintUrl}. Download error: $($downloadError.Exception.Message) Copy error: $($_.Exception.Message)"
        }
    }

    if (Test-Path -Path $LocalBluePrintPath)
    {
        # Parse the content of the BluePrint into an array of PowerShell Objects
        $fileContent = Get-Content $LocalBluePrintPath -Raw
        $fileContent = $fileContent -replace ' -ModuleVersion[^\r\n]*', ''

        try
        {
            $parsedBluePrint = ConvertTo-DSCObject -Content $fileContent
        }
        catch
        {
            Remove-Item -Path $LocalBluePrintPath -Force -ErrorAction SilentlyContinue
            throw $_
        }

        # Generate an Array of Resource Types contained in the BluePrint
        $ResourcesInBluePrint = @()
        foreach ($resource in $parsedBluePrint)
        {
            if ($resource.ResourceName -in $ExcludedResources)
            {
                continue
            }
            if ($ResourcesInBluePrint -notcontains $resource.ResourceName)
            {
                $ResourcesInBluePrint += $resource.ResourceName
            }
        }

        if ([System.String]::IsNullOrEmpty($ResourcesInBluePrint))
        {
            Remove-Item -Path $LocalBluePrintPath -Force -ErrorAction SilentlyContinue
            if (-not [System.String]::IsNullOrEmpty($ExcludedResources))
            {
                Write-Warning -Message 'All resources were excluded from the blueprint, no assessment was run.'
                return
            }

            throw "The blueprint {$BluePrintUrl} contains no resources."
        }

        Write-Host "Selected BluePrint contains ($($ResourcesInBluePrint.Length)) components to assess."

        # Call the Export-M365DSCConfiguration cmdlet to extract only the resource
        # types contained within the BluePrint
        Write-Host "Initiating the Export of those ($($ResourcesInBluePrint.Length)) components from the tenant..."
        $TempExportName = 'TempExport_' + (New-Guid).ToString() + '.ps1'
        $exportFolder = Join-Path -Path $env:TEMP -ChildPath ('M365DSCBlueprint_' + (New-Guid).ToString())

        $exportParams = @{
            Components     = $ResourcesInBluePrint
            Path           = $exportFolder
            FileName       = $TempExportName
            WithStatistics = $true
        }
        if ($Parallel.IsPresent)
        {
            $exportParams.Parallel = $true
            $exportParams.ThrottleLimit = $ThrottleLimit
        }

        foreach ($parameterName in @('ApplicationId', 'TenantId', 'CertificateThumbprint', 'CertificatePath', 'CertificatePassword', 'AccessTokens', 'TokenReplacement'))
        {
            if ($PSBoundParameters.ContainsKey($parameterName))
            {
                $exportParams.$parameterName = $PSBoundParameters[$parameterName]
            }
        }
        if ($PSBoundParameters.ContainsKey('Credentials'))
        {
            $exportParams.Credential = $Credentials
        }
        if ($null -ne $ApplicationSecret)
        {
            $exportParams.ApplicationSecret = $ApplicationSecret.GetNetworkCredential().Password
        }
        if ($ManagedIdentity.IsPresent)
        {
            $exportParams.ManagedIdentity = $true
        }

        $ExportPath = Join-Path -Path $exportFolder -ChildPath $TempExportName
        try
        {
            $statistics = Export-M365DSCConfiguration @exportParams | Select-Object -Last 1
            if ($WithStatistics)
            {
                $statistics
            }

            $unreadResources = @($ResourcesInBluePrint | Where-Object -FilterScript { $_ -notin $Global:M365DSCExportResourceTypes })
            $unreadResources += $statistics.FailedResources.ResourceName
            $unreadResources += $statistics.SkippedResources.ResourceName
            $unreadResources = $unreadResources | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) } | Sort-Object -Unique
            if ($unreadResources.Count -gt 0)
            {
                Write-Warning -Message "The export could not read all resources of the tenant. The report can list resources of these types as missing although they exist: $($unreadResources -join ', ')"
            }

            # Call the New-M365DSCDeltaReport configuration to generate the Delta Report between
            # the BluePrint and the extracted resources
            $deltaReportParams = @{
                Source                = $ExportPath
                Destination           = $LocalBluePrintPath
                OutputPath            = $OutputReportPath
                DriftOnly             = $DriftOnly
                IsBlueprintAssessment = $true
                HeaderFilePath        = $HeaderFilePath
                Type                  = $Type
                ExcludedProperties    = $ExcludedProperties
                ExcludedResources     = $ExcludedResources
            }

            if ($UseVariableSubstitution)
            {
                $deltaReportParams.UseVariableSubstitution = $true
                if (-not [System.String]::IsNullOrEmpty($SourceConfigurationDataPath))
                {
                    $deltaReportParams.SourceConfigurationDataPath = $SourceConfigurationDataPath
                }
                if (-not [System.String]::IsNullOrEmpty($DestinationConfigurationDataPath))
                {
                    $deltaReportParams.DestinationConfigurationDataPath = $DestinationConfigurationDataPath
                }
                if ($null -ne $ExcludedSubstitutionProperties -and $ExcludedSubstitutionProperties.Count -gt 0)
                {
                    $deltaReportParams.ExcludedSubstitutionProperties = $ExcludedSubstitutionProperties
                }
            }

            New-M365DSCDeltaReport @deltaReportParams
        }
        finally
        {
            # Clean up the temporary files
            Remove-Item $LocalBluePrintPath -Force -ErrorAction SilentlyContinue
            if (-not $KeepExport)
            {
                if (-not [System.String]::IsNullOrEmpty($Global:PartialExportFileName))
                {
                    Close-M365DSCPartialExport -FileName $Global:PartialExportFileName -RemoveFile
                }
                Remove-Item -LiteralPath $exportFolder -Recurse -Force -ErrorAction SilentlyContinue
            }
            elseif (Test-Path -LiteralPath $exportFolder)
            {
                Write-Host "The export is kept in {$exportFolder}. Its ConfigurationData.psd1 can contain the application secret or access tokens."
            }
        }
    }
    else
    {
        Write-Error "M365DSC Template {$BluePrintUrl} could not be downloaded or copied."
    }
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
    Compares resources between two installed Microsoft365DSC versions.

.DESCRIPTION
    Resolves two installed module versions and returns added and removed resource names by comparing their DscResources folders.

.PARAMETER PreviousVersion
    Specifies the older Microsoft365DSC version to compare.

.PARAMETER CurrentVersion
    Specifies the newer Microsoft365DSC version to compare. When omitted, the latest installed version is used.

.EXAMPLE
    PS> Get-M365DSCResourceDifferences -PreviousVersion '1.24.501.1' -CurrentVersion '1.24.515.1'

.EXAMPLE
    PS> Get-M365DSCResourceDifferences -PreviousVersion '1.24.501.1'

.OUTPUTS
    A hashtable with two keys: 'Added' and 'Removed'. Each key contains an array of resource names that were added or removed in the current version compared to the previous version.

.FUNCTIONALITY
    Public
#>
function Get-M365DSCResourceDifferences
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $PreviousVersion,

        [Parameter()]
        [System.String]
        $CurrentVersion
    )

    [System.Array]$installedModules = Get-Module 'Microsoft365DSC' -ListAvailable | Sort-Object -Property Version -Descending

    if ($installedModules.Count -eq 0)
    {
        Write-Error -Message 'No installed versions of Microsoft365DSC were found.'
        return @{
            Added   = @()
            Removed = @()
        }
    }

    # Resolve current version
    if ([System.String]::IsNullOrEmpty($CurrentVersion))
    {
        $currentModule = $installedModules[0]
    }
    else
    {
        $currentModule = $installedModules | Where-Object -Property Version -EQ $CurrentVersion
    }

    if ($null -eq $currentModule)
    {
        throw "Microsoft365DSC version '$CurrentVersion' is not installed."
    }

    # Resolve previous version
    $previousModule = $installedModules | Where-Object -Property Version -EQ $PreviousVersion
    if ($null -eq $previousModule)
    {
        throw "Microsoft365DSC version '$PreviousVersion' is not installed."
    }

    # Get resources from each version by scanning their DscResources folders
    $currentResourcesPath = Join-Path -Path $currentModule.ModuleBase -ChildPath 'DscResources'
    $previousResourcesPath = Join-Path -Path $previousModule.ModuleBase -ChildPath 'DscResources'

    $currentResources = Get-ChildItem -Path $currentResourcesPath -Directory -Filter 'MSFT_*' |
        ForEach-Object { $_.Name -replace '^MSFT_', '' }

    $previousResources = Get-ChildItem -Path $previousResourcesPath -Directory -Filter 'MSFT_*' |
        ForEach-Object { $_.Name -replace '^MSFT_', '' }

    # Return resources present in current but not in previous
    $newResources = $currentResources | Where-Object -FilterScript { $_ -notin $previousResources } | Sort-Object
    $removedResources = $previousResources | Where-Object -FilterScript { $_ -notin $currentResources } | Sort-Object
    return @{
        Added = $newResources
        Removed = $removedResources
    }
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
    Generates Markdown documentation for public Microsoft365DSC cmdlets.

.DESCRIPTION
    Reads module help and command metadata, then creates per-cmdlet Markdown files in the docs cmdlets folder.

.FUNCTIONALITY
    Internal
#>
function New-M365DSCCmdletDocumentation
{
    param()

    $cmdletDocsRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../docs/docs/user-guide/cmdlets'

    if ((Test-Path -Path $cmdletDocsRoot) -eq $false)
    {
        $null = New-Item -Path $cmdletDocsRoot -ItemType Directory
    }

    $filesInFolder = Get-ChildItem -Path $cmdletDocsRoot
    if ($filesInFolder.Count -ne 0)
    {
        Remove-Item -Path $filesInFolder.FullName -Confirm:$false
    }

    Write-Host -Object ' '
    Write-Host -Object 'Creating Markdown documentation for M365DSC cmdlets:' -ForegroundColor Gray

    $counter = 0
    foreach ($command in (Get-Module Microsoft365DSC).ExportedCommands.GetEnumerator())
    {
        $commandName = $command.Key
        $helpInfo = Get-Help $commandName
        $functionality = $helpInfo.Functionality -split ', '
        if ('Public' -in $functionality)
        {
            Write-Host -Object "  * $commandName " -ForegroundColor Gray -NoNewline

            $output = New-Object -TypeName System.Text.StringBuilder

            $null = $output.AppendLine("# $($commandName)")
            $null = $output.AppendLine()

            if ($helpInfo.description.Count -ne 0)
            {
                $null = $output.AppendLine('## Description')
                $null = $output.AppendLine()
                $null = $output.AppendLine($helpInfo.Description[0].Text)
                $null = $output.AppendLine()
            }

            $cmd = Get-Command -Name $commandName
            if ([System.String]::IsNullOrEmpty($cmd.OutputType) -eq $false)
            {
                $null = $output.AppendLine('## Output')
                $null = $output.AppendLine()
                $null = $output.AppendLine('This function outputs information as the following type:')
                $null = $output.AppendLine("**$($cmd.OutputType)**")
                $null = $output.AppendLine()
            }
            else
            {
                $null = $output.AppendLine('## Output')
                $null = $output.AppendLine()
                $null = $output.AppendLine('This function does not generate any output.')
                $null = $output.AppendLine()
            }

            $ast = $cmd.ScriptBlock.Ast
            $parameters = @()
            if ($null -ne $ast.Body.ParamBlock)
            {
                $parameters = $ast.Body.ParamBlock.Parameters
            }
            elseif ($null -ne $ast.Parameters)
            {
                $parameters = $ast.Parameters
            }

            $null = $output.AppendLine('## Parameters')
            $null = $output.AppendLine()
            if ($parameters.Count -gt 0)
            {
                $null = $output.AppendLine('| Parameter | Required | DataType | Default Value | Allowed Values | Description |')
                $null = $output.AppendLine('| --- | --- | --- | --- | --- | --- |')

                foreach ($parameter in $parameters)
                {
                    $paramName = $parameter.Name.VariablePath.UserPath

                    $paramHelp = $helpInfo.parameters.parameter | Where-Object -Property Name -EQ $paramName
                    $description = ''
                    if ($paramHelp.description.Count -gt 0)
                    {
                        $description = $paramHelp.description[0].Text
                    }

                    # A parameter in several parameter sets is required only in the sets that mark it as mandatory
                    $parameterSets = $cmd.Parameters[$paramName].ParameterSets
                    $mandatorySets = @()
                    foreach ($parameterSetName in $parameterSets.Keys)
                    {
                        if ($parameterSets[$parameterSetName].IsMandatory)
                        {
                            $mandatorySets += $parameterSetName
                        }
                    }
                    $mandatory = 'False'
                    if ($mandatorySets.Count -gt 0 -and $mandatorySets.Count -eq $parameterSets.Count)
                    {
                        $mandatory = 'True'
                    }
                    elseif ($mandatorySets.Count -gt 0)
                    {
                        $mandatory = "True ($($mandatorySets -join ', '))"
                    }

                    $defaultValueText = $null
                    if ($parameter.DefaultValue -is [System.Management.Automation.Language.StringConstantExpressionAst])
                    {
                        $defaultValueText = $parameter.DefaultValue.Value
                    }
                    elseif ($null -ne $parameter.DefaultValue)
                    {
                        $defaultValueText = $parameter.DefaultValue.Extent.Text
                    }
                    $defaultValue = " $defaultValueText "
                    if ($defaultValue -eq '  ')
                    {
                        $defaultValue = ' '
                    }
                    $validateSetValue = " $($parameter.Attributes.Where({$_.TypeName.FullName -eq 'ValidateSet'}).PositionalArguments.Value -join ', ') "
                    if ($validateSetValue -eq '  ')
                    {
                        $validateSetValue = ' '
                    }
                    $description = " $($description.Split("`n") -join ' ') "
                    if ($description -eq '  ')
                    {
                        $description = ' '
                    }
                    $null = $output.AppendLine("| $($paramName) | $($mandatory) | $($parameter.StaticType.Name) |$defaultValue|$validateSetValue|$description|")
                }
                $null = $output.AppendLine()
            }
            else
            {
                $null = $output.AppendLine('This function does not have any input parameters.')
                $null = $output.AppendLine()
            }

            if ($helpInfo.examples.example.Count -ne 0)
            {
                $null = $output.AppendLine('## Examples')
                $null = $output.AppendLine()
                foreach ($example in $helpInfo.examples.example)
                {
                    $null = $output.AppendLine($example.title)
                    $null = $output.AppendLine()
                    $null = $output.AppendLine("``$($example.code)``")
                    $null = $output.AppendLine()
                }
            }

            $savePath = Join-Path -Path $cmdletDocsRoot -ChildPath "$commandName.md"
            $null = Out-File `
                -InputObject ($output.ToString() -replace '\r?\n', "`r`n").TrimEnd("`r`n") `
                -FilePath $savePath `
                -Encoding utf8 `
                -Force
            Write-Host -Object $Global:M365DSCEmojiGreenCheckmark -ForegroundColor Gray
            $counter++
        }
    }

    Write-Host -Object ' '
    Write-Host -Object "Total number files created: $counter" -ForegroundColor Gray
    Write-Host -Object ' '
}

<#
.Description
This function creates an example from the resource schema, using ReverseDSC code.

.Parameter ResourceName
Specifies the resource name for which the example should be generated.

.Functionality
Internal, Hidden
#>
function New-M365DSCResourceExample
{
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourceName
    )

    $resource = Get-DscResourceV2 -Name $ResourceName -Module 'Microsoft365DSC'
    $params = Get-DSCFakeParameters -ModulePath $resource.Path
    $params.Credential = '$Credscredential'

    if ($params.ContainsKey('ApplicationId'))
    {
        $params.Remove('ApplicationId')
    }

    if ($params.ContainsKey('TenantId'))
    {
        $params.Remove('TenantId')
    }

    if ($params.ContainsKey('ApplicationSecret'))
    {
        $params.Remove('ApplicationSecret')
    }

    if ($params.ContainsKey('CertificateThumbprint'))
    {
        $params.Remove('CertificateThumbprint')
    }

    if ($params.ContainsKey('CertificatePath'))
    {
        $params.Remove('CertificatePath')
    }

    if ($params.ContainsKey('CertificatePassword'))
    {
        $params.Remove('CertificatePassword')
    }

    [System.String]$userName = 'admin@contoso.onmicrosoft.com'
    [System.String]$userPassword = 'dummypassword'
    [System.Security.SecureString]$secStringPassword = ConvertTo-SecureString $userPassword -AsPlainText -Force
    [System.Management.Automation.PSCredential]$credObject = New-Object System.Management.Automation.PSCredential ($userName, $secStringPassword)

    $resourceExample = Get-M365DSCExportContentForResource -ResourceName $ResourceName -ModulePath $resource.Path -Results $params -ConnectionMode Credentials -Credential $credObject

    $resourceExample = $resourceExample.TrimEnd() -replace ';', ''

    $exampleText = @"
<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter(Mandatory = `$true)]
        [PSCredential]
        `$Credscredential
    )
    Import-DscResource -ModuleName Microsoft365DSC

    node localhost
    {
$resourceExample
    }
}
"@

    return $exampleText
}

<#
.SYNOPSIS
    Creates missing resource examples and removes stale example folders.

.DESCRIPTION
    Compares available resources and existing example folders, generates missing examples, and removes examples for resources that no longer exist.

.FUNCTIONALITY
    Internal
#>
function New-M365DSCMissingResourcesExample
{
    $location = $PSScriptRoot

    $m365Resources = Get-DscResourceV2 -Module 'Microsoft365DSC' | Select-Object -ExpandProperty Name
    $examplesPath = Join-Path $location -ChildPath '../../../Examples/Resources'
    $examples = Get-ChildItem -Path $examplesPath | Where-Object -Property PsIsContainer -EQ $true | Select-Object -ExpandProperty Name

    [System.Array]$differences = Compare-Object -ReferenceObject $m365Resources -DifferenceObject $examples

    $count = 1
    $total = $differences.Count

    foreach ($difference in $differences)
    {
        Write-Host "[$count/$total] Processing $($difference.InputObject)"
        $path = Join-Path -Path $examplesPath -ChildPath $difference.InputObject
        switch ($difference.SideIndicator)
        {
            '<='
            {
                Write-Host '  - Example missing, generating!'
                $null = New-Item -Path $path -ItemType Directory
                $exampleFile = Join-Path -Path $path -ChildPath '1-Configure.ps1'
                Set-Content -Path $exampleFile -Value (New-M365DSCResourceExample -ResourceName $difference.InputObject)
            }
            '=>'
            {
                Write-Host '  - No resource for existing example, removing!'
                Remove-Item -Path $path -Recurse -Force -Confirm:$false
            }
        }
        $count++
    }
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
    Detects duplicate primary-key resource instances in configuration content.

.DESCRIPTION
    Parses configuration content, computes each resource primary identity, and returns conflicts where duplicate primary keys are found.

.PARAMETER ConfigurationContent
    Specifies DSC configuration content to analyze.

.EXAMPLE
    PS> Get-M365DSCConfigurationConflict -ConfigurationContent "content"

.FUNCTIONALITY
    Public

.OUTPUTS
    Array
#>
function Get-M365DSCConfigurationConflict
{
    [CmdletBinding()]
    [OutputType([System.Array])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ConfigurationContent
    )

    $results = @()
    Write-Verbose -Message "Converting configuration's content into a PowerShell Object using DSCParser"
    $parsedContent = ConvertTo-DSCObject -Content $ConfigurationContent

    $seenIdentities = @{}
    $keyPropertiesByResource = @{}
    foreach ($component in $parsedContent)
    {
        if (-not $keyPropertiesByResource.ContainsKey($component.ResourceName))
        {
            $resourceDefinition = Get-M365DSCResourceDefinition -ResourceName $component.ResourceName
            if ($null -eq $resourceDefinition)
            {
                $keyPropertiesByResource[$component.ResourceName] = $null
            }
            else
            {
                $keyPropertiesByResource[$component.ResourceName] = @(($resourceDefinition.Properties | Where-Object -Property Option -EQ 'Key').Name)
            }
        }

        $keyProperties = $keyPropertiesByResource[$component.ResourceName]
        if ($null -eq $keyProperties)
        {
            Write-Verbose -Message "Unknown resource {$($component.ResourceName)}, skipping conflict check for {$($component.ResourceInstanceName)}"
            continue
        }

        $primaryKeyValues = ''
        foreach ($keyProperty in $keyProperties)
        {
            $primaryKeyValues += "$($component.$keyProperty)|"
        }
        $entryValue = "[$($component.ResourceName)]$primaryKeyValues"
        if ($seenIdentities.ContainsKey($entryValue))
        {
            Write-Verbose -Message "Found primary key conflict in resource {$($component.ResourceInstanceName)}"
            $currentEntry = @{
                ResourceName         = $component.ResourceName
                InstanceName         = $component.ResourceInstanceName
                AdditionalProperties = @{}
                Reason               = 'DuplicatePrimaryKey'
            }

            foreach ($keyProperty in $keyProperties)
            {
                $currentEntry.AdditionalProperties.Add($keyProperty, $component.$keyProperty)
            }
            $results += $currentEntry
        }
        else
        {
            $seenIdentities[$entryValue] = $true
        }
    }
    return $results
}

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
    $exportResourceInstancesCount = $Global:M365DSCExportResourceInstancesCount

    $verbosePreferenceValue = $VerbosePreference
    $output = Invoke-Command -Session $Script:PSCoreSession -ErrorVariable sessionErrors -ScriptBlock {
        $Global:VerbosePreference = $using:verbosePreferenceValue
        $Global:PartialExportFileName = $using:partialExportFileName
        $Global:M365DSCExportResourceInstancesCount = $using:exportResourceInstancesCount

        # Invoke-Command turns a terminating error of the method into a non-terminating one in the caller.
        try
        {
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

    if ($null -ne $exportResourceInstancesCount)
    {
        $Global:M365DSCExportResourceInstancesCount = Invoke-Command -Session $Script:PSCoreSession -ScriptBlock {
            $Global:M365DSCExportResourceInstancesCount
        }
    }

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

# The endpoint's own idle timeout is two hours, and it allows 25 concurrent shells per user.
$script:M365DSCSessionIdleTimeoutMilliseconds = 600000
$script:M365DSCModuleManifestPath = Join-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -ChildPath 'Microsoft365DSC.psd1'
$script:PSCoreSession = $null
$script:PSCoreSessionInitialized = $false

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

    try
    {
        $script:PSCoreSession = New-PSSession -ComputerName localhost -ConfigurationName PowerShell.7 -EnableNetworkAccess `
            -SessionOption (New-PSSessionOption -IdleTimeout $script:M365DSCSessionIdleTimeoutMilliseconds) -ErrorAction Stop
        $lcmConfig = Get-DscLocalConfigurationManager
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
            if ($null -ne $using:lcmConfig)
            {
                Set-M365DSCLCMConfiguration -LCMConfig $using:lcmConfig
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

<#
.SYNOPSIS
    Clears deferred host message cache entries.

.DESCRIPTION
    Resets the in-memory message cache used by Write-M365DSCHost deferred writes.

.FUNCTIONALITY
    Internal
#>
function Clear-M365DSCHostMessageCache
{
    $Script:M365DSCHostMessages = @()
    $Script:M365DSCHostCursor = $null
    $Script:M365DSCHostLineWritten = $false
}

<#
.SYNOPSIS
    Returns whether deferred host messages can be written right away.

.DESCRIPTION
    True in an interactive console whose output is not redirected and whose cursor position can
    be read. False in parallel export workers, whose host output is marshalled to the parent and
    would interleave with the output of other workers.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Boolean
#>
function Test-M365DSCHostLiveOutput
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param()

    if ($Global:M365DSCHostBufferOutput)
    {
        return $false
    }

    if ($null -eq $Script:M365DSCHostLiveOutput)
    {
        $live = $false
        if ([System.Environment]::UserInteractive -and -not [System.Console]::IsOutputRedirected)
        {
            try
            {
                $null = [System.Console]::CursorLeft
                $live = $true
            }
            catch
            {
                Write-Verbose -Message "The console cursor position can't be read. Host messages are buffered."
            }
        }
        $Script:M365DSCHostLiveOutput = $live
    }

    return $Script:M365DSCHostLiveOutput
}

<#
.SYNOPSIS
    Joins host message segments to one string.

.DESCRIPTION
    Adds the escape sequences for the segment colors when the output is a console that renders
    them for the line to be written with a single Write-Host call.

.PARAMETER Segments
    Specifies the segments, hashtables with Message and ForegroundColor.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String
#>
function Join-M365DSCHostSegment
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter()]
        [System.Collections.Hashtable[]]
        $Segments
    )

    $useColor = -not [System.Console]::IsOutputRedirected -and $PSStyle.OutputRendering -ne 'PlainText'
    $text = ''
    foreach ($segment in $Segments)
    {
        if ($useColor)
        {
            $text += [System.Management.Automation.PSStyle]::MapForegroundColorToEscapeSequence($segment.ForegroundColor) + $segment.Message + $PSStyle.Reset
        }
        else
        {
            $text += $segment.Message
        }
    }

    return $text
}

<#
.SYNOPSIS
    Writes host messages to the console right away, keeping deferred messages on one open line.

.DESCRIPTION
    The open line is the text written by deferred messages since the last line break. After it,
    the cursor is placed on the next line. The next deferred or commit message moves the cursor back to the end of the open line,
    or writes the open line again when other output was written in between.

.PARAMETER Message
    Specifies the message text to write.

.PARAMETER ForegroundColor
    Specifies the foreground color.

.PARAMETER DeferWrite
    Indicates that the message continues the open line.

.PARAMETER CommitWrite
    Indicates that the message completes the open line.

.FUNCTIONALITY
    Internal
#>
function Write-M365DSCHostLive
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Message,

        [Parameter(Mandatory = $true)]
        [System.ConsoleColor]
        $ForegroundColor,

        [Parameter()]
        [switch]
        $DeferWrite,

        [Parameter()]
        [switch]
        $CommitWrite
    )

    $openLine = $Script:M365DSCHostMessages
    $lineEnd = $Script:M365DSCHostCursor
    $untouched = $openLine.Count -gt 0 -and $null -ne $lineEnd -and
        [System.Console]::CursorLeft -eq 0 -and [System.Console]::CursorTop -eq $lineEnd[1] + 1

    if (-not $DeferWrite -and -not $CommitWrite)
    {
        # The message goes below the open line, which the next deferred or commit message writes again
        if ($untouched -and $Message -match '^\r?\n')
        {
            # The cursor is already on a new line
            $Message = $Message -replace '^\r?\n', ''
        }
        Write-Host -Object $Message -ForegroundColor $ForegroundColor
        return
    }

    if ($openLine.Count -gt 0)
    {
        if ($untouched)
        {
            [System.Console]::SetCursorPosition($lineEnd[0], $lineEnd[1])
        }
        else
        {
            # Other output was written after the open line. Write it again below that output.
            if ([System.Console]::CursorLeft -ne 0)
            {
                Write-Host -Object ''
            }
            Write-Host -Object (Join-M365DSCHostSegment -Segments $openLine) -NoNewline
        }
    }

    if ($CommitWrite)
    {
        Write-Host -Object $Message -ForegroundColor $ForegroundColor
        $Script:M365DSCHostMessages = @()
        $Script:M365DSCHostCursor = $null
        return
    }

    Write-Host -Object $Message -ForegroundColor $ForegroundColor -NoNewline

    # Only the text after the last line break stays on the open line
    $lineBreak = $Message.LastIndexOf("`n")
    if ($lineBreak -ge 0)
    {
        $openLine = @()
        $Message = $Message.Substring($lineBreak + 1)
    }

    if ($Message.Length -gt 0)
    {
        $openLine += @{
            Message         = $Message
            ForegroundColor = $ForegroundColor
        }
    }
    $Script:M365DSCHostMessages = $openLine

    if ($openLine.Count -eq 0)
    {
        $Script:M365DSCHostCursor = $null
        return
    }

    $column = [System.Console]::CursorLeft
    Write-Host -Object ''
    # Read the row after the line break because the buffer may have scrolled
    $Script:M365DSCHostCursor = @($column, ([System.Console]::CursorTop - 1))
}

<#
.SYNOPSIS
    Writes Microsoft365DSC host output with optional deferred batching.

.DESCRIPTION
    Writes messages to host output in interactive sessions and to verbose output in non-interactive sessions.
    In an interactive console, deferred messages are written right away and a commit completes their line.
    Elsewhere, deferred messages are queued and written together with the commit, as one line.
    Other messages go below the open line, which the commit writes again. Complete-M365DSCHostLine
    ends a line that no commit completes.

.PARAMETER Message
    Specifies the message text to write.

.PARAMETER ForegroundColor
    Specifies the foreground color for interactive host output.

.PARAMETER DeferWrite
    Indicates that the message continues the current line, which a later commit completes.

.PARAMETER CommitWrite
    Indicates that the message completes the current line.

.EXAMPLE
    PS> Write-M365DSCHost -Message "This is a message."

.FUNCTIONALITY
    Internal
#>
function Write-M365DSCHost
{
    [CmdletBinding(DefaultParameterSetName = 'Default')]
    param
    (
        [Parameter(Position = 0)]
        [System.String]
        $Message,

        [Parameter()]
        [System.ConsoleColor]
        $ForegroundColor = [System.Console]::ForegroundColor,

        [Parameter(ParameterSetName = 'DeferWrite')]
        [switch]
        $DeferWrite,

        [Parameter(ParameterSetName = 'CommitWrite')]
        [switch]
        $CommitWrite
    )

    if ([System.Int32]$ForegroundColor -eq -1)
    {
        $ForegroundColor = [System.ConsoleColor]::Gray
    }

    # Handle special case for commit write with export instance failure message
    if ($CommitWrite -and $Message -in @($Global:M365DSCEmojiGreenCheckMark, $Global:M365DSCEmojiRedX) -and
        -not [System.String]::IsNullOrEmpty($Global:M365DSCExportInstanceFailureMessage))
    {
        $Message = "$($Global:M365DSCEmojiRedX)`r`n        $($Global:M365DSCExportInstanceFailureMessage)"
        $ForegroundColor = [System.ConsoleColor]::Red
        $Global:M365DSCExportInstanceFailureMessage = $null
    }

    if ([System.String]::IsNullOrEmpty($Message))
    {
        return
    }

    if ($null -eq $Script:M365DSCHostMessages)
    {
        $Script:M365DSCHostMessages = @()
    }

    if (Test-M365DSCHostLiveOutput)
    {
        Write-M365DSCHostLive -Message $Message -ForegroundColor $ForegroundColor -DeferWrite:$DeferWrite -CommitWrite:$CommitWrite
        return
    }

    if ($DeferWrite)
    {
        $Script:M365DSCHostMessages += @{
            Message         = $Message
            ForegroundColor = $ForegroundColor
        }
        return
    }

    $segments = $Script:M365DSCHostMessages
    if ($CommitWrite)
    {
        $Script:M365DSCHostMessages = @()
        $Script:M365DSCHostLineWritten = $false
    }
    else
    {
        # The queued messages are written before the message. The text after their last
        # line break stays queued. The commit writes that line again.
        $open = @()
        for ($i = $segments.Count - 1; $i -ge 0; $i--)
        {
            $lineBreak = $segments[$i].Message.LastIndexOf("`n")
            if ($lineBreak -ge 0)
            {
                $rest = $segments[$i].Message.Substring($lineBreak + 1)
                if ($rest.Length -gt 0)
                {
                    $open = @(@{
                            Message         = $rest
                            ForegroundColor = $segments[$i].ForegroundColor
                        }) + $open
                }
                break
            }
            $open = @($segments[$i]) + $open
        }
        $Script:M365DSCHostMessages = $open
        $Script:M365DSCHostLineWritten = $open.Count -gt 0

        if ($open.Count -gt 0 -and $Message -notmatch '^\r?\n')
        {
            $Message = "`r`n" + $Message
        }
    }
    $segments += @{
        Message         = $Message
        ForegroundColor = $ForegroundColor
    }

    if ([System.Environment]::UserInteractive)
    {
        Write-Host -Object (Join-M365DSCHostSegment -Segments $segments)
    }
    else
    {
        Write-Verbose -Message ($segments.Message -join '') -Verbose
    }
}

<#
.SYNOPSIS
    Completes a line of deferred host messages that no commit completed.

.DESCRIPTION
    Writes the queued messages, or moves past the open line in a console.
    New messages start on a new line.

.FUNCTIONALITY
    Internal
#>
function Complete-M365DSCHostLine
{
    [CmdletBinding()]
    param()

    if ($null -eq $Script:M365DSCHostMessages -or $Script:M365DSCHostMessages.Count -eq 0)
    {
        return
    }

    if (Test-M365DSCHostLiveOutput)
    {
        # The open line is already written and the cursor is below it, unless other output ended mid-line
        if ([System.Console]::CursorLeft -ne 0)
        {
            Write-Host -Object ''
        }
    }
    elseif (-not $Script:M365DSCHostLineWritten)
    {
        if ([System.Environment]::UserInteractive)
        {
            Write-Host -Object (Join-M365DSCHostSegment -Segments $Script:M365DSCHostMessages)
        }
        else
        {
            Write-Verbose -Message ($Script:M365DSCHostMessages.Message -join '') -Verbose
        }
    }

    $Script:M365DSCHostMessages = @()
    $Script:M365DSCHostCursor = $null
    $Script:M365DSCHostLineWritten = $false
}

<#
.SYNOPSIS
    Returns the Mgx batch cmdlet when it can be used, otherwise $null.

.DESCRIPTION
    Resolves Invoke-MgxBatchRequest once per session and caches the CommandInfo. Returns $null on
    PowerShell versions below 7.6, when M365DSC.mgx is not installed, or when the installed version
    predates FollowNextLink, so callers fall back to the Microsoft Graph SDK. Resolving by name on
    every call would pay command discovery each time.

.OUTPUTS
    System.Management.Automation.CommandInfo
#>
function Get-M365DSCMgxBatchCommand
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.CommandInfo])]
    param ()

    if (-not $Script:M365DSCMgxBatchCommandResolved)
    {
        $Script:M365DSCMgxBatchCommandResolved = $true
        if ($PSVersionTable.PSVersion -ge [Version] '7.6')
        {
            $command = Get-Command -Name 'Invoke-MgxBatchRequest' -ErrorAction SilentlyContinue
            if ($null -ne $command -and $command.Parameters.ContainsKey('FollowNextLink'))
            {
                $Script:M365DSCMgxBatchCommand = $command
            }
        }
    }

    return $Script:M365DSCMgxBatchCommand
}

<#
.SYNOPSIS
    Merges every page of a batch sub-response into its value collection.

.DESCRIPTION
    A sub-response to a list request carries only the first page. Follows '@odata.nextLink' until the
    collection is complete and replaces the value array in place. Neither the Graph $batch endpoint nor
    Invoke-MgxBatchRequest pages sub-responses.

.PARAMETER Response
    Specifies the batch sub-response. Left untyped so the value collection is replaced on the caller's
    own object rather than on a coerced copy.
#>
function Resolve-M365DSCBatchResponsePaging
{
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Response
    )

    if ($null -eq $Response -or $null -eq $Response.body -or $null -eq $Response.body.'@odata.nextLink')
    {
        return
    }

    $value = @()
    if ($null -ne $Response.body.value)
    {
        $value += @($Response.body.value)
    }
    $nextLink = $Response.body.'@odata.nextLink'
    while ($nextLink)
    {
        Write-Verbose -Message "Fetching next page of results from $nextLink..."
        try
        {
            $nextPageResponse = Invoke-MgGraphRequest -Method GET -Uri $nextLink -ErrorAction Stop
        }
        catch
        {
            # Keep the already read pages and flag the collection as partial like Mgx does
            Write-Warning -Message "Paging stopped at $nextLink. The exported data for this sub-request is partial. Error: $($_.Exception.Message)"
            $Response.pagingIncomplete = $true
            break
        }
        if ($null -ne $nextPageResponse.value)
        {
            $value += @($nextPageResponse.value)
        }
        $nextLink = $nextPageResponse.'@odata.nextLink'
    }

    $Response.body.value = $value
}

<#
.SYNOPSIS
    Sends Graph batch requests through the Mgx batch cmdlet.

.DESCRIPTION
    Pipes every request into a single Invoke-MgxBatchRequest call, which chunks them, retries each item
    on throttling and transient failures, echoes the caller's id back on every row, and follows
    '@odata.nextLink' so a sub-request against a collection returns all of it rather than its first
    page. A collection Mgx could not drain in full is reported through pagingIncomplete.

.PARAMETER Requests
    Specifies the requests, as hashtables with id, method and url members.

.PARAMETER BatchCommand
    Specifies the resolved Invoke-MgxBatchRequest command.

.OUTPUTS
    System.Collections.Generic.List[System.Collections.Hashtable]
#>
function Invoke-M365DSCMgxBatchRequest
{
    [CmdletBinding()]
    [OutputType([System.Collections.Generic.List[System.Collections.Hashtable]])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.Hashtable[]]
        $Requests,

        [Parameter(Mandatory = $true)]
        [System.Management.Automation.CommandInfo]
        $BatchCommand
    )

    $batchResponses = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
    if ($Requests.Count -eq 0)
    {
        return , $batchResponses
    }

    $items = @()
    foreach ($request in $Requests)
    {
        $item = @{
            Id     = $request.id
            Url    = $request.url
            Method = if ([System.String]::IsNullOrEmpty($request.method)) { 'GET' } else { $request.method }
        }
        if ($null -ne $request.body)
        {
            $item.Body = $request.body
        }
        $items += $item
    }

    Write-Verbose -Message "Sending BATCH Request with $($Requests.Count) sub-requests through Mgx..."
    $batchErrors = @()
    $results = @($items | & $BatchCommand -ApiVersion 'beta' -FollowNextLink -ErrorAction SilentlyContinue -ErrorVariable batchErrors -WarningAction SilentlyContinue)

    $perItemErrorIds = @('BatchItemError', 'BatchItemNotSent', 'BatchNextLinkRefused', 'BatchPagingFailed', 'BatchPagingTruncated')
    foreach ($batchError in $batchErrors)
    {
        $errorId = ([System.String] $batchError.FullyQualifiedErrorId).Split(',')[0]
        if ($perItemErrorIds -contains $errorId)
        {
            continue
        }
        Write-Warning -Message "Batch request failed: $($batchError.Exception.Message)"
    }

    if ($results.Count -lt $Requests.Count)
    {
        $returnedIds = @($results.Id)
        $missingIds = @(($Requests | Where-Object -FilterScript { $returnedIds -notcontains [System.String] $_.id }).id)
        Write-Verbose -Message "Batch sub-requests without a response: $($missingIds -join ', ')"
    }

    foreach ($result in $results)
    {
        $response = @{
            id     = $result.Id
            status = $result.Status
            body   = $result.Body
        }

        if ($result.PagingIncomplete)
        {
            $response.pagingIncomplete = $true
            Write-Warning -Message "Batch sub-request '$($result.Id)' returned an incomplete collection for $($result.Url). The exported data for it is partial."
        }

        $batchResponses.Add($response)
    }

    return , $batchResponses
}

<#
.SYNOPSIS
    Reads the Retry-After header of a throttled batch sub-response.

.PARAMETER Response
    Specifies the batch sub-response.

.OUTPUTS
    System.Int32. The delay in seconds, or 0 when the header is missing or not a number of seconds.
#>
function Get-M365DSCBatchResponseRetryAfter
{
    [CmdletBinding()]
    [OutputType([System.Int32])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Response
    )

    $headers = $Response.headers
    if ($headers -isnot [System.Collections.IDictionary])
    {
        return 0
    }

    foreach ($headerName in @($headers.Keys))
    {
        $seconds = 0
        if ($headerName -eq 'Retry-After' -and [System.Int32]::TryParse([System.String] $headers[$headerName], [ref] $seconds) -and $seconds -gt 0)
        {
            return $seconds
        }
    }

    return 0
}

<#
.SYNOPSIS
    Sends Graph batch requests through the Microsoft Graph SDK.

.DESCRIPTION
    Splits requests into batch payloads and sends them to Graph. Throttled sub-requests are retried up
    to five times with Retry-After or exponential backoff. Rows still throttled after the last retry are
    returned with status 429. Used when the Mgx batch cmdlet is unavailable.

.PARAMETER Requests
    Specifies the requests, as hashtables with id, method and url members.

.PARAMETER ThrottlingDelayInSeconds
    Specifies delay before retrying throttled batches.

.PARAMETER BatchRequestSize
    Specifies maximum number of sub-requests per batch call.

.OUTPUTS
    System.Collections.Generic.List[System.Collections.Hashtable]
#>
function Invoke-M365DSCLegacyBatchRequest
{
    [CmdletBinding()]
    [OutputType([System.Collections.Generic.List[System.Collections.Hashtable]])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.Hashtable[]]
        $Requests,

        [Parameter()]
        [System.Int32]
        $ThrottlingDelayInSeconds = 5,

        [Parameter()]
        [System.Int32]
        $BatchRequestSize = 20
    )

    $batchResponses = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
    $halfBatchSize = [System.Math]::Ceiling($BatchRequestSize / 2)
    $maxRetryCount = 5
    $i = 0
    while ($i -lt $Requests.Count)
    {
        $pendingRequests = @($Requests[$i..([System.Math]::Min($i + $BatchRequestSize - 1, $Requests.Count - 1))])
        $windowSize = $pendingRequests.Count
        $retryCount = 0
        $throttledResponses = @()

        while ($pendingRequests.Count -gt 0)
        {
            $request = @{
                requests = $pendingRequests
            }

            Write-Verbose -Message "Sending BATCH Request with $($pendingRequests.Count) sub-requests (starting at index $i)..."
            $apiResponse = $null
            $failureReason = 'returned no responses'
            try
            {
                $apiResponse = Invoke-MgGraphRequest -Method POST `
                    -Uri 'beta/$batch' `
                    -Body ($request | ConvertTo-Json -Depth 10) `
                    -ErrorAction Stop
            }
            catch
            {
                $failureReason = "failed: $($_.Exception.Message)"
            }

            if ($null -eq $apiResponse.responses)
            {
                Write-Verbose -Message "Batch request starting at index $i $failureReason."
                if ($retryCount -gt 0)
                {
                    $throttledIds = @($throttledResponses.id)
                    Write-Warning -Message "Batch retry $failureReason. Giving up on batch sub-requests: $($throttledIds -join ', ')."
                    foreach ($throttledResponse in $throttledResponses)
                    {
                        $batchResponses.Add($throttledResponse)
                    }
                }
                else
                {
                    Write-Warning -Message "Batch request $failureReason. Skipping batch sub-requests: $(@($pendingRequests.id) -join ', ')."
                }
                break
            }

            $throttledResponses = @()
            $retryAfterInSeconds = 0
            foreach ($response in $apiResponse.responses)
            {
                if ($response.status -eq 429)
                {
                    $throttledResponses += $response
                    $retryAfterInSeconds = [System.Math]::Max($retryAfterInSeconds, (Get-M365DSCBatchResponseRetryAfter -Response $response))
                    continue
                }

                if ($response.status -eq 200)
                {
                    Resolve-M365DSCBatchResponsePaging -Response $response
                }
                $batchResponses.Add($response)
            }

            if ($throttledResponses.Count -eq 0)
            {
                break
            }

            $throttledIds = @($throttledResponses.id)
            if ($retryCount -ge $maxRetryCount)
            {
                Write-Warning -Message "Throttling persisted after $maxRetryCount retries. Giving up on batch sub-requests: $($throttledIds -join ', ')."
                foreach ($throttledResponse in $throttledResponses)
                {
                    $batchResponses.Add($throttledResponse)
                }
                break
            }

            $delayInSeconds = $retryAfterInSeconds
            if ($delayInSeconds -le 0)
            {
                $delayInSeconds = $ThrottlingDelayInSeconds * [System.Math]::Pow(2, $retryCount)
            }
            $retryCount++

            Write-Warning -Message "Throttling encountered, pausing $delayInSeconds seconds and repeating $($throttledIds.Count) sub-requests..."
            Start-Sleep -Seconds $delayInSeconds
            $BatchRequestSize = [System.Math]::Max($halfBatchSize, [System.Math]::Floor($BatchRequestSize / 2))
            $pendingRequests = @($pendingRequests | Where-Object -FilterScript { $throttledIds -contains $_.id })
            if ($pendingRequests.Count -eq 0)
            {
                foreach ($throttledResponse in $throttledResponses)
                {
                    $batchResponses.Add($throttledResponse)
                }
            }
        }

        $i += $windowSize
    }

    return , $batchResponses
}

<#
.SYNOPSIS
    Normalizes a Graph request URI to the leading-slash, version-prefixed form.

.DESCRIPTION
    Resources build Graph URIs two ways: an absolute URL, usually by concatenating the connection
    profile's ResourceUrl with 'beta/...', or a relative '/beta/...' path. This function normalizes
    both forms to the latter in order for the batch request to be built consistently.

.PARAMETER Uri
    The URI to normalize.

.OUTPUTS
    System.String
#>
function ConvertTo-M365DSCGraphRelativeUri
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri
    )

    $relative = $Uri
    if ($relative -match '^[a-z][a-z0-9+.-]*://')
    {
        $parsed = $null
        if ([System.Uri]::TryCreate($relative, [System.UriKind]::Absolute, [ref] $parsed))
        {
            $relative = $parsed.PathAndQuery
        }
    }

    if (-not $relative.StartsWith('/'))
    {
        $relative = '/' + $relative
    }

    return $relative
}

<#
.SYNOPSIS
    Resolves Invoke-MgxRequest once per session and caches the CommandInfo.

.DESCRIPTION
    Returns $null on PowerShell versions below 7.6 and when M365DSC.mgx is not installed for callers
    to fall back to the Microsoft Graph SDK.

.OUTPUTS
    System.Management.Automation.CommandInfo
#>
function Get-M365DSCMgxRequestCommand
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.CommandInfo])]
    param ()

    if (-not $Script:M365DSCMgxRequestCommandResolved)
    {
        $Script:M365DSCMgxRequestCommandResolved = $true
        if ($PSVersionTable.PSVersion -ge [Version] '7.6')
        {
            $Script:M365DSCMgxRequestCommand = Get-Command -Name 'Invoke-MgxRequest' -ErrorAction SilentlyContinue
        }
    }

    return $Script:M365DSCMgxRequestCommand
}

<#
.SYNOPSIS
    Sends a single Microsoft Graph request through Mgx when it is available.

.DESCRIPTION
    Normalizes the URI, then sends the request through Mgx on PowerShell 7.6 or later and through
    the Microsoft Graph SDK otherwise.

.PARAMETER Method
    The HTTP method to use.

.PARAMETER Uri
    The request URI, absolute or relative.

.PARAMETER Body
    The request body. Serialized to JSON for Mgx unless it is already a string.

.PARAMETER Headers
    Additional request headers.

.PARAMETER ContentType
    The request content type. Mgx exposes no content type parameter, so supplying this sends the
    request through the Microsoft Graph SDK.

.PARAMETER SkipHttpErrorCheck
    Returns the response for an error status instead of throwing. Mgx exposes no equivalent that
    preserves the error body, so supplying this sends the request through the Microsoft Graph SDK.

.PARAMETER SingleItem
    Indicates that the request reads one object by id. A malformed id then counts as a missing object.

.PARAMETER All
    Follows '@odata.nextLink' until the collection is complete and returns the first page with its
    value replaced by every item.

.NOTES
    Mgx returns the items of a collection directly while the Microsoft Graph SDK returns them under a
    'value' key. A collection from Mgx is wrapped so that both paths hand callers the same shape.

.OUTPUTS
    System.Object
#>
function Invoke-M365DSCGraphRequest
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PATCH', 'PUT', 'DELETE')]
        [System.String]
        $Method = 'GET',

        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri,

        [Parameter()]
        [System.Object]
        $Body,

        [Parameter()]
        [System.Collections.IDictionary]
        $Headers,

        [Parameter()]
        [System.String]
        $ContentType,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $SkipHttpErrorCheck,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $SingleItem,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $All
    )

    # SilentlyContinue only hides that the object does not exist
    if ($ErrorActionPreference -eq 'SilentlyContinue' -and -not $SkipHttpErrorCheck)
    {
        $ErrorActionPreference = 'Stop'
        $PSBoundParameters['ErrorAction'] = 'Stop'
        try
        {
            return Invoke-M365DSCGraphRequest @PSBoundParameters
        }
        catch
        {
            if ((Test-M365DSCNotFoundError -ErrorRecord $_) -or
                ($SingleItem -and (Get-M365DSCErrorStatusCode -ErrorRecord $_) -eq 400))
            {
                return $null
            }
            throw
        }
    }

    $relativeUri = ConvertTo-M365DSCGraphRelativeUri -Uri $Uri
    $mgxCommand = Get-M365DSCMgxRequestCommand
    $useMgx = $null -ne $mgxCommand -and
        -not $PSBoundParameters.ContainsKey('ContentType') -and
        -not $SkipHttpErrorCheck

    $firstPage = $null
    $items = $null
    $currentUri = $relativeUri

    while ($true)
    {
        if ($useMgx)
        {
            # Mgx reads a literal {id} as a placeholder for pipeline input
            $invokeParams = @{
                ApiVersion  = if ($currentUri -match '^/beta') { 'beta' } else { 'v1.0' }
                Method      = $Method
                Uri         = [regex]::Replace($currentUri, '^/beta|^/v1.0', '') -replace '\{id\}', '%7Bid%7D'
                ErrorAction = 'Stop'
            }

            if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body)
            {
                $invokeParams['Body'] = if ($Body -is [System.String]) { $Body } else { $Body | ConvertTo-Json -Depth 99 -Compress }
            }
            if ($PSBoundParameters.ContainsKey('Headers') -and $null -ne $Headers -and $Headers.Keys.Count -gt 0)
            {
                $invokeParams['Headers'] = $Headers
            }

            if ($All)
            {
                $invokeParams['All'] = $true
            }
            elseif ($mgxCommand.Parameters.ContainsKey('Envelope'))
            {
                $invokeParams['Envelope'] = $true
            }

            $response = & $mgxCommand @invokeParams

            if ($All)
            {
                return @{ value = @($response) }
            }
        }
        else
        {
            $invokeParams = @{
                Method      = $Method
                Uri         = $currentUri
                ErrorAction = 'Stop'
            }

            if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body)
            {
                $invokeParams['Body'] = $Body
            }
            if ($PSBoundParameters.ContainsKey('Headers') -and $null -ne $Headers -and $Headers.Keys.Count -gt 0)
            {
                $invokeParams['Headers'] = $Headers
            }
            if ($PSBoundParameters.ContainsKey('ContentType'))
            {
                $invokeParams['ContentType'] = $ContentType
            }
            if ($SkipHttpErrorCheck)
            {
                $invokeParams['SkipHttpErrorCheck'] = $true
            }

            $response = Invoke-MgGraphRequest @invokeParams
        }

        if (-not $All)
        {
            if ($useMgx -and $null -ne $response -and $response -isnot [System.Collections.IDictionary] -and $response -is [System.Collections.IEnumerable] -and $response -isnot [System.String])
            {
                return @{ value = @($response) }
            }

            return $response
        }

        if ($null -eq $response)
        {
            break
        }

        if ($null -eq $items)
        {
            $items = @()
        }

        $isDictionary = $response -is [System.Collections.IDictionary]
        if ($null -eq $firstPage -and $isDictionary)
        {
            $firstPage = $response
        }

        $page = if ($isDictionary -and $response.Contains('value')) { $response['value'] } elseif ($isDictionary) { $null } else { $response }
        foreach ($item in $page)
        {
            $items += $item
        }

        $nextLink = if ($isDictionary -and $response.Contains('@odata.nextLink')) { $response['@odata.nextLink'] } else { $null }
        if ([System.String]::IsNullOrEmpty($nextLink))
        {
            break
        }

        $currentUri = ConvertTo-M365DSCGraphRelativeUri -Uri $nextLink
    }

    if ($null -eq $items)
    {
        return $null
    }

    $result = @{}
    if ($null -ne $firstPage)
    {
        foreach ($key in $firstPage.Keys)
        {
            if ($key -ne 'value' -and $key -ne '@odata.nextLink')
            {
                $result[$key] = $firstPage[$key]
            }
        }
    }
    $result['value'] = $items

    return $result
}

<#
.SYNOPSIS
    Sends Microsoft Graph batch requests with throttling backoff handling.

.DESCRIPTION
    Splits requests into batch payloads, sends them to Graph, detects throttling responses, and retries with reduced batch size when needed.
    Throws when a request has no response or failed with another status than 404.

.PARAMETER Requests
    An array of hashtables representing the requests to be sent in the batch.
    A request hashtable should contain the following keys:
    - id: A unique identifier for the request.
    - method: The HTTP method to use (e.g., GET, POST).
    - url: The API endpoint URL.

.PARAMETER AsList
    Indicates that results should be returned as a generic list.

.PARAMETER ThrottlingDelayInSeconds
    Specifies delay before retrying throttled batches.

.PARAMETER BatchRequestSize
    Specifies maximum number of sub-requests per batch call.

.PARAMETER SkipErrorCheckForUrl
    Specifies a wildcard pattern for the request URLs that write a warning instead of throwing.

.PARAMETER SkipErrorCheck
    Returns all failed requests with their status instead of throwing.

.EXAMPLE
    $requests = @(
        @{
            id = '1'
            method = 'GET'
            url = '/users'
        }
    )
    Invoke-M365DSCGraphBatchRequest -Requests $requests

.OUTPUTS
    System.Collections.Hashtable[]
#>
function Invoke-M365DSCGraphBatchRequest
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.Hashtable[]]
        $Requests,

        [Parameter()]
        [switch]
        $AsList,

        [Parameter()]
        [System.Int32]
        $ThrottlingDelayInSeconds = 5,

        [Parameter()]
        [System.Int32]
        $BatchRequestSize = 20,

        [Parameter()]
        [System.String]
        $SkipErrorCheckForUrl,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $SkipErrorCheck
    )

    $mgxBatchCommand = Get-M365DSCMgxBatchCommand
    if ($null -ne $mgxBatchCommand)
    {
        $batchResponses = Invoke-M365DSCMgxBatchRequest -Requests $Requests -BatchCommand $mgxBatchCommand
    }
    else
    {
        $batchResponses = Invoke-M365DSCLegacyBatchRequest -Requests $Requests `
            -ThrottlingDelayInSeconds $ThrottlingDelayInSeconds `
            -BatchRequestSize $BatchRequestSize
    }

    if (-not $SkipErrorCheck)
    {
        $responsesById = @{}
        foreach ($response in $batchResponses)
        {
            $responsesById[[System.String] $response.id] = $response
        }

        $skippedErrors = @()
        foreach ($request in $Requests)
        {
            $errorMessage = ''
            $response = $responsesById[[System.String] $request.id]
            if ($null -eq $response)
            {
                $errorMessage = "didn't return any response."
            }
            elseif ($response.status -ne 404 -and ($response.status -lt 200 -or $response.status -ge 400))
            {
                $errorMessage = "failed with status '$($response.status)'. $($response.body.error.message)"
            }

            if ([System.String]::IsNullOrEmpty($errorMessage))
            {
                continue
            }
            if ($request.url -notlike $SkipErrorCheckForUrl)
            {
                throw "The batch request '$($request.url)' $errorMessage"
            }
            $skippedErrors += $errorMessage
        }

        if ($skippedErrors.Count -gt 0)
        {
            Write-Warning -Message "Could not read '$SkipErrorCheckForUrl' for $($skippedErrors.Count) object(s). The first request $($skippedErrors[0])"
        }
    }

    if ($AsList)
    {
        return $batchResponses
    }
    return $batchResponses.ToArray()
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

<#
.SYNOPSIS
    Resolves an access package resource origin id to the display name of the object behind it.

.DESCRIPTION
    Entitlement management stores the origin id of an AadGroup or AadApplication resource as the object's
    GUID, but the resources report and accept an object's display name as well. This function turns a GUID
    into that display name for the origin systems that have one. An origin id that is not a GUID, an origin
    system without a directory object, and a GUID with no resolved object are returned unchanged.

.PARAMETER OriginId
    Specifies the origin id to resolve.

.PARAMETER OriginSystem
    Specifies the origin system the resource belongs to, such as AadGroup or AadApplication.

.OUTPUTS
    System.String
#>
function Get-M365DSCAccessPackageResourceOriginDisplayName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $OriginId,

        [Parameter()]
        [System.String]
        $OriginSystem
    )

    if (-not [System.Guid]::TryParse($OriginId, [ref][System.Guid]::Empty))
    {
        return $OriginId
    }

    $displayName = $null
    switch ($OriginSystem)
    {
        'AadApplication'
        {
            $displayName = Get-M365DSCPrincipalNameById -PrincipalId $OriginId -Type 'ServicePrincipal'
        }
        'AadGroup'
        {
            $displayName = Get-M365DSCGroupDisplayNameById -GroupId $OriginId
        }
    }

    if ([System.String]::IsNullOrEmpty($displayName))
    {
        Write-Verbose -Message "The origin id {$OriginId} of origin system {$OriginSystem} could not be resolved to a display name. Returning the id instead."
        return $OriginId
    }

    return $displayName
}

# Per-runspace cache of resolved directory names during an export, keyed by '<types>:<id>'
$Script:M365DSCDirectoryNameCache = [System.Collections.Hashtable]::new([System.StringComparer]::OrdinalIgnoreCase)

<#
.SYNOPSIS
    Clears the cached group display names, user principal names and service principal display names.

.DESCRIPTION
    Removes the names cached by Get-M365DSCGroupDisplayNameById, Get-M365DSCUserPrincipalNameById and
    Get-M365DSCPrincipalNameById. The next lookup reads them from Microsoft Graph again.

.FUNCTIONALITY
    Internal
#>
function Clear-M365DSCDirectoryNameCache
{
    [CmdletBinding()]
    param ()

    $Script:M365DSCDirectoryNameCache.Clear()
}

<#
.SYNOPSIS
    Resolves a group display name from its group id.

.DESCRIPTION
    Queries Microsoft Graph for a group by id and returns its display name.
    Writes a warning and returns $null when the group does not exist.
    During an export, names are cached until Clear-M365DSCDirectoryNameCache is called.

.PARAMETER GroupId
    Specifies the group id to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCGroupDisplayNameById
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $GroupId
    )

    return Get-M365DSCPrincipalNameById -PrincipalId $GroupId -Type 'Group'
}

<#
.SYNOPSIS
    Resolves a group id from its display name.

.DESCRIPTION
    Queries Microsoft Graph for a group by display name and returns its id.
    Writes a warning and returns $null when no group or several groups have the display name.

.PARAMETER GroupDisplayName
    Specifies the group display name to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCGroupIdByDisplayName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $GroupDisplayName
    )

    $escapedName = $GroupDisplayName -replace "'", "''"
    $group = @(Get-MgGroup -Filter "displayName eq '$escapedName'" -Property Id -ErrorAction Stop)
    if ($group.Count -eq 0)
    {
        Write-Warning -Message "Could not find a group with display name {$GroupDisplayName}."
        return $null
    }
    if ($group.Count -gt 1)
    {
        Write-Warning -Message "Found $($group.Count) groups with display name {$GroupDisplayName}. Skipping group ID resolution for this ambiguous display name."
        return $null
    }
    return $group[0].Id
}

<#
.SYNOPSIS
    Resolves a user principal name from user id.

.DESCRIPTION
    Queries Microsoft Graph for a user by id and returns UserPrincipalName.
    Writes a warning and returns $null when the user does not exist.
    During an export, names are cached until Clear-M365DSCDirectoryNameCache is called.

.PARAMETER UserId
    Specifies the user id to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCUserPrincipalNameById
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $UserId
    )

    return Get-M365DSCPrincipalNameById -PrincipalId $UserId -Type 'User'
}

<#
.SYNOPSIS
    Resolves the name of a user, group or service principal from its id.

.DESCRIPTION
    Returns the user principal name of a user, or the display name of a group or service principal.
    Writes a warning and returns $null when no object of the given types has the id.
    During an export, names are cached until Clear-M365DSCDirectoryNameCache is called.

.PARAMETER PrincipalId
    Specifies the id to resolve.

.PARAMETER Type
    Specifies the types to try, in this order.

.OUTPUTS
    System.String

.EXAMPLE
    PS> Get-M365DSCPrincipalNameById -PrincipalId $approver.id

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCPrincipalNameById
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $PrincipalId,

        [Parameter()]
        [ValidateSet('User', 'Group', 'ServicePrincipal')]
        [System.String[]]
        $Type = @('User', 'Group')
    )

    $cacheKey = "$($Type -join ','):$PrincipalId"
    $useCache = $Global:M365DSCExportInProgress -eq $true
    if ($useCache -and $Script:M365DSCDirectoryNameCache.ContainsKey($cacheKey))
    {
        return $Script:M365DSCDirectoryNameCache[$cacheKey]
    }

    $name = $null
    foreach ($currentType in $Type)
    {
        if ($currentType -eq 'User')
        {
            $user = Invoke-M365DSCCommand -ScriptBlock { Get-MgUser -UserId $PrincipalId -Property UserPrincipalName -ErrorAction Stop } -SuppressNotFoundError
            $name = $user.UserPrincipalName
        }
        elseif ($currentType -eq 'Group')
        {
            $group = Invoke-M365DSCCommand -ScriptBlock { Get-MgGroup -GroupId $PrincipalId -Property DisplayName -ErrorAction Stop } -SuppressNotFoundError
            $name = $group.DisplayName
        }
        else
        {
            $servicePrincipal = Invoke-M365DSCCommand -ScriptBlock { Get-MgServicePrincipal -ServicePrincipalId $PrincipalId -Property DisplayName -ErrorAction Stop } -SuppressNotFoundError
            $name = $servicePrincipal.DisplayName
        }

        if (-not [System.String]::IsNullOrEmpty($name))
        {
            break
        }
    }

    if ([System.String]::IsNullOrEmpty($name))
    {
        Write-Warning -Message "Could not find a $($Type -join ' or ') with id {$PrincipalId}."
        $name = $null
    }
    if ($useCache)
    {
        $Script:M365DSCDirectoryNameCache[$cacheKey] = $name
    }
    return $name
}

<#
.SYNOPSIS
    Finds a user, group or service principal by its name.

.DESCRIPTION
    Users are found by their user principal name, groups and service principals by their display name.
    The first type with a match wins. Writes a warning and returns $null when nothing or several objects
    of one type have the name.

.PARAMETER Name
    Specifies the name to find.

.PARAMETER Type
    Specifies the types to try, in this order.

.OUTPUTS
    System.Collections.Hashtable with the keys Id, Name and Type.

.EXAMPLE
    PS> Get-M365DSCPrincipalByName -Name 'Finance Team' -Type @('Group', 'User')

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCPrincipalByName
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Name,

        [Parameter()]
        [ValidateSet('User', 'Group', 'ServicePrincipal')]
        [System.String[]]
        $Type = @('User', 'Group')
    )

    $escapedName = $Name -replace "'", "''"
    foreach ($currentType in $Type)
    {
        if ($currentType -eq 'User')
        {
            $principals = @(Get-MgUser -Filter "userPrincipalName eq '$escapedName'" -Property 'id,userPrincipalName' -ErrorAction Stop)
        }
        elseif ($currentType -eq 'Group')
        {
            $principals = @(Get-MgGroup -Filter "displayName eq '$escapedName'" -Property 'id,displayName' -ErrorAction Stop)
        }
        else
        {
            $principals = @(Get-MgServicePrincipal -Filter "displayName eq '$escapedName'" -Property 'id,displayName' -ErrorAction Stop)
        }

        if ($principals.Count -gt 1)
        {
            Write-Warning -Message "Found $($principals.Count) objects of type $currentType with name {$Name}. Skipping this ambiguous name."
            return $null
        }
        if ($principals.Count -eq 1)
        {
            $principalName = $principals[0].DisplayName
            if ($currentType -eq 'User')
            {
                $principalName = $principals[0].UserPrincipalName
            }
            return @{
                Id   = $principals[0].Id
                Name = $principalName
                Type = $currentType
            }
        }
    }

    Write-Warning -Message "Could not find a $($Type -join ' or ') with name {$Name}."
    return $null
}

<#
.SYNOPSIS
    Resolves a user id from user principal name.

.DESCRIPTION
    Queries Microsoft Graph for a user by principal name and returns the user id.
    Writes a warning and returns $null when the user does not exist.

.PARAMETER UserPrincipalName
    Specifies the user principal name to resolve.

.OUTPUTS
    System.String
#>
function Get-M365DSCUserIdByPrincipalName
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $UserPrincipalName
    )

    $user = Invoke-M365DSCCommand -ScriptBlock { Get-MgUser -UserId $UserPrincipalName -Property Id -ErrorAction Stop } -SuppressNotFoundError
    if ($null -eq $user)
    {
        Write-Warning -Message "Could not find a user with principal name {$UserPrincipalName}."
        return $null
    }
    return $user.Id
}

<#
.SYNOPSIS
    Returns the targets of an authentication method policy with the display names of their groups.

.DESCRIPTION
    Converts the include or exclude targets of a policy. A target whose group does not exist is skipped.

.PARAMETER Targets
    Specifies the targets returned by Microsoft Graph.

.PARAMETER AdditionalProperties
    Specifies the properties to return in addition to the id and the type of the target.

.OUTPUTS
    System.Object[]

.EXAMPLE
    PS> Get-M365DSCAuthenticationTargets -Targets $policy.includeTargets

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCAuthenticationTargets
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [AllowNull()]
        [System.Object[]]
        $Targets,

        [Parameter()]
        [System.String[]]
        $AdditionalProperties = @()
    )

    $results = @()
    foreach ($target in $Targets)
    {
        $targetId = $target.id
        if ($targetId -ne 'all_users')
        {
            $targetId = Get-M365DSCGroupDisplayNameById -GroupId $target.id
            if ($null -eq $targetId)
            {
                continue
            }
        }

        $result = [ordered]@{
            Id = $targetId
        }
        foreach ($propertyName in (@('TargetType') + $AdditionalProperties))
        {
            if ($null -ne $target.$propertyName)
            {
                $result.Add($propertyName, $target.$propertyName)
            }
        }
        $results += $result
    }

    return , $results
}

<#
.SYNOPSIS
    Replaces the names in the include and exclude targets of an authentication method with ids.

.DESCRIPTION
    A user or group that does not exist is left out of a list of include targets with a warning. The
    function throws when an excluded target, the only target or all include targets do not exist,
    because the setting would apply to other users than configured.

.PARAMETER Settings
    Specifies the settings that contain the targets. The targets are updated in place.

.EXAMPLE
    PS> Update-M365DSCAuthenticationTargets -Settings $updateParameters

.FUNCTIONALITY
    Internal
#>
function Update-M365DSCAuthenticationTargets
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Collections.Hashtable]
        $Settings
    )

    foreach ($propertyName in @('IncludeTargets', 'ExcludeTargets', 'IncludeTarget', 'ExcludeTarget'))
    {
        if ($null -eq $Settings.$propertyName)
        {
            continue
        }

        $resolvedTargets = @()
        foreach ($target in $Settings.$propertyName)
        {
            if ($target.TargetType -in @('Group', 'User') -and -not [System.String]::IsNullOrEmpty($target.Id) -and `
                    $target.Id -ne 'all_users' -and -not [System.Guid]::TryParse($target.Id, [ref][System.Guid]::Empty))
            {
                if ($target.TargetType -eq 'Group')
                {
                    $targetId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $target.Id
                }
                else
                {
                    $targetId = Get-M365DSCUserIdByPrincipalName -UserPrincipalName $target.Id
                }

                if ($null -eq $targetId)
                {
                    if ($propertyName -ne 'IncludeTargets')
                    {
                        throw "Could not resolve the $($target.TargetType) {$($target.Id)} in $propertyName."
                    }
                    continue
                }
                $target.Id = $targetId
            }
            $resolvedTargets += $target
        }

        if ($propertyName -eq 'IncludeTargets')
        {
            if ($resolvedTargets.Count -eq 0 -and $Settings.$propertyName.Count -gt 0)
            {
                throw 'None of the users and groups in IncludeTargets exist.'
            }
            $Settings.$propertyName = $resolvedTargets
        }
    }
}

<#
.SYNOPSIS
    Sends a push notification using configured global endpoint settings.

.DESCRIPTION
    Sends a POST request to the configured push notification endpoint with optional global body and header overrides.

.PARAMETER Body
    Specifies the request body sent to the endpoint.

.EXAMPLE
    PS> Send-M365DSCPushNotification -Body "This is a test"

.FUNCTIONALITY
    Internal

.OUTPUTS
    $null
#>
function Send-M365DSCPushNotification
{
    [CmdletBinding()]
    [OutputType($null)]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Body
    )

    if (-not [System.String]::IsNullOrEmpty($Global:M365DSCPushNotificationsURI))
    {
        if (-not [System.String]::IsNullOrEmpty($Global:M365DSCPushNotificationsBody))
        {
            $Body = $Global:M365DSCPushNotificationsBody
        }
        $postRequest = @{
            Method      = "Post"
            URI         = $Global:M365DSCPushNotificationsURI
            Body        = $Body
            ErrorAction = "SilentlyContinue"
        }
        if (-not [System.String]::IsNullOrEmpty($Global:M365DSCPushNotificationsHeaders))
        {
            $postRequest.Add("Headers", $Global:M365DSCPushNotificationsHeaders)
        }
        $null = Invoke-RestMethod @postRequest
    }
}

<#
.SYNOPSIS
    Updates the authentication parameters of an existing Microsoft365DSC configuration file.

.DESCRIPTION
    This function parses an existing Microsoft365DSC configuration file, removes the authentication
    parameters from every resource instance it contains and replaces them with the ones matching the
    requested connection mode. The updated resource instances are converted back into DSC syntax and
    written to the file specified by the DestinationFile parameter.

    On top of the resource instances located inside the 'Node localhost' section, the header of the
    configuration file is updated as well. The PSCredential parameters and the initialization of the
    $CredsCredential and $CredsCertificatePassword variables are added or removed based on the
    requested connection mode, as is the initialization of the $OrganizationName variable.

    The values used by the updated configuration are not written to the associated ConfigurationData
    file, which therefore needs to be updated manually before the configuration can be applied. The
    entries that need to be present are listed in the output of the function.

.PARAMETER SourceFile
    Specifies the path of the configuration file to parse and update the authentication parameters in.

.PARAMETER DestinationFile
    Specifies the fully qualified path of the file the updated configuration is written to.

.PARAMETER ConnectionMode
    Specifies the authentication mode the configuration should be updated to. Accepted values are
    ServicePrincipalWithThumbprint, ServicePrincipalWithSecret, ServicePrincipalWithPath,
    CredentialsWithTenantId, CredentialsWithApplicationId, Credentials, ManagedIdentity and
    AccessTokens.

.EXAMPLE
    PS> Update-M365DSCAuthenticationConfiguration -SourceFile 'C:\DSC\M365TenantConfig.ps1' -DestinationFile 'C:\DSC\M365TenantConfig-MSI.ps1' -ConnectionMode 'ManagedIdentity'

.FUNCTIONALITY
    Public

.OUTPUTS
    $null
#>
function Update-M365DSCAuthenticationConfiguration
{
    [CmdletBinding()]
    [OutputType($null)]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $SourceFile,

        [Parameter(Mandatory = $true)]
        [System.String]
        $DestinationFile,

        [Parameter(Mandatory = $true)]
        [ValidateSet('ServicePrincipalWithThumbprint', 'ServicePrincipalWithSecret', 'ServicePrincipalWithPath', 'CredentialsWithTenantId', 'CredentialsWithApplicationId', 'Credentials', 'ManagedIdentity', 'AccessTokens')]
        [System.String]
        $ConnectionMode
    )

    if (-not (Test-Path -LiteralPath $SourceFile -PathType Leaf))
    {
        throw "The SourceFile parameter must point to an existing file. Received {$SourceFile}."
    }

    if (-not [System.IO.Path]::IsPathFullyQualified($DestinationFile))
    {
        throw "The DestinationFile parameter must be a fully qualified path. Received {$DestinationFile}."
    }

    $destinationFolder = Split-Path -Path $DestinationFile -Parent
    if (-not (Test-Path -LiteralPath $destinationFolder))
    {
        New-Item -Path $destinationFolder -ItemType Directory -Force | Out-Null
    }

    $sourceContent = Get-Content -LiteralPath $SourceFile -Raw
    [System.Array]$parsedContent = ConvertTo-DSCObject -Content $sourceContent
    if ($parsedContent.Count -eq 0)
    {
        throw "No DSC resource instances could be found in the file {$SourceFile}."
    }

    # The authentication parameters that need to be present for a given connection mode. The values
    # assigned below are the ones Update-M365DSCExportAuthenticationResults expects to find in order
    # to translate them into their final ConfigurationData or credential references.
    Initialize-M365DSCDllLoader -ErrorAction Stop
    $authenticationParameters = [Microsoft365DSC.Utilities.Utilities]::ConnectionModePropertyNames[$ConnectionMode]

    $updatedResources = @()
    foreach ($resource in $parsedContent)
    {
        Write-Verbose -Message "Updating the authentication parameters of {$($resource.ResourceInstanceName)}."

        # Restore Ensure property because Remove-M365DSCAuthenticationParameter removes it
        $ensureValue = $resource.Ensure
        $resource = Remove-M365DSCAuthenticationParameter -BoundParameters $resource
        if ($null -ne $ensureValue)
        {
            $resource.Ensure = $ensureValue
        }

        foreach ($parameter in $authenticationParameters)
        {
            $resource.$parameter = switch ($parameter)
            {
                'ManagedIdentity'
                {
                    $true
                }
                'Credential'
                {
                    '$CredsCredential'
                }
                'CertificatePassword'
                {
                    '$CredsCertificatePassword'
                }
                default
                {
                    "`$ConfigurationData.NonNodeData.$parameter"
                }
            }
        }

        $updatedResult = Update-M365DSCExportAuthenticationResults -ConnectionMode $ConnectionMode -Results $resource
        $updatedResources += $updatedResult.Results
    }

    Write-Verbose -Message 'Converting the updated resource instances back into DSC syntax.'
    $updatedContent = ConvertFrom-DSCObject -DSCResources $updatedResources

    # Indent all non-empty lines by 8 spaces to match the indentation of the configuration file
    $updatedContent = ($updatedContent -replace '(?m)^(?=.)', '        ').TrimEnd()

    # Locate everything in the "Node localhost" part of the configuration file, while excluding the
    # last two closing brackets
    $nodeSection = [regex]::Match($sourceContent, '(?is)(?<=Node localhost\s*\{)(.*\s{8}\}?)(?=\s*\})')
    if (-not $nodeSection.Success)
    {
        throw "Could not locate the 'Node localhost' section in the file {$SourceFile}."
    }

    #region Update the credential variables in the header of the configuration
    $headerContent = $sourceContent.Substring(0, $nodeSection.Index)

    # The PSCredential parameters, and therefore the $Creds* variables, the requested connection
    # mode relies on.
    $credentialParameters = @(switch ($ConnectionMode)
        {
            'ServicePrincipalWithPath'
            {
                'CertificatePassword'
            }
            { $_ -in 'Credentials', 'CredentialsWithTenantId', 'CredentialsWithApplicationId' }
            {
                'Credential'
            }
        })

    Write-Verbose -Message 'Removing the existing credential parameters and variables from the header.'

    # Remove the PSCredential parameter declarations from both the script and the configuration
    # parameter blocks.
    $headerContent = $headerContent -replace '(?im)^[ \t]*\[Parameter\(\)\][ \t]*\r?\n[ \t]*\[System\.Management\.Automation\.PSCredential\][ \t]*\r?\n[ \t]*\$(?:Credential|CertificatePassword)[ \t]*,?[ \t]*\r?\n', ''

    # Remove the initialization of the $Creds* variables, together with the empty line following it.
    $headerContent = $headerContent -replace '(?ims)^[ \t]*if[ \t]*\([ \t]*\$null -eq \$(?:Credential|CertificatePassword)[ \t]*\)[ \t]*\r?\n[ \t]*\{.*?\r?\n[ \t]*\}[ \t]*\r?\n[ \t]*else[ \t]*\r?\n[ \t]*\{.*?\r?\n[ \t]*\}[ \t]*\r?\n(\r?\n)?', ''

    # Remove the initialization of the $OrganizationName variable, since its value depends on the
    # connection mode as well.
    $headerContent = $headerContent -replace '(?im)^[ \t]*\$OrganizationName[ \t]*=.*\r?\n(\r?\n)?', ''

    $scriptParameterContent = [System.Text.StringBuilder]::new()
    $configurationParameterContent = [System.Text.StringBuilder]::new()
    $postParameterContent = [System.Text.StringBuilder]::new()

    foreach ($credentialParameter in $credentialParameters)
    {
        Write-Verbose -Message "Adding the {$credentialParameter} parameter to the header."

        $null = $scriptParameterContent.Append("    [Parameter()]`r`n")
        $null = $scriptParameterContent.Append("    [System.Management.Automation.PSCredential]`r`n")
        $null = $scriptParameterContent.Append("    `$$credentialParameter`r`n")

        $null = $configurationParameterContent.Append("        [Parameter()]`r`n")
        $null = $configurationParameterContent.Append("        [System.Management.Automation.PSCredential]`r`n")
        $null = $configurationParameterContent.Append("        `$$credentialParameter`r`n")

        $null = $postParameterContent.Append("    if (`$null -eq `$$credentialParameter)`r`n")
        $null = $postParameterContent.Append("    {`r`n")
        $null = $postParameterContent.Append("        `$Creds$credentialParameter = Get-Credential -Message 'Enter the credentials for the $credentialParameter parameter.'`r`n")
        $null = $postParameterContent.Append("    }`r`n")
        $null = $postParameterContent.Append("    else`r`n")
        $null = $postParameterContent.Append("    {`r`n")
        $null = $postParameterContent.Append("        `$Creds$credentialParameter = `$$credentialParameter`r`n")
        $null = $postParameterContent.Append("    }`r`n`r`n")
    }

    if ($credentialParameters -contains 'Credential')
    {
        $null = $postParameterContent.Append("    `$OrganizationName = `$CredsCredential.UserName.Split('@')[1]`r`n`r`n")
    }
    else
    {
        $null = $postParameterContent.Append("    `$OrganizationName = `$ConfigurationData.NonNodeData.OrganizationName`r`n`r`n")
    }

    # The '$' characters of the generated content are doubled, since the -replace operator would
    # otherwise interpret them as substitution patterns. '$0' represents the matched content itself.
    if ($credentialParameters.Count -gt 0)
    {
        $headerContent = $headerContent -replace '(?m)^param[ \t]*\([ \t]*\r?\n', ('$0' + $scriptParameterContent.ToString().Replace('$', '$$'))
        $headerContent = $headerContent -replace '(?m)^[ \t]+param[ \t]*\([ \t]*\r?\n', ('$0' + $configurationParameterContent.ToString().Replace('$', '$$'))
    }

    $headerContent = $headerContent -replace '(?m)^[ \t]*Import-DscResource[ \t]', ($postParameterContent.ToString().Replace('$', '$$') + '$0')
    #endregion

    # Replace the resource instances of the source file with the updated ones. Substring is used
    # instead of the -replace operator, since the updated content contains '$' characters that would
    # otherwise be interpreted as substitution patterns.
    $trailingContent = $sourceContent.Substring($nodeSection.Index + $nodeSection.Length)

    # Replaces the credential arguments of the configuration invocation with those of the requested connection mode
    $launchArguments = ''
    foreach ($credentialParameter in $credentialParameters)
    {
        $launchArguments += " -$credentialParameter `$$credentialParameter"
    }
    $trailingContent = $trailingContent -replace '(?m)^([ \t]*\S+[ \t]+-ConfigurationData[ \t]+\S+)(?:[ \t]+-(?:Credential|CertificatePassword)[ \t]+\$\w+)*[ \t]*(?=\r?$)', ('$1' + $launchArguments.Replace('$', '$$'))

    $destinationContent = $headerContent + "`r`n" + $updatedContent + $trailingContent

    Write-Verbose -Message "Saving the updated configuration to {$DestinationFile}."
    Set-Content -LiteralPath $DestinationFile -Value $destinationContent -Encoding UTF8 -Force

    # The ConfigurationData file is not updated by this function, so let the user know which entries
    # need to receive a value before the configuration can be applied.
    $configurationDataKeys = @($authenticationParameters | Where-Object -FilterScript { $_ -notin @('ManagedIdentity', 'Credential', 'CertificatePassword') })
    if ($credentialParameters -notcontains 'Credential')
    {
        $configurationDataKeys = @('OrganizationName') + $configurationDataKeys
    }

    Write-M365DSCHost -Message "Updated the configuration to use the {$ConnectionMode} authentication mode and saved it to {$DestinationFile}." -ForegroundColor Green

    if ($configurationDataKeys.Count -gt 0)
    {
        Write-M365DSCHost -Message "To apply the configuration, update the ConfigurationData.psd1 file with the values for the following NonNodeData entries: $($configurationDataKeys -join ', ')." -ForegroundColor Yellow
    }

    foreach ($credentialParameter in $credentialParameters)
    {
        Write-M365DSCHost -Message "The configuration also requires the {$credentialParameter} credential to be provided when compiling it." -ForegroundColor Yellow
    }
}

<#
.SYNOPSIS
    Removes the HTML frame that Exchange Online adds to a mail tip.

.PARAMETER Value
    Specifies the mail tip.

.OUTPUTS
    System.String

.EXAMPLE
    PS> Remove-M365DSCMailTipHtml -Value $distributionGroup.MailTip

.FUNCTIONALITY
    Internal
#>
function Remove-M365DSCMailTipHtml
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter()]
        [AllowNull()]
        [AllowEmptyString()]
        [System.String]
        $Value
    )

    return $Value -replace '(?is)<html>\s*<body>\s*(.*?)\s*</body>\s*</html>\s*', '$1'
}

<#
.SYNOPSIS
    Returns the primary SMTP addresses of Exchange Online recipients.

.PARAMETER Identity
    Specifies the identities of the recipients.

.PARAMETER Cache
    Specifies the hashtable that stores the addresses that were already read.

.OUTPUTS
    System.String[]

.EXAMPLE
    PS> Get-M365DSCRecipientAddress -Identity $mailbox.ModeratedBy -Cache $this.ResourceCache['RecipientAddresses']

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCRecipientAddress
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [AllowEmptyCollection()]
        [AllowEmptyString()]
        [System.String[]]
        $Identity,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Cache
    )

    $addresses = @()
    foreach ($recipient in $Identity)
    {
        if (-not $Cache.ContainsKey($recipient))
        {
            $Cache[$recipient] = (Get-Recipient -Identity $recipient).PrimarySmtpAddress
        }
        $addresses += $Cache[$recipient]
    }

    return , [System.String[]]$addresses
}

<#
.SYNOPSIS
    Returns whether the recurrence of a role schedule contains any value.

.PARAMETER Recurrence
    Specifies the recurrence with its pattern and range.

.OUTPUTS
    System.Boolean

.EXAMPLE
    PS> Test-M365DSCRecurrenceIsConfigured -Recurrence $schedule.ScheduleInfo.Recurrence

.FUNCTIONALITY
    Internal
#>
function Test-M365DSCRecurrenceIsConfigured
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Recurrence
    )

    foreach ($propertyName in @('DayOfMonth', 'DayOfWeek', 'FirstDayOfWeek', 'Index', 'Interval', 'Month', 'Type'))
    {
        if ($null -ne $Recurrence.Pattern.$propertyName)
        {
            return $true
        }
    }

    foreach ($propertyName in @('EndDate', 'NumberOfOccurrences', 'RecurrenceTimeZone', 'StartDate', 'Type'))
    {
        if ($null -ne $Recurrence.Range.$propertyName)
        {
            return $true
        }
    }

    return $false
}

<#
.SYNOPSIS
    Adds the parameters Add<Name> and Remove<Name> for the difference of two lists.

.PARAMETER Parameters
    Specifies the hashtable that receives the parameters.

.PARAMETER Name
    Specifies the name of the list, for example Domains.

.PARAMETER Desired
    Specifies the desired values.

.PARAMETER Current
    Specifies the current values.

.EXAMPLE
    PS> Add-M365DSCDeltaParameter -Parameters $setParameters -Name 'Domains' -Desired $this.Domains -Current $rule.Domains

.FUNCTIONALITY
    Internal
#>
function Add-M365DSCDeltaParameter
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Parameters,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Name,

        [Parameter()]
        [System.String[]]
        $Desired,

        [Parameter()]
        [System.String[]]
        $Current
    )

    $toAdd = @($Desired | Where-Object -FilterScript { $_ -notin $Current })
    $toRemove = @($Current | Where-Object -FilterScript { $_ -notin $Desired })
    if ($toAdd.Count -gt 0)
    {
        $Parameters["Add$Name"] = $toAdd
    }
    if ($toRemove.Count -gt 0)
    {
        $Parameters["Remove$Name"] = $toRemove
    }
}

<#
.SYNOPSIS
    Runs a command that changes a compliance policy and waits while the policy is being deployed.

.DESCRIPTION
    Repeats the command up to 10 times, every 30 seconds, while earlier changes are still being deployed.
    Writes a warning when the change was saved but the deployment failed. Other errors are thrown.

.PARAMETER ScriptBlock
    Specifies the command. It has to use -ErrorAction Stop.

.EXAMPLE
    PS> Invoke-M365DSCDeploymentCommand -ScriptBlock { Remove-RetentionComplianceRule -Identity $name -Confirm:$false -ErrorAction Stop }

.FUNCTIONALITY
    Internal
#>
function Invoke-M365DSCDeploymentCommand
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ScriptBlock]
        $ScriptBlock
    )

    for ($attempt = 1; $attempt -le 10; $attempt++)
    {
        try
        {
            $null = & $ScriptBlock
            return
        }
        catch
        {
            if ($_.Exception.Message -like '*failed to be deployed*')
            {
                Write-Warning -Message "The change was saved, but the policy failed to be deployed. The service retries the deployment later. $($_.Exception.Message)"
                return
            }

            if ($attempt -eq 10 -or $_.Exception.Message -notlike '*are being deployed. Once deployed, additional actions can be performed*')
            {
                throw
            }

            Write-Verbose -Message "Changes to the policy are still being deployed. Retrying in 30 seconds (attempt $attempt of 10)."
            Start-Sleep -Seconds 30
        }
    }
}

<#
.SYNOPSIS
    Converts a setting of a cross-tenant access policy to the format of Microsoft Graph.

.DESCRIPTION
    The users of M365CollaborationInbound belong to the other tenant. Their ids cannot be resolved in this tenant.

.PARAMETER Setting
    Specifies the setting.

.PARAMETER Property
    Specifies the parts of the setting to return. The default is applications and usersAndGroups.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> Get-M365DSCCrossTenantSetting -Setting $this.B2BCollaborationInbound

.EXAMPLE
    PS> Get-M365DSCCrossTenantSetting -Setting $this.M365CollaborationInbound -Property 'users'

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCCrossTenantSetting
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Setting,

        [Parameter()]
        [ValidateSet('applications', 'usersAndGroups', 'users')]
        [System.String[]]
        $Property = @('applications', 'usersAndGroups')
    )

    $result = @{}
    foreach ($propertyName in $Property)
    {
        $value = @{
            accessType = $Setting.$propertyName.accessType
        }

        if ($null -ne $Setting.$propertyName.targets)
        {
            $targets = @()
            foreach ($target in $Setting.$propertyName.targets)
            {
                $targets += @{
                    target     = $target.target
                    targetType = $target.targetType
                }
            }
            $value.Add('targets', $targets)
        }
        $result.Add($propertyName, $value)
    }

    return $result
}

<#
.SYNOPSIS
    Replaces the names of the users and groups in a cross-tenant access setting with their ids.

.DESCRIPTION
    Users and groups that do not exist are skipped. Throws when a blocked user or group does not exist, because
    it would keep its access, and when none of the targets exist, unless -AllowMissing is used.

.PARAMETER Setting
    Specifies the setting returned by Get-M365DSCCrossTenantSetting.

.PARAMETER AllowMissing
    Indicates that missing targets never throw, for example when the policy is removed.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> Resolve-M365DSCCrossTenantTarget -Setting $setting

.FUNCTIONALITY
    Internal
#>
function Resolve-M365DSCCrossTenantTarget
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Setting,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $AllowMissing
    )

    if ($null -eq $Setting.UsersAndGroups.Targets)
    {
        return $Setting
    }

    $resolvedTargets = @()
    foreach ($currentTarget in $Setting.UsersAndGroups.Targets)
    {
        if ($currentTarget.TargetType -in @('user', 'group') -and -not [System.String]::IsNullOrEmpty($currentTarget.Target) -and `
                $currentTarget.Target -ne 'AllUsers' -and -not [System.Guid]::TryParse($currentTarget.Target, [ref][System.Guid]::Empty))
        {
            if ($currentTarget.TargetType -eq 'user')
            {
                $targetId = Get-M365DSCUserIdByPrincipalName -UserPrincipalName $currentTarget.Target
            }
            else
            {
                $targetId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $currentTarget.Target
            }

            if ($null -eq $targetId)
            {
                if ($Setting.UsersAndGroups.AccessType -eq 'blocked' -and -not $AllowMissing)
                {
                    throw "Could not resolve the blocked $($currentTarget.TargetType) {$($currentTarget.Target)}."
                }
                continue
            }
            $currentTarget.Target = $targetId
        }
        $resolvedTargets += $currentTarget
    }

    if ($resolvedTargets.Count -eq 0 -and $Setting.UsersAndGroups.Targets.Count -gt 0 -and -not $AllowMissing)
    {
        throw 'None of the users and groups in the targets exist.'
    }
    $Setting.UsersAndGroups.Targets = $resolvedTargets

    return $Setting
}

<#
.SYNOPSIS
    Converts custom security attributes to the format that Microsoft Graph expects in an update.

.PARAMETER CustomSecurityAttributes
    Specifies the attribute sets with their attribute values.

.PARAMETER ForDelete
    Indicates that every attribute is returned with the value $null, which removes it.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> ConvertTo-M365DSCCustomSecurityAttributeBody -CustomSecurityAttributes $this.CustomSecurityAttributes

.FUNCTIONALITY
    Internal
#>
function ConvertTo-M365DSCCustomSecurityAttributeBody
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $CustomSecurityAttributes,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $ForDelete
    )

    $body = @{}
    foreach ($attributeSet in $CustomSecurityAttributes)
    {
        $values = @{
            '@odata.type' = '#Microsoft.DirectoryServices.CustomSecurityAttributeValue'
        }
        foreach ($attribute in $attributeSet.AttributeValues)
        {
            $attributeName = $attribute.AttributeName
            if ($ForDelete)
            {
                $values.Add($attributeName, $null)
                continue
            }

            $typeName = "$attributeName@odata.type"
            $attributeValue = $null
            if ($null -ne $attribute.StringArrayValue)
            {
                $values.Add($typeName, '#Collection(String)')
                $attributeValue = $attribute.StringArrayValue
            }
            elseif ($null -ne $attribute.IntArrayValue)
            {
                $values.Add($typeName, '#Collection(Int32)')
                $attributeValue = $attribute.IntArrayValue
            }
            elseif ($null -ne $attribute.StringValue)
            {
                $values.Add($typeName, '#String')
                $attributeValue = $attribute.StringValue
            }
            elseif ($null -ne $attribute.IntValue)
            {
                $values.Add($typeName, '#Int32')
                $attributeValue = $attribute.IntValue
            }
            elseif ($null -ne $attribute.BoolValue)
            {
                $attributeValue = $attribute.BoolValue
            }

            $values.Add($attributeName, $attributeValue)
        }
        $body.Add($attributeSet.AttributeSetName, $values)
    }

    return $body
}

<#
.SYNOPSIS
    Returns the values of a Microsoft Entra Verified ID authority that the resources use.

.PARAMETER Authority
    Specifies the authority returned by the service.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> Get-M365DSCVerifiedIdAuthorityValue -Authority $authority

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCVerifiedIdAuthorityValue
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Authority
    )

    if ($null -eq $Authority)
    {
        return $null
    }

    Write-Verbose -Message "Retrieving values for authority {$($Authority.didModel.linkedDomainUrls[0])}"
    $values = @{
        Id              = $Authority.Id
        Name            = $Authority.Name
        LinkedDomainUrl = $Authority.didModel.linkedDomainUrls[0]
        DidMethod       = ($Authority.didModel.did -split ':')[1]
    }
    if ($null -ne $Authority.KeyVaultMetadata)
    {
        $values.Add('KeyVaultMetadata', @{
                SubscriptionId = $Authority.KeyVaultMetadata.SubscriptionId
                ResourceGroup  = $Authority.KeyVaultMetadata.ResourceGroup
                ResourceName   = $Authority.KeyVaultMetadata.ResourceName
                ResourceUrl    = $Authority.KeyVaultMetadata.ResourceUrl
            })
    }

    return $values
}

<#
.SYNOPSIS
    Sends a request to the admin API of Microsoft Entra Verified ID.

.PARAMETER Uri
    Specifies the address of the request.

.PARAMETER Method
    Specifies the HTTP method.

.PARAMETER Body
    Specifies the body of a POST or PATCH request.

.OUTPUTS
    System.Object

.EXAMPLE
    PS> Invoke-M365DSCVerifiedIdRequest -Uri $uri -Method 'GET'

.FUNCTIONALITY
    Internal
#>
function Invoke-M365DSCVerifiedIdRequest
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri,

        [Parameter(Mandatory = $true)]
        [ValidateSet('GET', 'POST', 'PATCH', 'DELETE')]
        [System.String]
        $Method,

        [Parameter()]
        [System.Collections.Hashtable]
        $Body
    )

    $requestParameters = @{
        Uri             = $Uri
        Method          = $Method
        Headers         = @{
            Authorization  = (Get-MSCloudLoginConnectionProfile -Workload AdminAPI).AccessToken
            'Content-Type' = 'application/json'
        }
        UseBasicParsing = $true
    }
    if ($Method -in @('POST', 'PATCH'))
    {
        $requestParameters.Body = $Body | ConvertTo-Json -Depth 10
    }

    $response = Invoke-WebRequest @requestParameters
    if ($Method -eq 'DELETE')
    {
        return $null
    }

    return ConvertFrom-Json $response.Content
}

<#
.SYNOPSIS
    Converts the sensitive information of a compliance rule to the format of the resource.

.PARAMETER SensitiveInformation
    Specifies the sensitive information returned by the service.

.OUTPUTS
    System.Collections.Hashtable

.EXAMPLE
    PS> ConvertTo-M365DSCContainsSensitiveInformation -SensitiveInformation $rule.ContentContainsSensitiveInformation

.FUNCTIONALITY
    Internal
#>
function ConvertTo-M365DSCContainsSensitiveInformation
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $SensitiveInformation
    )

    if ($null -eq $SensitiveInformation)
    {
        return $null
    }

    if ($null -ne $SensitiveInformation.groups)
    {
        $shapedGroups = @()
        foreach ($group in $SensitiveInformation.groups)
        {
            $shapedGroup = @{}
            foreach ($key in $group.Keys)
            {
                $shapedGroup[$key] = $group[$key]
            }

            $shapedTypes = @()
            foreach ($sensitiveType in $group.sensitivetypes)
            {
                $shapedType = @{}
                foreach ($key in $sensitiveType.Keys)
                {
                    if ($key -in @('confidencelevel', 'rulePackId'))
                    {
                        continue
                    }
                    $shapedType[$key] = $sensitiveType[$key]
                }
                $shapedTypes += $shapedType
            }

            $null = $shapedGroup.Remove('sensitivetypes')
            if ($shapedTypes.Count -gt 0)
            {
                $shapedGroup.SensitiveInformation = [array]$shapedTypes
            }
            $shapedGroups += $shapedGroup
        }

        return @{
            Groups   = [array]$shapedGroups
            Operator = $SensitiveInformation.operator
        }
    }

    $shapedInformation = @()
    foreach ($item in $SensitiveInformation)
    {
        $shapedItem = @{}
        foreach ($key in $item.Keys)
        {
            if ($key -in @('confidencelevel', 'rulePackId'))
            {
                continue
            }
            $shapedItem[$key] = $item[$key]
        }
        $shapedInformation += $shapedItem
    }

    if ($shapedInformation.Count -eq 0)
    {
        return $null
    }

    return @{
        SensitiveInformation = [array]$shapedInformation
    }
}

<#
.SYNOPSIS
    Converts the custom security attributes returned by Microsoft Graph to the format of the resource.

.PARAMETER CustomSecurityAttributes
    Specifies the attribute sets returned by Microsoft Graph.

.OUTPUTS
    System.Object[]

.EXAMPLE
    PS> ConvertFrom-M365DSCCustomSecurityAttributeBody -CustomSecurityAttributes $user.customSecurityAttributes

.FUNCTIONALITY
    Internal
#>
function ConvertFrom-M365DSCCustomSecurityAttributeBody
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $CustomSecurityAttributes
    )

    $attributeSets = @()
    foreach ($attributeSetName in $CustomSecurityAttributes.Keys)
    {
        $attributeValues = @()
        foreach ($attributeName in $CustomSecurityAttributes[$attributeSetName].Keys)
        {
            if ($attributeName -like '*@odata.type')
            {
                continue
            }

            $value = $CustomSecurityAttributes[$attributeSetName][$attributeName]
            $attributeValue = @{
                AttributeName    = $attributeName
                StringArrayValue = $null
                IntArrayValue    = $null
                StringValue      = $null
                IntValue         = $null
                BoolValue        = $null
            }

            if ($value -is [System.String])
            {
                $attributeValue.StringValue = $value
            }
            elseif ($value -is [System.Int32] -or $value -is [System.Int64])
            {
                $attributeValue.IntValue = $value
            }
            elseif ($value -is [System.Boolean])
            {
                $attributeValue.BoolValue = $value
            }
            elseif ($value -is [System.Array] -and $value[0] -is [System.String])
            {
                $attributeValue.StringArrayValue = $value
            }
            elseif ($value -is [System.Array] -and ($value[0] -is [System.Int32] -or $value[0] -is [System.Int64]))
            {
                $attributeValue.IntArrayValue = $value
            }
            $attributeValues += $attributeValue
        }

        $attributeSets += @{
            AttributeSetName = $attributeSetName
            AttributeValues  = $attributeValues
        }
    }

    return , $attributeSets
}

Export-ModuleMember -Function @(
    'Add-M365DSCDeltaParameter',
    'Assert-M365DSCBlueprint',
    'Clear-M365DSCDirectoryNameCache',
    'Clear-M365DSCHostMessageCache',
    'Complete-M365DSCHostLine',
    'Confirm-ImportedCmdletIsAvailable',
    'Convert-M365DscHashtableToString',
    'ConvertFrom-M365DSCCustomSecurityAttributeBody',
    'ConvertTo-M365DSCContainsSensitiveInformation',
    'ConvertTo-M365DSCCustomSecurityAttributeBody',
    'ConvertTo-M365DSCLCMStateName',
    'ConvertTo-M365DSCXmlEscapedString',
    'Get-AllSPOPackages',
    'Get-M365DSCAccessPackageResourceOriginDisplayName',
    'Get-M365DSCAllResources',
    'Get-M365DSCCrossTenantSetting',
    'Get-M365DSCRecipientAddress',
    'Get-M365DSCResourcesDictionary',
    'Get-M365DSCArrayFromProperty',
    'Get-M365DSCAuthenticationParameter',
    'Get-M365DSCAuthenticationTargets',
    'Get-M365DSCConfigurationConflict',
    'Get-M365DSCGroupDisplayNameById',
    'Get-M365DSCGroupIdByDisplayName',
    'Get-M365DSCLCMState',
    'Get-M365DSCResourceDifferences',
    'Get-M365DSCResourceDefinition',
    'Get-M365DSCResourceSchema',
    'Get-M365DSCResourceComparisonParameters',
    'Get-M365DSCPrincipalByName',
    'Get-M365DSCPrincipalNameById',
    'Get-M365DSCUserIdByPrincipalName',
    'Get-M365DSCUserPrincipalNameById',
    'Get-M365DSCVerifiedIdAuthorityValue',
    'Get-M365DSCWorkloadForResource',
    'Get-TeamByName',
    'Initialize-M365DSCResourcesDictionary',
    'Initialize-M365DSCSchemaCache',
    'Close-M365DSCPowerShellSessions',
    'Initialize-PowerShellCoreSession',
    'Install-M365DSCDevBranch',
    'Invoke-M365DSCClassResourceInPowerShellCore',
    'Invoke-M365DSCDeploymentCommand',
    'Invoke-M365DSCGraphBatchRequest',
    'Invoke-M365DSCGraphRequest',
    'Invoke-M365DSCVerifiedIdRequest',
    'New-M365DSCCmdletDocumentation',
    'New-M365DSCMissingResourcesExample',
    'Remove-M365DSCAuthenticationParameter',
    'Remove-M365DSCMailTipHtml',
    'Remove-NullEntriesFromHashtable',
    'Resolve-M365DSCCrossTenantTarget',
    'Set-M365DSCAuthenticationParameterMask',
    'Send-M365DSCPushNotification',
    'Set-M365DSCResourcesDictionary',
    'Test-CodePage',
    'Test-M365DSCCurrentUserIsAdministrator',
    'Test-M365DSCParameterState',
    'Test-M365DSCRecurrenceIsConfigured',
    'Test-M365DSCTargetResource',
    'Update-M365DSCAuthenticationConfiguration',
    'Update-M365DSCAuthenticationTargets',
    'Update-M365DSCLocationParameter',
    'Write-M365DSCHost'
)

$ExecutionContext.SessionState.Module.OnRemove = {
    Close-M365DSCPowerShellSessions
}
