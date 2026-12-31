using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneMicrosoftTunnelConfiguration : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Additional settings that may be applied to the server')]
    [MSFT_MicrosoftGraphKeyValuePair2[]] $AdvancedSettings

    [DscProperty()]
    [System.ComponentModel.Description('The Default Domain appendix that will be used by the clients')]
    [System.String] $DefaultDomainSuffix

    [DscProperty()]
    [System.ComponentModel.Description('The configuration''s description (optional)')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('When DisableUdpConnections is set, the clients and VPN server will not use DTLS connections to transfer data.')]
    [System.Nullable[System.Boolean]] $DisableUdpConnections

    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name for the server configuration. This property is required when a server is created.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The DNS servers that will be used by the clients')]
    [System.String[]] $DnsServers

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The port that both TCP and UPD will listen over on the server')]
    [System.Nullable[System.Int32]] $ListenPort

    [DscProperty()]
    [System.ComponentModel.Description('The IPv4 subnet that will be used to allocate virtual address for the clients')]
    [System.String] $Network

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Subsets of the routes that will not be routed by the server')]
    [System.String[]] $RouteExcludes

    [DscProperty()]
    [System.ComponentModel.Description('The routes that will be routed by the server')]
    [System.String[]] $RouteIncludes

    [DscProperty()]
    [System.ComponentModel.Description('The domains that will be resolved using the provided dns servers')]
    [System.String[]] $SplitDNS

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the configuration should exist.')]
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

    [IntuneMicrosoftTunnelConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneMicrosoftTunnelConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Microsoft Tunnel Configuration with Id {$($this.Id)}"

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
                    $getValue = Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MicrosoftTunnelConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Microsoft Tunnel Configuration with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Microsoft Tunnel Configuration with Id {$($this.Id)}"

            $result = @{
                AdvancedSettings      = $this.GetComplexValue($getValue, 'AdvancedSettings')
                DefaultDomainSuffix   = $getValue.DefaultDomainSuffix
                Description           = $getValue.Description
                DisableUdpConnections = $getValue.DisableUdpConnections
                DisplayName           = $getValue.DisplayName
                DnsServers            = $getValue.DnsServers
                Id                    = $getValue.Id
                ListenPort            = $getValue.ListenPort
                Network               = $getValue.Network
                RoleScopeTagIds       = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                RouteExcludes         = $getValue.RouteExcludes
                RouteIncludes         = $getValue.RouteIncludes
                SplitDNS              = $getValue.SplitDNS
                Ensure                = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Intune Microsoft Tunnel Configuration with Id {$($this.Id)}"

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

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Microsoft Tunnel Configuration with Id {$($this.Id)}"

                $createParameters = $boundParameters
                # The service requires the advanced settings, an empty list is accepted.
                if (-not $createParameters.ContainsKey('AdvancedSettings'))
                {
                    $createParameters.advancedSettings = @()
                }

                New-MgBetaDeviceManagementMicrosoftTunnelConfiguration -BodyParameter $createParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Microsoft Tunnel Configuration with Id {$($this.Id)}"

                $updateParameters = $boundParameters

                Update-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MicrosoftTunnelConfigurationId $currentInstance.Id -BodyParameter $updateParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Microsoft Tunnel Configuration with Id {$($this.Id)}"

                Remove-MgBetaDeviceManagementMicrosoftTunnelConfiguration -MicrosoftTunnelConfigurationId $currentInstance.Id | Out-Null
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
        return Get-MgBetaDeviceManagementMicrosoftTunnelConfiguration -All -Filter $this.Filter -ErrorAction Stop
    }
}

class MSFT_MicrosoftGraphKeyValuePair2
{
    [DscProperty()]
    [System.ComponentModel.Description('Name for this key-value pair')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Value for this key-value pair')]
    [System.String] $Value
}
