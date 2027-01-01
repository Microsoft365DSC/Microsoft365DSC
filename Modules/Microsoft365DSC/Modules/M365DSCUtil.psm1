#region Session Objects
$Global:SessionSecurityCompliance = $null
#endregion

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
    Converts the locations of a Purview policy from the JSON text of the service.

.DESCRIPTION
    Groups are returned with their display name and users with their email address. An id is returned if the
    configuration specifies the id.

.PARAMETER PolicyLocations
    Specifies the JSON text of the service.

.PARAMETER DesiredLocations
    Specifies the locations in the configuration.

.OUTPUTS
    System.Collections.Hashtable[]

.EXAMPLE
    PS> ConvertFrom-M365DSCPolicyLocation -PolicyLocations $policy.Locations -DesiredLocations $this.Locations

.FUNCTIONALITY
    Internal
#>
function ConvertFrom-M365DSCPolicyLocation
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter()]
        [System.String]
        $PolicyLocations,

        [Parameter()]
        [System.Object[]]
        $DesiredLocations
    )

    if ([System.String]::IsNullOrEmpty($PolicyLocations))
    {
        return $null
    }

    # Purview accepts and returns both values for Microsoft 365 Copilot.
    $copilotLocations = @('Copilot.M365', '470f2276-e011-4e9d-a6ec-20768be3a4b0')
    $desiredCopilotLocation = $DesiredLocations.Location | Where-Object -FilterScript { $_ -in $copilotLocations } | Select-Object -First 1
    $desiredIdentities = @($DesiredLocations.Inclusions.Identity) + @($DesiredLocations.Exclusions.Identity)
    $convertedLocations = @()
    $serviceLocations = $PolicyLocations | ConvertFrom-Json
    foreach ($policyLocation in $serviceLocations)
    {
        $convertedLocation = @{
            Workload = $policyLocation.Workload
            Location = $policyLocation.Location
        }
        if ($policyLocation.Location -in $copilotLocations -and $null -ne $desiredCopilotLocation)
        {
            $convertedLocation.Location = $desiredCopilotLocation
        }
        foreach ($propertyName in @('LocationSource', 'LocationType'))
        {
            if ($policyLocation.$propertyName -ne 'Unknown')
            {
                $convertedLocation.Add($propertyName, $policyLocation.$propertyName)
            }
        }
        foreach ($scope in @('Inclusions', 'Exclusions'))
        {
            $members = @()
            foreach ($member in $policyLocation.$scope)
            {
                $identity = $member.Name
                if ($member.Identity -in $desiredIdentities)
                {
                    $identity = $member.Identity
                }
                elseif ($member.Type -eq 'Group')
                {
                    $identity = $member.DisplayName
                }
                $members += @{
                    Type     = $member.Type
                    Identity = $identity
                }
            }
            $convertedLocation.Add($scope, $members)
        }
        $convertedLocations += $convertedLocation
    }

    return , $convertedLocations
}

<#
.SYNOPSIS
    Converts the locations of a Purview policy to the JSON text of the service.

.DESCRIPTION
    A new policy receives all locations. An existing policy receives the users and groups to add and to remove,
    because the update cmdlets do not accept a full list. Throws if none of the users and groups to include is found.

.PARAMETER DesiredLocations
    Specifies the locations in the configuration.

.PARAMETER CurrentInstance
    Specifies the current values of the policy.

.PARAMETER PolicyName
    Specifies the name of the policy for messages.

.OUTPUTS
    System.String

.EXAMPLE
    PS> ConvertTo-M365DSCPolicyLocation -DesiredLocations $this.Locations -CurrentInstance $currentInstance -PolicyName $this.Name

.FUNCTIONALITY
    Internal
#>
function ConvertTo-M365DSCPolicyLocation
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter()]
        [System.Object[]]
        $DesiredLocations,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $CurrentInstance,

        [Parameter(Mandatory = $true)]
        [System.String]
        $PolicyName
    )

    $convertedLocations = @()
    $desiredKeys = @()
    foreach ($policyLocation in $DesiredLocations)
    {
        $desiredKeys += "$($policyLocation.Workload)|$($policyLocation.Location)"
        $convertedLocation = @{
            Workload = $policyLocation.Workload
            Location = $policyLocation.Location
        }
        foreach ($propertyName in @('LocationSource', 'LocationType'))
        {
            if (-not [System.String]::IsNullOrEmpty($policyLocation.$propertyName))
            {
                $convertedLocation.Add($propertyName, $policyLocation.$propertyName)
            }
        }

        $resolvedInclusions = Resolve-M365DSCPolicyLocationMember -Members $policyLocation.Inclusions -Scope 'Inclusions' -PolicyName $PolicyName
        if ($policyLocation.Inclusions.Length -gt 0 -and $resolvedInclusions.Length -eq 0)
        {
            throw "None of the groups in Inclusions of the location {$($policyLocation.Location)} in the Purview policy {$PolicyName} was found."
        }

        if ($CurrentInstance.Ensure -eq 'Absent')
        {
            $convertedLocation.Add('Inclusions', $resolvedInclusions)
            if ($policyLocation.Exclusions.Length -gt 0)
            {
                $convertedLocation.Add('Exclusions', (Resolve-M365DSCPolicyLocationMember -Members $policyLocation.Exclusions -Scope 'Exclusions' -PolicyName $PolicyName))
            }
            $convertedLocations += $convertedLocation
            continue
        }

        $currentLocation = $CurrentInstance.Locations | Where-Object -FilterScript {
            $_.Workload -eq $policyLocation.Workload -and $_.Location -eq $policyLocation.Location
        }
        foreach ($scope in @('Inclusions', 'Exclusions'))
        {
            $desiredMembers = @()
            foreach ($member in $policyLocation.$scope)
            {
                $desiredMembers += "$($member.Type)|$($member.Identity)"
            }
            $toRemove = $currentLocation.$scope | Where-Object -FilterScript { "$($_.Type)|$($_.Identity)" -notin $desiredMembers }
            if ($scope -eq 'Inclusions' -and $resolvedInclusions.Length -gt 0)
            {
                $convertedLocation.Add('AddInclusions', $resolvedInclusions)
            }
            elseif ($policyLocation.$scope.Length -gt 0)
            {
                $convertedLocation.Add("Add$scope", (Resolve-M365DSCPolicyLocationMember -Members $policyLocation.$scope -Scope $scope -PolicyName $PolicyName))
            }
            if ($null -ne $toRemove -and $null -ne $policyLocation.$scope)
            {
                $convertedLocation.Add("Remove$scope", (Resolve-M365DSCPolicyLocationMember -Members $toRemove -Scope $scope -PolicyName $PolicyName))
            }
        }
        $convertedLocations += $convertedLocation
    }

    if ($CurrentInstance.Ensure -eq 'Present')
    {
        foreach ($currentLocation in $CurrentInstance.Locations)
        {
            if ("$($currentLocation.Workload)|$($currentLocation.Location)" -in $desiredKeys)
            {
                continue
            }

            $convertedLocation = @{
                Workload         = $currentLocation.Workload
                Location         = $currentLocation.Location
                RemoveInclusions = Resolve-M365DSCPolicyLocationMember -Members $currentLocation.Inclusions -Scope 'Inclusions' -PolicyName $PolicyName
            }
            if ($currentLocation.Exclusions.Length -gt 0)
            {
                $convertedLocation.Add('RemoveExclusions', (Resolve-M365DSCPolicyLocationMember -Members $currentLocation.Exclusions -Scope 'Exclusions' -PolicyName $PolicyName))
            }
            $convertedLocations += $convertedLocation
        }
    }

    return ConvertTo-Json -InputObject $convertedLocations -Depth 5 -Compress
}

<#
.SYNOPSIS
    Replaces the display names of groups in a location of a Purview policy with their ids.

.DESCRIPTION
    A group that is not found is skipped with a warning. In an exclusion, the function throws.

.PARAMETER Members
    Specifies the users and groups.

.PARAMETER Scope
    Specifies whether the members are inclusions or exclusions.

.PARAMETER PolicyName
    Specifies the name of the policy for messages.

.OUTPUTS
    System.Collections.Hashtable[]

.EXAMPLE
    PS> Resolve-M365DSCPolicyLocationMember -Members $location.Inclusions -Scope 'Inclusions' -PolicyName $this.Name

.FUNCTIONALITY
    Internal
#>
function Resolve-M365DSCPolicyLocationMember
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter()]
        [System.Object[]]
        $Members,

        [Parameter(Mandatory = $true)]
        [ValidateSet('Inclusions', 'Exclusions')]
        [System.String]
        $Scope,

        [Parameter(Mandatory = $true)]
        [System.String]
        $PolicyName
    )

    $resolvedMembers = @()
    foreach ($member in $Members)
    {
        $identity = $member.Identity
        $isId = [System.Guid]::TryParse($identity, [ref] [System.Guid]::Empty)
        if ($member.Type -eq 'Group' -and -not $isId)
        {
            $identity = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $member.Identity
            if ([System.String]::IsNullOrEmpty($identity))
            {
                $message = "Group {$($member.Identity)} in $Scope of the Purview policy {$PolicyName} was not found."
                if ($Scope -eq 'Exclusions')
                {
                    throw $message
                }
                Write-Warning -Message $message
                continue
            }
        }
        $resolvedMembers += @{
            Type     = $member.Type
            Identity = $identity
        }
    }

    return , $resolvedMembers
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
    $schemaCachePath = Join-Path -Path $PSScriptRoot -ChildPath '../DscSchemaCache.json'
    [System.Array]$parsedContent = ConvertTo-DSCObject -Content $sourceContent -SchemaCachePath $schemaCachePath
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
    Reads the Microsoft 365 capabilities of a cross-tenant access policy.

.DESCRIPTION
    Returns the users and groups in the resource scopes with their names, and null without any capability.

.PARAMETER Uri
    Specifies the address of the capabilities of the default policy or of a partner.

.OUTPUTS
    System.Object[]

.EXAMPLE
    PS> Get-M365DSCCrossTenantCapability -Uri '/beta/policies/crossTenantAccessPolicy/default/m365Capabilities'

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCCrossTenantCapability
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri
    )

    $capabilities = @()
    $response = Invoke-M365DSCGraphRequest -Uri $Uri -All
    foreach ($capability in $response.value)
    {
        $resourceScopes = @{}
        foreach ($scopeName in @('Included', 'Excluded'))
        {
            $scopes = @()
            foreach ($scope in $capability.inboundAccess.resourceScopes.$scopeName)
            {
                $resourceName = $null
                if ($scope.resourceId -ne 'All' -and $scope.resourceType -eq 'user')
                {
                    $resourceName = Get-M365DSCUserPrincipalNameById -UserId $scope.resourceId
                }
                elseif ($scope.resourceId -ne 'All')
                {
                    $resourceName = Get-M365DSCGroupDisplayNameById -GroupId $scope.resourceId
                }

                if ([System.String]::IsNullOrEmpty($resourceName))
                {
                    $resourceName = $scope.resourceId
                }

                $scopes += @{
                    ResourceIdentifier = $resourceName
                    ResourceType       = $scope.resourceType
                }
            }
            $resourceScopes.Add($scopeName, $scopes)
        }

        $capabilities += @{
            Name          = $capability.name
            InboundAccess = @{
                IsAllowed      = $capability.inboundAccess.isAllowed
                ResourceScopes = $resourceScopes
            }
        }
    }

    # An application without the directory role also receives an empty list
    if ($capabilities.Count -eq 0)
    {
        return $null
    }

    return , $capabilities
}

<#
.SYNOPSIS
    Applies the Microsoft 365 capabilities of a cross-tenant access policy.

.DESCRIPTION
    Creates or updates every capability in the list and removes the current ones that are not in it.

.PARAMETER Uri
    Specifies the address of the capabilities of the default policy or of a partner.

.PARAMETER Capabilities
    Specifies the complete list of capabilities.

.PARAMETER CurrentCapabilities
    Specifies the capabilities returned by Get-M365DSCCrossTenantCapability.

.OUTPUTS
    None. This function doesn't return anything.

.EXAMPLE
    PS> Set-M365DSCCrossTenantCapability -Uri $uri -Capabilities $this.M365Capabilities -CurrentCapabilities $current

.FUNCTIONALITY
    Internal
#>
function Set-M365DSCCrossTenantCapability
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri,

        [Parameter()]
        [System.Object[]]
        $Capabilities = @(),

        [Parameter()]
        [System.Object[]]
        $CurrentCapabilities = @()
    )

    foreach ($currentCapability in $CurrentCapabilities)
    {
        if ($currentCapability.Name -notin $Capabilities.Name)
        {
            Write-Verbose -Message "Removing the capability {$($currentCapability.Name)}"
            $null = Invoke-M365DSCGraphRequest -Uri "$Uri/$($currentCapability.Name)" -Method DELETE
        }
    }

    foreach ($capability in $Capabilities)
    {
        $inboundAccess = @{
            isAllowed = $capability.InboundAccess.IsAllowed
        }

        $resourceScopes = @{}
        foreach ($scopeName in @('included', 'excluded'))
        {
            $configuredScopes = $capability.InboundAccess.ResourceScopes.$scopeName
            if ($null -eq $configuredScopes)
            {
                continue
            }

            $scopes = @()
            $targets = @()
            foreach ($configuredScope in $configuredScopes)
            {
                if ($configuredScope.ResourceIdentifier -eq 'All')
                {
                    $scopes += @{
                        resourceId   = 'All'
                        resourceType = $configuredScope.ResourceType
                    }
                }
                else
                {
                    $targets += @{
                        target     = $configuredScope.ResourceIdentifier
                        targetType = $configuredScope.ResourceType
                    }
                }
            }

            # An exclusion of an allowed capability blocks, an exclusion of a blocked one allows
            $accessType = 'allowed'
            if ($capability.InboundAccess.IsAllowed -eq ($scopeName -eq 'excluded'))
            {
                $accessType = 'blocked'
            }

            $setting = Resolve-M365DSCCrossTenantTarget -Setting @{
                usersAndGroups = @{
                    accessType = $accessType
                    targets    = $targets
                }
            }
            foreach ($target in $setting.usersAndGroups.targets)
            {
                $scopes += @{
                    resourceId   = $target.target
                    resourceType = $target.targetType
                }
            }
            $resourceScopes.Add($scopeName, $scopes)
        }

        if ($resourceScopes.Count -gt 0)
        {
            $inboundAccess.Add('resourceScopes', $resourceScopes)
        }

        $requestParameters = @{
            Uri    = $Uri
            Method = 'POST'
            Body   = @{
                '@odata.type' = "#microsoft.graph.$($capability.Name)"
                inboundAccess = $inboundAccess
            }
        }
        if ($capability.Name -in $CurrentCapabilities.Name)
        {
            $requestParameters.Uri = "$Uri/$($capability.Name)"
            $requestParameters.Method = 'PATCH'
        }

        Write-Verbose -Message "Applying the capability {$($capability.Name)}"
        $null = Invoke-M365DSCGraphRequest @requestParameters
    }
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
    'Confirm-ImportedCmdletIsAvailable',
    'ConvertFrom-M365DSCCustomSecurityAttributeBody',
    'ConvertFrom-M365DSCPolicyLocation',
    'ConvertTo-M365DSCContainsSensitiveInformation',
    'ConvertTo-M365DSCCustomSecurityAttributeBody',
    'ConvertTo-M365DSCPolicyLocation',
    'Get-M365DSCCrossTenantCapability',
    'Get-M365DSCCrossTenantSetting',
    'Get-M365DSCRecipientAddress',
    'Get-M365DSCArrayFromProperty',
    'Get-M365DSCResourceDifferences',
    'Get-M365DSCVerifiedIdAuthorityValue',
    'Get-TeamByName',
    'Invoke-M365DSCDeploymentCommand',
    'Remove-M365DSCMailTipHtml',
    'Remove-NullEntriesFromHashtable',
    'Resolve-M365DSCCrossTenantTarget',
    'Set-M365DSCCrossTenantCapability',
    'Test-M365DSCParameterState',
    'Test-M365DSCRecurrenceIsConfigured',
    'Test-M365DSCTargetResource',
    'Update-M365DSCAuthenticationConfiguration',
    'Update-M365DSCLocationParameter'
)
