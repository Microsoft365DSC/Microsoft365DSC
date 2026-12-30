using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Key of the entity.')]
    [System.String] $Id

    [DscProperty(Key)]
    [System.ComponentModel.Description('Admin provided name of the device configuration.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Admin provided description of the Device Configuration.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Connect automatically when this network is in range. Setting this to true will skip the user prompt and automatically connect the device to Wi-Fi network.')]
    [System.Nullable[System.Boolean]] $ConnectAutomatically

    [DscProperty()]
    [System.ComponentModel.Description('When set to true, this profile forces the device to connect to a network that doesn''t broadcast its SSID to all devices.')]
    [System.Nullable[System.Boolean]] $ConnectWhenNetworkNameIsHidden

    [DscProperty()]
    [System.ComponentModel.Description('The MAC address randomization mode for Android device Wi-Fi configuration. Possible values include automatic and hardware. Default value is automatic.')]
    [ValidateSet('automatic', 'hardware')]
    [System.String] $MacAddressRandomizationMode

    [DscProperty()]
    [System.ComponentModel.Description('Network Name.')]
    [System.String] $NetworkName

    [DscProperty()]
    [System.ComponentModel.Description('This is the pre-shared key for WPA Personal Wi-Fi network.')]
    [System.String] $PreSharedKey

    [DscProperty()]
    [System.ComponentModel.Description('This is the pre-shared key for WPA Personal Wi-Fi network.')]
    [System.Nullable[System.Boolean]] $PreSharedKeyIsSet

    [DscProperty()]
    [System.ComponentModel.Description('Specify the proxy server configuration script URL.')]
    [System.String] $ProxyAutomaticConfigurationUrl

    [DscProperty()]
    [System.ComponentModel.Description('List of hosts to exclude using the proxy on connections for. These hosts can use wildcards such as *.example.com.')]
    [System.String] $ProxyExclusionList

    [DscProperty()]
    [System.ComponentModel.Description('Specify the proxy server IP address. Android documentation does not specify IPv4 or IPv6. For example: 192.168.1.1.')]
    [System.String] $ProxyManualAddress

    [DscProperty()]
    [System.ComponentModel.Description('Specify the proxy server port.')]
    [System.Nullable[System.UInt32]] $ProxyManualPort

    [DscProperty()]
    [System.ComponentModel.Description('Specify the proxy setting for Wi-Fi configuration. Possible values include none, manual, and automatic.')]
    [ValidateSet('none', 'manual', 'automatic')]
    [System.String] $ProxySettings

    [DscProperty()]
    [System.ComponentModel.Description('This is the name of the Wi-Fi network that is broadcast to all devices.')]
    [System.String] $Ssid

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether Wi-Fi endpoint uses an EAP based security type.')]
    [ValidateSet('open', 'wep', 'wpaPersonal', 'wpaEnterprise')]
    [System.String] $WiFiSecurityType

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

    [IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Basic Wifi Configuration Policy for Android Enterprise Device Owner with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $typeFilter = "isof('microsoft.graph.androidDeviceOwnerWiFiConfiguration') and not isof('microsoft.graph.androidDeviceOwnerEnterpriseWiFiConfiguration')"
                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration -All -Filter "Id eq '$($this.Id)' and $typeFilter" -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    $nameFilter = "DisplayName eq '$($this.DisplayName -replace "'", "''")'"
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration -All -Filter "$nameFilter and $typeFilter"
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Basic Wifi Configuration Policy for Android Enterprise Device Owner with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }
            $resolvedId = $getValue.Id

            Write-Verbose -Message "Found the Intune Basic Wifi Configuration Policy for Android Enterprise Device Owner with Id {$($resolvedId)} and DisplayName {$($this.DisplayName)}"
            $results = @{
                Id                             = $getValue.Id
                Description                    = $getValue.Description
                DisplayName                    = $getValue.DisplayName
                RoleScopeTagIds                = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                ConnectAutomatically           = $getValue.connectAutomatically
                ConnectWhenNetworkNameIsHidden = $getValue.connectWhenNetworkNameIsHidden
                MacAddressRandomizationMode    = $getValue.macAddressRandomizationMode
                NetworkName                    = $getValue.networkName
                PreSharedKey                   = $getValue.preSharedKey
                PreSharedKeyIsSet              = $getValue.preSharedKeyIsSet
                ProxyAutomaticConfigurationUrl = $getValue.proxyAutomaticConfigurationUrl
                ProxyExclusionList             = $getValue.proxyExclusionList
                ProxyManualAddress             = $getValue.proxyManualAddress
                ProxyManualPort                = $getValue.proxyManualPort
                ProxySettings                  = $getValue.proxySettings
                Ssid                           = $getValue.ssid
                WiFiSecurityType               = $getValue.wiFiSecurityType
                Ensure                         = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementDeviceConfigurationAssignment -DeviceConfigurationId $resolvedId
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

        Write-Verbose -Message "Setting configuration of the Intune Basic Wifi Configuration Policy for Android Enterprise Device Owner with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $boundParameters.Remove('Assignments') | Out-Null
        $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters

        if ($boundParameters.ContainsKey('RoleScopeTagIds'))
        {
            $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
        }

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Intune Basic Wifi Configuration Policy for Android Enterprise Device Owner with DisplayName {$($this.DisplayName)}"
            $createParameters = $boundParameters
            $createParameters.Remove('Id') | Out-Null

            $createParameters.Add('@odata.type', '#microsoft.graph.androidDeviceOwnerWiFiConfiguration')
            $policy = New-MgBetaDeviceManagementDeviceConfiguration -BodyParameter $createParameters
            $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments

            if ($policy.id)
            {
                Update-DeviceConfigurationPolicyAssignment -DeviceConfigurationPolicyId $policy.id `
                    -Targets $assignmentsHash `
                    -Repository 'deviceManagement/deviceConfigurations'
            }
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Intune Basic Wifi Configuration Policy for Android Enterprise Device Owner with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"
            $updateParameters = $boundParameters
            $updateParameters.Remove('Id') | Out-Null

            # Graph rejects proxy values that belong to a different proxy setting
            if ($updateParameters.ContainsKey('ProxySettings'))
            {
                $proxyProperties = @{
                    proxyAutomaticConfigurationUrl = 'automatic'
                    proxyExclusionList             = 'manual'
                    proxyManualAddress             = 'manual'
                    proxyManualPort                = 'manual'
                }
                foreach ($proxyProperty in $proxyProperties.Keys)
                {
                    $isOtherSetting = $proxyProperties[$proxyProperty] -ne $this.ProxySettings
                    if ($isOtherSetting -and [System.String]::IsNullOrEmpty($updateParameters[$proxyProperty]))
                    {
                        $updateParameters[$proxyProperty] = $null
                    }
                }
            }

            $updateParameters.Add('@odata.type', '#microsoft.graph.androidDeviceOwnerWiFiConfiguration')
            Update-MgBetaDeviceManagementDeviceConfiguration -BodyParameter $updateParameters `
                -DeviceConfigurationId $currentInstance.Id
            if ($this.GetBoundParameters().ContainsKey('Assignments'))
            {
                $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                Update-DeviceConfigurationPolicyAssignment `
                    -DeviceConfigurationPolicyId $currentInstance.Id `
                    -Targets $assignmentsHash `
                    -Repository 'deviceManagement/deviceConfigurations'
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Intune Basic Wifi Configuration Policy for Android Enterprise Device Owner with DisplayName {$($this.DisplayName)}"
            Remove-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $currentInstance.Id
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCExportCachedCollection -Collection 'deviceConfigurations' `
            -ODataType 'microsoft.graph.androidDeviceOwnerWiFiConfiguration' `
            -ExcludeODataType 'microsoft.graph.androidDeviceOwnerEnterpriseWiFiConfiguration' `
            -Filter $this.Filter
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('PreSharedKey')
        }
    }
}

class MSFT_DeviceManagementConfigurationPolicyAssignments
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the target assignment.')]
    [ValidateSet('#microsoft.graph.cloudPcManagementGroupAssignmentTarget', '#microsoft.graph.groupAssignmentTarget', '#microsoft.graph.allLicensedUsersAssignmentTarget', '#microsoft.graph.allDevicesAssignmentTarget', '#microsoft.graph.exclusionGroupAssignmentTarget', '#microsoft.graph.configurationManagerCollectionAssignmentTarget')]
    [System.String] $dataType

    [DscProperty()]
    [System.ComponentModel.Description('The type of filter of the target assignment i.e. Exclude or Include. Possible values are:none, include, exclude.')]
    [ValidateSet('none', 'include', 'exclude')]
    [System.String] $deviceAndAppManagementAssignmentFilterType

    [DscProperty()]
    [System.ComponentModel.Description('The Id of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterId

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the filter for the target assignment.')]
    [System.String] $deviceAndAppManagementAssignmentFilterDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The group Id that is the target of the assignment.')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('The group Display Name that is the target of the assignment.')]
    [System.String] $groupDisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The collection Id that is the target of the assignment.(ConfigMgr)')]
    [System.String] $collectionId
}
