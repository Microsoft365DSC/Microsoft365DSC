using module ..\_Base\M365DSCResourceBase.psm1
using module ..\_Base\M365DSCComplexTypes.psm1

[DscResource()]
class IntuneVPNConfigurationPolicyAndroidWork : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Id of the Intune policy.')]
    [System.String] $Id

    [DscProperty(Key)]
    [System.ComponentModel.Description('Display name of the Intune policy.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Description of the Intune policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Authentication method. Inherited from vpnConfiguration. Possible values are: certificate, usernameAndPassword, sharedSecret, derivedCredential, azureAD.')]
    [ValidateSet('certificate', 'usernameAndPassword', 'sharedSecret', 'derivedCredential', 'azureAD')]
    [System.String] $authenticationMethod

    [DscProperty()]
    [System.ComponentModel.Description('Connection name displayed to the user.')]
    [System.String] $connectionName

    [DscProperty()]
    [System.ComponentModel.Description('Role when connection type is set to Pulse Secure. Inherited from vpnConfiguration.')]
    [System.String] $role

    [DscProperty()]
    [System.ComponentModel.Description('Realm when connection type is set to Pulse Secure. Inherited from vpnConfiguration.')]
    [System.String] $realm

    [DscProperty()]
    [System.ComponentModel.Description('Fingerprint is a string that will be used to verify the VPN server can be trusted, which is only applicable when connection type is Check Point Capsule VPN.')]
    [System.String] $fingerprint

    [DscProperty()]
    [System.ComponentModel.Description('VPN Server on the network. Make sure end users can access this network location.')]
    [MSFT_MicrosoftGraphvpnServer[]] $servers

    [DscProperty()]
    [System.ComponentModel.Description('Connection type. Possible values are: ciscoAnyConnect, pulseSecure, f5EdgeClient, dellSonicWallMobileConnect, checkPointCapsuleVpn, citrix, microsoftTunnel, netMotionMobility, microsoftProtect.')]
    [ValidateSet('ciscoAnyConnect', 'pulseSecure', 'f5EdgeClient', 'dellSonicWallMobileConnect', 'checkPointCapsuleVpn', 'citrix', 'microsoftTunnel', 'netMotionMobility', 'microsoftProtect', 'paloAltoGlobalProtect')]
    [System.String] $connectionType

    [DscProperty()]
    [System.ComponentModel.Description('Proxy Server.')]
    [MSFT_MicrosoftvpnProxyServer[]] $proxyServer

    [DscProperty()]
    [System.ComponentModel.Description('Targeted App package IDs.')]
    [System.String[]] $targetedPackageIds

    [DscProperty()]
    [System.ComponentModel.Description('Targeted mobile apps. This collection can contain a maximum of 500 elements.')]
    [MSFT_targetedMobileApps[]] $targetedMobileApps

    [DscProperty()]
    [System.ComponentModel.Description('Whether or not to enable always-on VPN connection.')]
    [System.Nullable[System.Boolean]] $alwaysOn

    [DscProperty()]
    [System.ComponentModel.Description('If always-on VPN connection is enabled, whether or not to lock network traffic when that VPN is disconnected.')]
    [System.Nullable[System.Boolean]] $alwaysOnLockdown

    [DscProperty()]
    [System.ComponentModel.Description('List of app package names that will be able to access the network directly when VPN is in lockdown mode but not connected.')]
    [System.String[]] $lockdownExclusionList

    [DscProperty()]
    [System.ComponentModel.Description('Microsoft Tunnel site ID.')]
    [System.String] $microsoftTunnelSiteId

    [DscProperty()]
    [System.ComponentModel.Description('List of hosts to exclude using the proxy on connections for. These hosts can use wildcards such as *.example.com.')]
    [System.String[]] $proxyExclusionList

    [DscProperty()]
    [System.ComponentModel.Description('Custom data to define key/value pairs specific to a VPN provider. This collection can contain a maximum of 25 elements.')]
    [MSFT_customData[]] $customData

    [DscProperty()]
    [System.ComponentModel.Description('Custom data to define key/value pairs specific to a VPN provider. This collection can contain a maximum of 25 elements.')]
    [MSFT_customKeyValueData[]] $customKeyValueData

    [DscProperty()]
    [System.ComponentModel.Description('Identity certificate for client authentication when authentication method is certificate.')]
    [System.String] $identityCertificate

    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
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

    [IntuneVPNConfigurationPolicyAndroidWork] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneVPNConfigurationPolicyAndroidWork]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune VPN Configuration Policy for Android Work with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [string]::IsNullOrWhiteSpace($this.Id))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration -All -Filter "Id eq '$($this.Id)'" -ErrorAction SilentlyContinue
                }

                #region resource generator code
                if ($null -eq $getValue)
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration -All -Filter "DisplayName eq '$($this.Displayname -replace "'", "''")' and isof('microsoft.graph.androidWorkProfileVpnConfiguration')" -ErrorAction SilentlyContinue
                }
                #endregion

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune VPN Configuration Policy for Android Work with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            $resolvedId = $getValue.Id

            Write-Verbose -Message "Found the Intune VPN Configuration Policy for Android Work with Id {$($resolvedId)} and DisplayName {$($this.DisplayName)}"

            $results = @{
                #region resource generator code
                Id                    = $getValue.Id
                Description           = $getValue.Description
                DisplayName           = $getValue.DisplayName
                RoleScopeTagIds       = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                authenticationMethod  = $getValue.authenticationMethod
                connectionName        = $getValue.connectionName
                role                  = $getValue.role
                realm                 = $getValue.realm
                fingerprint           = $getValue.fingerprint
                servers               = $this.GetComplexValue($getValue, 'servers')
                connectionType        = $getValue.connectionType
                proxyServer           = $this.GetComplexValue($getValue, 'proxyServer')
                targetedPackageIds    = $getValue.targetedPackageIds
                targetedMobileApps    = $this.GetComplexValue($getValue, 'targetedMobileApps')
                alwaysOn              = $getValue.alwaysOn
                alwaysOnLockdown      = $getValue.alwaysOnLockdown
                lockdownExclusionList = $getValue.lockdownExclusionList
                microsoftTunnelSiteId = $getValue.microsoftTunnelSiteId
                proxyExclusionList    = $getValue.proxyExclusionList
                customData            = $this.GetComplexValue($getValue, 'customData')
                customKeyValueData    = $this.GetComplexValue($getValue, 'customKeyValueData')
                identityCertificate   = Get-M365DSCIntuneCertificateName -PolicyId $getValue.Id -ODataType 'microsoft.graph.androidWorkProfileVpnConfiguration' -Name 'identityCertificate' -DesiredValues $this.identityCertificate
                Ensure                = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementDeviceConfigurationAssignment -DeviceConfigurationId $Results.Id
            }
            $results.Add('Assignments', $assignmentResult)

            return $this.AsResult($results)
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

        Write-Verbose -Message "Setting configuration of the Intune VPN Configuration Policy for Android Work with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($boundParameters.ContainsKey('RoleScopeTagIds'))
        {
            $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
        }

        if ($boundParameters.ContainsKey('proxyServer'))
        {
            $boundParameters.Remove('proxyServer') | Out-Null
            if ($this.proxyServer.Count -gt 0)
            {
                $boundParameters.Add('proxyServer', $this.proxyServer[0])
            }
        }

        $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters

        $certificateTypes = @(
            '#microsoft.graph.androidWorkProfilePkcsCertificateProfile'
            '#microsoft.graph.androidWorkProfileScepCertificateProfile'
        )
        $certificateIds = @{}
        if ($this.Ensure -eq 'Present' -and $boundParameters.ContainsKey('identityCertificate'))
        {
            $certificateIds['identityCertificate'] = Resolve-M365DSCIntuneCertificateId -Certificate $this.identityCertificate -ODataType $certificateTypes
        }
        $boundParameters.Remove('identityCertificate') | Out-Null

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Intune VPN Configuration Policy for Android Work with DisplayName {$($this.DisplayName)}"
            $createParameters = $boundParameters
            $createParameters.Remove('Assignments') | Out-Null
            $createParameters.Remove('Id') | Out-Null

            #region resource generator code
            $createParameters.Add('@odata.type', '#microsoft.graph.androidWorkProfileVpnConfiguration')
            $createParameters += ConvertTo-M365DSCIntuneCertificateBinding -CertificateIds $certificateIds
            $policy = New-MgBetaDeviceManagementDeviceConfiguration -BodyParameter $createParameters
            $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments

            if ($policy.id)
            {
                Update-DeviceConfigurationPolicyAssignment -DeviceConfigurationPolicyId $policy.id `
                    -Targets $assignmentsHash `
                    -Repository 'deviceManagement/deviceConfigurations'
            }
            #endregion
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Intune VPN Configuration Policy for Android Work with DisplayName {$($this.DisplayName)}"

            $updateParameters = $boundParameters
            $updateParameters.Remove('Assignments') | Out-Null
            $updateParameters.Remove('Id') | Out-Null

            #region resource generator code
            $updateParameters.Add('@odata.type', '#microsoft.graph.androidWorkProfileVpnConfiguration')
            Update-MgBetaDeviceManagementDeviceConfiguration -BodyParameter $updateParameters `
                -DeviceConfigurationId $currentInstance.Id
            Update-M365DSCIntuneCertificateReference -PolicyId $currentInstance.Id `
                -ODataType 'microsoft.graph.androidWorkProfileVpnConfiguration' `
                -CertificateIds $certificateIds
            if ($this.GetBoundParameters().ContainsKey('Assignments'))
            {
                $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                Update-DeviceConfigurationPolicyAssignment -DeviceConfigurationPolicyId $currentInstance.id `
                    -Targets $assignmentsHash `
                    -Repository 'deviceManagement/deviceConfigurations'
            }
            #endregion
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Intune VPN Configuration Policy for Android Work with DisplayName {$($this.DisplayName)}"
            #region resource generator code
            Remove-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $currentInstance.Id
            #endregion
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCExportCachedCollection -Collection 'deviceConfigurations' `
            -ODataType 'microsoft.graph.androidWorkProfileVpnConfiguration' `
            -Filter $this.Filter
    }

    hidden [System.String[]] GetOmittedEmptyProperties()
    {
        return @('proxyServer')
    }
}
