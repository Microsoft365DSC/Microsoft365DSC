using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCFeatureConfiguration : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies the unique name for the feature configuration. The maximum length is 64 characters.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The Comment parameter specifies an optional comment.')]
    [System.String] $Comment

    [DscProperty()]
    [System.ComponentModel.Description('The Mode parameter specifies feature configuration mode. Valid values are Enable and Disable. Required when the policy is created.')]
    [ValidateSet('Enable', 'Disable')]
    [System.String] $Mode

    [DscProperty()]
    [System.ComponentModel.Description('The activities that the collection policy detects, for example UploadText, DownloadText or FileCreated. The supported values depend on the enforcement planes.')]
    [System.String[]] $Activities

    [DscProperty()]
    [System.ComponentModel.Description('The enforcement planes on which the collection policy detects activities. Possible values are Application, Browser, CopilotExperiences, Devices and Network.')]
    [ValidateSet('Application', 'Browser', 'CopilotExperiences', 'Devices', 'Network')]
    [System.String[]] $EnforcementPlanes

    [DscProperty()]
    [System.ComponentModel.Description('The names or ids of the sensitive information types that the collection policy detects. For all supported classifiers, use All.')]
    [System.String[]] $SensitiveTypeIds

    [DscProperty()]
    [System.ComponentModel.Description('The names or ids of the sensitive information types that the collection policy excludes when SensitiveTypeIds is All.')]
    [System.String[]] $ExcludedSensitiveTypeIds

    [DscProperty()]
    [System.ComponentModel.Description('The file extensions that the collection policy detects on devices, for example pdf.')]
    [System.String[]] $FileExtensions

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether the collection policy captures the content of the detected activities, such as AI prompts and responses.')]
    [System.Nullable[System.Boolean]] $IsIngestionEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The locations parameter specifies where the feature configuration applies.')]
    [MSFT_SCFeatureConfigurationLocation[]] $Locations

    [DscProperty()]
    [System.ComponentModel.Description('The PolicyRBACScopes parameter specifies the administrative units to assign to the policy. A valid value is the display name or the Microsoft Entra ObjectID (GUID value) of the administrative unit.')]
    [System.String[]] $PolicyRBACScopes

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the collection policy should exist.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Entra ID tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword')]
    [System.Management.Automation.PSCredential] $CertificatePassword

    [DscProperty()]
    [System.ComponentModel.Description('Path to certificate used in service principal usually a PFX file.')]
    [System.String] $CertificatePath

    [DscProperty()]
    [System.ComponentModel.Description('Managed ID being used for authentication.')]
    [System.Nullable[System.Boolean]] $ManagedIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [SCFeatureConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCFeatureConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview Collection Policy with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = Get-FeatureConfiguration -FeatureScenario KnowYourData -ErrorAction Stop |
                    Where-Object -FilterScript { $_.Name -eq $this.Name -and $_.Mode -ne 'PendingDeletion' }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Purview Collection Policy with Name {$($this.Name)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Purview Collection Policy with Name {$($this.Name)}"

            $scenarioConfig = $getValue.ScenarioConfig | ConvertFrom-Json

            $policyRBACScopesValue = @()
            if ($getValue.PolicyRBACScopes.Count -gt 0)
            {
                $null = $this.Connect('MicrosoftGraph')
                $policyRBACScopesValue = Resolve-M365DSCAdministrativeUnitName -CurrentValues $getValue.PolicyRBACScopes -DesiredValues $this.PolicyRBACScopes
            }

            $result = @{
                Name                     = $getValue.Name
                Comment                  = $getValue.Comment
                Mode                     = $getValue.Mode
                Activities               = $scenarioConfig.Activities
                EnforcementPlanes        = $scenarioConfig.EnforcementPlanes
                SensitiveTypeIds         = $this.ConvertFromSensitiveTypeIds($scenarioConfig.SensitiveTypeIds, $this.SensitiveTypeIds)
                ExcludedSensitiveTypeIds = $this.ConvertFromSensitiveTypeIds($scenarioConfig.ExcludedSensitiveTypeIds, $this.ExcludedSensitiveTypeIds)
                FileExtensions           = $scenarioConfig.FileExtensions
                IsIngestionEnabled       = $scenarioConfig.IsIngestionEnabled
                Locations                = $this.ConvertFromPolicyLocations($getValue.Locations)
                PolicyRBACScopes         = $policyRBACScopesValue
                Ensure                   = 'Present'
            }

            return $this.AsResult($result)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Purview Collection Policy with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('SecurityComplianceCenter')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            if ($this.Ensure -eq 'Present')
            {
                # The service replaces the whole scenario configuration with every update.
                $scenarioConfig = @{}
                if ($currentInstance.Ensure -eq 'Present')
                {
                    $currentPolicy = Get-FeatureConfiguration -Identity $this.Name -FeatureScenario KnowYourData -ErrorAction Stop
                    $scenarioConfig = $currentPolicy.ScenarioConfig | ConvertFrom-Json -AsHashtable
                }
                foreach ($propertyName in @('Activities', 'EnforcementPlanes', 'FileExtensions', 'IsIngestionEnabled'))
                {
                    if ($boundParameters.ContainsKey($propertyName))
                    {
                        $scenarioConfig[$propertyName] = $boundParameters[$propertyName]
                        $boundParameters.Remove($propertyName) | Out-Null
                    }
                }
                foreach ($propertyName in @('SensitiveTypeIds', 'ExcludedSensitiveTypeIds'))
                {
                    if ($boundParameters.ContainsKey($propertyName))
                    {
                        $scenarioConfig[$propertyName] = $this.ConvertToSensitiveTypeIds($boundParameters[$propertyName], $propertyName)
                        $boundParameters.Remove($propertyName) | Out-Null
                    }
                }
                $boundParameters.ScenarioConfig = ConvertTo-Json -InputObject $scenarioConfig -Compress

                if ($boundParameters.ContainsKey('Locations'))
                {
                    $boundParameters.Locations = $this.ConvertToPolicyLocations($currentInstance)
                }

                if ($boundParameters.ContainsKey('PolicyRBACScopes'))
                {
                    $null = $this.Connect('MicrosoftGraph')
                    $boundParameters.PolicyRBACScopes = Resolve-M365DSCAdministrativeUnitId -Values $this.PolicyRBACScopes
                }
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Purview Collection Policy with Name {$($this.Name)}"

                $createParameters = $boundParameters
                $createParameters.FeatureScenario = 'KnowYourData'

                New-FeatureConfiguration @createParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Purview Collection Policy with Name {$($this.Name)}"

                $updateParameters = $boundParameters
                $updateParameters.Remove('Name') | Out-Null
                $updateParameters.Identity = $this.Name

                Set-FeatureConfiguration @updateParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Purview Collection Policy with Name {$($this.Name)}"

                Remove-FeatureConfiguration -Identity $this.Name -Confirm:$false | Out-Null
            }
        }
        catch
        {
            $this.LogError($_, 'Error updating data:')

            throw
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'SecurityComplianceCenter'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-FeatureConfiguration -FeatureScenario KnowYourData -ErrorAction Stop | Where-Object -Property Mode -NE 'PendingDeletion'
    }

    hidden [System.String[]] ConvertFromSensitiveTypeIds([System.String[]] $TypeIds, [System.String[]] $DesiredValues)
    {
        $sensitiveTypeNames = @()
        foreach ($typeId in $TypeIds)
        {
            $sensitiveTypeName = $typeId
            if ($typeId -ne 'All' -and $typeId -notin $DesiredValues)
            {
                if ($null -eq $this.ResourceCache['SensitiveInformationTypes'])
                {
                    $this.ResourceCache['SensitiveInformationTypes'] = Get-DlpSensitiveInformationType -ErrorAction Stop
                }
                $sensitiveType = $this.ResourceCache['SensitiveInformationTypes'] | Where-Object -Property Id -EQ $typeId
                if ($null -ne $sensitiveType)
                {
                    $sensitiveTypeName = $sensitiveType.Name
                }
            }
            $sensitiveTypeNames += $sensitiveTypeName
        }

        return $sensitiveTypeNames
    }

    hidden [System.String[]] ConvertToSensitiveTypeIds([System.String[]] $Types, [System.String] $PropertyName)
    {
        $resolvedTypeIds = @()
        foreach ($typeName in $Types)
        {
            $sensitiveTypeId = $typeName
            if ($typeName -ne 'All' -and -not [System.Guid]::TryParse($typeName, [ref] [System.Guid]::Empty))
            {
                $sensitiveType = Get-DlpSensitiveInformationType -Identity $typeName -ErrorAction Stop
                if ($null -eq $sensitiveType)
                {
                    $message = "Sensitive information type {$typeName} in $PropertyName of the Purview Collection Policy {$($this.Name)} was not found."
                    if ($PropertyName -eq 'ExcludedSensitiveTypeIds')
                    {
                        throw $message
                    }
                    Write-Warning -Message $message
                    continue
                }
                $sensitiveTypeId = $sensitiveType.Id
            }
            $resolvedTypeIds += $sensitiveTypeId
        }

        return $resolvedTypeIds
    }

    hidden [System.Object[]] ConvertFromPolicyLocations([System.String] $PolicyLocations)
    {
        if ([System.String]::IsNullOrEmpty($PolicyLocations))
        {
            return $null
        }

        $desiredIdentities = @($this.Locations.Inclusions.Identity) + @($this.Locations.Exclusions.Identity)
        $convertedLocations = @()
        $serviceLocations = $PolicyLocations | ConvertFrom-Json
        foreach ($policyLocation in $serviceLocations)
        {
            $convertedLocation = @{
                Workload = $policyLocation.Workload
                Location = $policyLocation.Location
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

        return $convertedLocations
    }

    hidden [System.String] ConvertToPolicyLocations([System.Collections.Hashtable] $CurrentInstance)
    {
        $convertedLocations = @()
        foreach ($policyLocation in $this.Locations)
        {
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

            if ($CurrentInstance.Ensure -eq 'Absent')
            {
                $convertedLocation.Add('Inclusions', @($this.ResolveLocationMembers($policyLocation.Inclusions, 'Inclusions')))
                if ($policyLocation.Exclusions.Length -gt 0)
                {
                    $convertedLocation.Add('Exclusions', @($this.ResolveLocationMembers($policyLocation.Exclusions, 'Exclusions')))
                }
                $convertedLocations += $convertedLocation
                continue
            }

            $currentLocation = $CurrentInstance.Locations | Where-Object -FilterScript {
                $_.Workload -eq $policyLocation.Workload -and $_.Location -eq $policyLocation.Location
            }
            foreach ($scope in @('Inclusions', 'Exclusions'))
            {
                $desiredKeys = @()
                foreach ($member in $policyLocation.$scope)
                {
                    $desiredKeys += "$($member.Type)|$($member.Identity)"
                }
                $toRemove = $currentLocation.$scope | Where-Object -FilterScript { "$($_.Type)|$($_.Identity)" -notin $desiredKeys }
                if ($policyLocation.$scope.Length -gt 0)
                {
                    $convertedLocation.Add("Add$scope", @($this.ResolveLocationMembers($policyLocation.$scope, $scope)))
                }
                if ($null -ne $toRemove -and $null -ne $policyLocation.$scope)
                {
                    $convertedLocation.Add("Remove$scope", @($this.ResolveLocationMembers($toRemove, $scope)))
                }
            }
            $convertedLocations += $convertedLocation
        }

        if ($CurrentInstance.Ensure -eq 'Present')
        {
            $desiredLocations = @()
            foreach ($policyLocation in $this.Locations)
            {
                $desiredLocations += "$($policyLocation.Workload)|$($policyLocation.Location)"
            }
            foreach ($currentLocation in $CurrentInstance.Locations)
            {
                if ("$($currentLocation.Workload)|$($currentLocation.Location)" -in $desiredLocations)
                {
                    continue
                }

                $convertedLocation = @{
                    Workload         = $currentLocation.Workload
                    Location         = $currentLocation.Location
                    RemoveInclusions = @($this.ResolveLocationMembers($currentLocation.Inclusions, 'Inclusions'))
                }
                if ($currentLocation.Exclusions.Length -gt 0)
                {
                    $convertedLocation.Add('RemoveExclusions', @($this.ResolveLocationMembers($currentLocation.Exclusions, 'Exclusions')))
                }
                $convertedLocations += $convertedLocation
            }
        }

        return ConvertTo-Json -InputObject $convertedLocations -Depth 5 -Compress
    }

    hidden [System.Object[]] ResolveLocationMembers([System.Object[]] $Members, [System.String] $Scope)
    {
        $resolvedMembers = @()
        foreach ($member in $Members)
        {
            $identity = $member.Identity
            $isId = [System.Guid]::TryParse($identity, [ref] [System.Guid]::Empty)
            if ($member.Type -eq 'Group' -and -not $isId)
            {
                $null = $this.Connect('MicrosoftGraph')
                $identity = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $member.Identity
                if ($null -eq $identity)
                {
                    $message = "Group {$($member.Identity)} in $Scope of the Purview Collection Policy {$($this.Name)} was not found."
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

        return $resolvedMembers
    }
}

class MSFT_SCFeatureConfigurationLocation
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('What the collection policy applies to. Possible values are Applications and EndpointDevices.')]
    [ValidateSet('Applications', 'EndpointDevices')]
    [System.String] $Workload

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The id of the application or the application group. For Microsoft Copilot, use the value 52655. For devices, use an empty value.')]
    [System.String] $Location

    [DscProperty()]
    [System.ComponentModel.Description('The source of the location, for example SaaS or PurviewConfig. Not used for devices.')]
    [System.String] $LocationSource

    [DscProperty()]
    [System.ComponentModel.Description('The type of the location. Use Individual for an application and Group for an application group. Not used for devices.')]
    [ValidateSet('Individual', 'Group')]
    [System.String] $LocationType

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Who the collection policy applies to.')]
    [MSFT_SCFeatureConfigurationLocationMember[]] $Inclusions

    [DscProperty()]
    [System.ComponentModel.Description('Exclude groups or users from the scope of this collection policy.')]
    [MSFT_SCFeatureConfigurationLocationMember[]] $Exclusions
}

class MSFT_SCFeatureConfigurationLocationMember
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The email address of the user or the display name of the group. For the entire tenant, use All. An id is accepted as well.')]
    [System.String] $Identity

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the member. Use IndividualResource for a user.')]
    [ValidateSet('Group', 'IndividualResource', 'Tenant')]
    [System.String] $Type
}
