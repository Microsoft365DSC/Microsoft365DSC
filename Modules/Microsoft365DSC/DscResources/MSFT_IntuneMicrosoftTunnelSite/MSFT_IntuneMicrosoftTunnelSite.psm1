using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneMicrosoftTunnelSite : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The site''s description (optional)')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name for the site. This property is required when a site is created.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The site''s Internal Network Access Probe URL')]
    [System.String] $InternalNetworkProbeUrl

    [DscProperty()]
    [System.ComponentModel.Description('The display name or id of the Microsoft Tunnel server configuration that is applied to the site. Required when the site is created.')]
    [System.String] $MicrosoftTunnelConfiguration

    [DscProperty()]
    [System.ComponentModel.Description('The site''s public domain name or IP address')]
    [System.String] $PublicAddress

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('The site''s automatic upgrade setting. True for automatic upgrades, false for manual control')]
    [System.Nullable[System.Boolean]] $UpgradeAutomatically

    [DscProperty()]
    [System.ComponentModel.Description('The site''s upgrade window end time of day')]
    [System.String] $UpgradeWindowEndTime

    [DscProperty()]
    [System.ComponentModel.Description('The site''s upgrade window start time of day')]
    [System.String] $UpgradeWindowStartTime

    [DscProperty()]
    [System.ComponentModel.Description('The site''s timezone represented as a minute offset from UTC')]
    [System.Nullable[System.Int32]] $UpgradeWindowUtcOffsetInMinutes

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the site should exist.')]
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
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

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

    [System.String] $Filter

    [IntuneMicrosoftTunnelSite] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneMicrosoftTunnelSite]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Microsoft Tunnel Site with Id {$($this.Id)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDeviceManagementMicrosoftTunnelSite -MicrosoftTunnelSiteId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementMicrosoftTunnelSite `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Microsoft Tunnel Site with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Microsoft Tunnel Site with Id {$($this.Id)}"

            $dateUpgradeWindowEndTime = $null
            if ($null -ne $getValue.UpgradeWindowEndTime)
            {
                $dateUpgradeWindowEndTime = ([System.TimeSpan] $getValue.UpgradeWindowEndTime).ToString()
            }

            $dateUpgradeWindowStartTime = $null
            if ($null -ne $getValue.UpgradeWindowStartTime)
            {
                $dateUpgradeWindowStartTime = ([System.TimeSpan] $getValue.UpgradeWindowStartTime).ToString()
            }

            $tunnelConfiguration = Get-MgBetaDeviceManagementMicrosoftTunnelSiteMicrosoftTunnelConfiguration -MicrosoftTunnelSiteId $getValue.Id -ErrorAction Stop
            $tunnelConfigurationValue = $tunnelConfiguration.DisplayName
            if ($this.MicrosoftTunnelConfiguration -eq $tunnelConfiguration.Id)
            {
                $tunnelConfigurationValue = $tunnelConfiguration.Id
            }

            $result = @{
                Description                     = $getValue.Description
                DisplayName                     = $getValue.DisplayName
                Id                              = $getValue.Id
                InternalNetworkProbeUrl         = $getValue.InternalNetworkProbeUrl
                MicrosoftTunnelConfiguration    = $tunnelConfigurationValue
                PublicAddress                   = $getValue.PublicAddress
                RoleScopeTagIds                 = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                UpgradeAutomatically            = $getValue.UpgradeAutomatically
                UpgradeWindowEndTime            = $dateUpgradeWindowEndTime
                UpgradeWindowStartTime          = $dateUpgradeWindowStartTime
                UpgradeWindowUtcOffsetInMinutes = $getValue.UpgradeWindowUtcOffsetInMinutes
                Ensure                          = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Intune Microsoft Tunnel Site with Id {$($this.Id)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            if ($boundParameters.ContainsKey('RoleScopeTagIds'))
            {
                $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
            }

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Remove('MicrosoftTunnelConfiguration') | Out-Null

            $tunnelConfigurationId = $this.MicrosoftTunnelConfiguration
            $isSpecified = -not [System.String]::IsNullOrEmpty($this.MicrosoftTunnelConfiguration)
            $isId = [System.Guid]::TryParse($this.MicrosoftTunnelConfiguration, [ref] [System.Guid]::Empty)
            if ($this.Ensure -eq 'Present' -and $isSpecified -and -not $isId)
            {
                $tunnelConfigurations = @(Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration -Filter "displayName eq '$($this.MicrosoftTunnelConfiguration -replace "'", "''")'" -ErrorAction Stop)
                if ($tunnelConfigurations.Count -ne 1)
                {
                    throw "Found $($tunnelConfigurations.Count) Microsoft Tunnel configurations with the display name {$($this.MicrosoftTunnelConfiguration)} for the Intune Microsoft Tunnel Site {$($this.DisplayName)}."
                }
                $tunnelConfigurationId = $tunnelConfigurations[0].Id
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Microsoft Tunnel Site with Id {$($this.Id)}"

                $createParameters = $boundParameters
                $createParameters.microsoftTunnelConfiguration = @{
                    id = $tunnelConfigurationId
                }

                New-MgBetaDeviceManagementMicrosoftTunnelSite -BodyParameter $createParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Microsoft Tunnel Site with Id {$($this.Id)}"

                $updateParameters = $boundParameters

                Update-MgBetaDeviceManagementMicrosoftTunnelSite -MicrosoftTunnelSiteId $currentInstance.Id -BodyParameter $updateParameters | Out-Null

                if ($isSpecified -and $this.MicrosoftTunnelConfiguration -ne $currentInstance.MicrosoftTunnelConfiguration)
                {
                    $reference = @{
                        '@odata.id' = "$((Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl)beta/deviceManagement/microsoftTunnelConfigurations('$tunnelConfigurationId')"
                    }
                    Invoke-M365DSCGraphRequest -Method PUT `
                        -Uri "/beta/deviceManagement/microsoftTunnelSites/$($currentInstance.Id)/microsoftTunnelConfiguration/`$ref" `
                        -Body ($reference | ConvertTo-Json) `
                        -ErrorAction Stop | Out-Null
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Microsoft Tunnel Site with Id {$($this.Id)}"

                Remove-MgBetaDeviceManagementMicrosoftTunnelSite -MicrosoftTunnelSiteId $currentInstance.Id | Out-Null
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

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaDeviceManagementMicrosoftTunnelSite -All -Filter $this.Filter -ErrorAction Stop
    }
}
