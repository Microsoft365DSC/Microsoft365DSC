using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneWifiEnterpriseConfigurationPolicyWindows10 : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Specify the authentication method. Possible values are: certificate, usernameAndPassword, derivedCredential.')]
    [ValidateSet('certificate', 'usernameAndPassword', 'derivedCredential')]
    [System.String] $AuthenticationMethod

    [DscProperty()]
    [System.ComponentModel.Description('Specify the number of seconds for the client to wait after an authentication attempt before failing. Valid range 1-3600.')]
    [System.Nullable[System.Int32]] $AuthenticationPeriodInSeconds

    [DscProperty()]
    [System.ComponentModel.Description('Specify the number of seconds between a failed authentication and the next authentication attempt. Valid range 1-3600.')]
    [System.Nullable[System.Int32]] $AuthenticationRetryDelayPeriodInSeconds

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether to authenticate the user, the device, either, or to use guest authentication (none). If you''re using certificate authentication, make sure the certificate type matches the authentication type. Possible values are: none, user, machine, machineOrUser, guest.')]
    [ValidateSet('none', 'user', 'machine', 'machineOrUser', 'guest')]
    [System.String] $AuthenticationType

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether to cache user credentials on the device so that users don''t need to keep entering them each time they connect.')]
    [System.Nullable[System.Boolean]] $CacheCredentials

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether the wifi connection should connect automatically when in range.')]
    [System.Nullable[System.Boolean]] $ConnectAutomatically

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether the wifi connection should connect to more preferred networks when already connected to this one.  Requires ConnectAutomatically to be true.')]
    [System.Nullable[System.Boolean]] $ConnectToPreferredNetwork

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether the wifi connection should connect automatically even when the SSID is not broadcasting.')]
    [System.Nullable[System.Boolean]] $ConnectWhenNetworkNameIsHidden

    [DscProperty()]
    [System.ComponentModel.Description('Admin provided description of the Device Configuration.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The device mode applicability rule for this Policy.')]
    [MSFT_DeviceManagementApplicabilityRuleDeviceMode] $DeviceManagementApplicabilityRuleDeviceMode

    [DscProperty()]
    [System.ComponentModel.Description('The OS edition applicability for this Policy.')]
    [MSFT_DeviceManagementApplicabilityRuleOsEdition] $DeviceManagementApplicabilityRuleOsEdition

    [DscProperty()]
    [System.ComponentModel.Description('The OS version applicability rule for this Policy.')]
    [MSFT_DeviceManagementApplicabilityRuleOsVersion] $DeviceManagementApplicabilityRuleOsVersion

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether to prevent the user from being prompted to authorize new servers for trusted certification authorities when EAP type is selected as PEAP.')]
    [System.Nullable[System.Boolean]] $DisableUserPromptForServerValidation

    [DscProperty(Key)]
    [System.ComponentModel.Description('Admin provided name of the device configuration.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Specify the number of seconds to wait before sending an EAPOL (Extensible Authentication Protocol over LAN) Start message. Valid range 1-3600.')]
    [System.Nullable[System.Int32]] $EapolStartPeriodInSeconds

    [DscProperty()]
    [System.ComponentModel.Description('Extensible Authentication Protocol (EAP). Indicates the type of EAP protocol set on the Wi-Fi endpoint (router). Possible values are: eapTls, leap, eapSim, eapTtls, peap, eapFast, teap.')]
    [ValidateSet('eapTls', 'leap', 'eapSim', 'eapTtls', 'peap', 'eapFast', 'teap')]
    [System.String] $EapType

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether the wifi connection should enable pairwise master key caching.')]
    [System.Nullable[System.Boolean]] $EnablePairwiseMasterKeyCaching

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether pre-authentication should be enabled.')]
    [System.Nullable[System.Boolean]] $EnablePreAuthentication

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether to force FIPS compliance.')]
    [System.Nullable[System.Boolean]] $ForceFIPSCompliance

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Specify inner authentication protocol for EAP TTLS. Possible values are: unencryptedPassword, challengeHandshakeAuthenticationProtocol, microsoftChap, microsoftChapVersionTwo.')]
    [ValidateSet('unencryptedPassword', 'challengeHandshakeAuthenticationProtocol', 'microsoftChap', 'microsoftChapVersionTwo')]
    [System.String] $InnerAuthenticationProtocolForEAPTTLS

    [DscProperty()]
    [System.ComponentModel.Description('Specify identity certificate for client authentication.')]
    [System.String] $IdentityCertificateForClientAuthentication

    [DscProperty()]
    [System.ComponentModel.Description('Specify the maximum authentication failures allowed for a set of credentials. Valid range 1-100.')]
    [System.Nullable[System.Int32]] $MaximumAuthenticationFailures

    [DscProperty()]
    [System.ComponentModel.Description('Specify maximum authentication timeout (in seconds). Valid range: 1-120')]
    [System.Nullable[System.Int32]] $MaximumAuthenticationTimeoutInSeconds

    [DscProperty()]
    [System.ComponentModel.Description('Specify the maximum number of EAPOL (Extensible Authentication Protocol over LAN) Start messages to be sent before returning failure. Valid range 1-100.')]
    [System.Nullable[System.Int32]] $MaximumEAPOLStartMessages

    [DscProperty()]
    [System.ComponentModel.Description('Specify maximum number of pairwise master keys in cache. Valid range: 1-255')]
    [System.Nullable[System.Int32]] $MaximumNumberOfPairwiseMasterKeysInCache

    [DscProperty()]
    [System.ComponentModel.Description('Specify maximum pairwise master key cache time (in minutes). Valid range: 5-1440')]
    [System.Nullable[System.Int32]] $MaximumPairwiseMasterKeyCacheTimeInMinutes

    [DscProperty()]
    [System.ComponentModel.Description('Specify maximum pre-authentication attempts. Valid range: 1-16')]
    [System.Nullable[System.Int32]] $MaximumPreAuthenticationAttempts

    [DscProperty()]
    [System.ComponentModel.Description('Specify the metered connection limit type for the wifi connection. Possible values are: unrestricted, fixed, variable.')]
    [ValidateSet('unrestricted', 'fixed', 'variable')]
    [System.String] $MeteredConnectionLimit

    [DscProperty()]
    [System.ComponentModel.Description('Specify the network configuration name.')]
    [System.String] $NetworkName

    [DscProperty()]
    [System.ComponentModel.Description('Specify the network single sign on type. Possible values are: disabled, prelogon, postlogon.')]
    [ValidateSet('disabled', 'prelogon', 'postlogon')]
    [System.String] $NetworkSingleSignOn

    [DscProperty()]
    [System.ComponentModel.Description('Specify the string to replace usernames for privacy when using EAP TTLS or PEAP.')]
    [System.String] $OuterIdentityPrivacyTemporaryValue

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether to enable verification of server''s identity by validating the certificate when EAP type is selected as PEAP.')]
    [System.Nullable[System.Boolean]] $PerformServerValidation

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether the wifi connection should prompt for additional authentication credentials.')]
    [System.Nullable[System.Boolean]] $PromptForAdditionalAuthenticationCredentials

    [DscProperty()]
    [System.ComponentModel.Description('Specify the URL for the proxy server configuration script.')]
    [System.String] $ProxyAutomaticConfigurationUrl

    [DscProperty()]
    [System.ComponentModel.Description('Specify the IP address for the proxy server.')]
    [System.String] $ProxyManualAddress

    [DscProperty()]
    [System.ComponentModel.Description('Specify the port for the proxy server.')]
    [System.Nullable[System.Int32]] $ProxyManualPort

    [DscProperty()]
    [System.ComponentModel.Description('Specify the proxy setting for Wi-Fi configuration. Possible values are: none, manual, automatic.')]
    [ValidateSet('none', 'manual', 'automatic')]
    [System.String] $ProxySetting

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether to enable cryptographic binding when EAP type is selected as PEAP.')]
    [System.Nullable[System.Boolean]] $RequireCryptographicBinding

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Specify root certificate for client validation.')]
    [System.String] $RootCertificateForClientValidation

    [DscProperty()]
    [System.ComponentModel.Description('Specify root certificate for server validation. This collection can contain a maximum of 500 elements.')]
    [System.String[]] $RootCertificatesForServerValidation

    [DscProperty()]
    [System.ComponentModel.Description('Specify the SSID of the wifi connection.')]
    [System.String] $Ssid

    [DscProperty()]
    [System.ComponentModel.Description('Specify trusted server certificate names.')]
    [System.String[]] $TrustedServerCertificateNames

    [DscProperty()]
    [System.ComponentModel.Description('Specify whether to change the virtual LAN used by the device based on the user''s credentials. Cannot be used when NetworkSingleSignOnType is set to Disabled.')]
    [System.Nullable[System.Boolean]] $UserBasedVirtualLan

    [DscProperty()]
    [System.ComponentModel.Description('Specify the Wifi Security Type. Possible values are: open, wpaPersonal, wpaEnterprise, wep, wpa2Personal, wpa2Enterprise, wpa3Personal.')]
    [ValidateSet('open', 'wpaPersonal', 'wpaEnterprise', 'wep', 'wpa2Personal', 'wpa2Enterprise', 'wpa3Personal', 'wpa3Enterprise192Bit')]
    [System.String] $WifiSecurityType

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the policy should exist.')]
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

    [IntuneWifiEnterpriseConfigurationPolicyWindows10] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneWifiEnterpriseConfigurationPolicyWindows10]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Wifi Enterprise Configuration Policy for Windows 10 with Id {$($this.Id)}"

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
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceConfiguration `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")' and isof('microsoft.graph.windowsWifiEnterpriseEAPConfiguration')" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Wifi Enterprise Configuration Policy for Windows 10 with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Wifi Enterprise Configuration Policy for Windows 10 with Id {$($this.Id)}"

            $applicabilityRules = Get-M365DSCIntuneApplicabilityRules -Policy $getValue

            $certificates = @{}
            foreach ($certificateName in [IntuneWifiEnterpriseConfigurationPolicyWindows10]::GetCertificateTypes().Keys)
            {
                $certificates[$certificateName] = @()
                $references = Get-M365DSCIntuneCertificateReference -PolicyId $getValue.Id `
                    -ODataType 'microsoft.graph.windowsWifiEnterpriseEAPConfiguration' `
                    -Name $certificateName
                foreach ($reference in $references)
                {
                    $certificate = $reference.displayName
                    if ($reference.id -in @($this.$certificateName))
                    {
                        $certificate = $reference.id
                    }
                    $certificates[$certificateName] += $certificate
                }
            }

            $result = @{
                AuthenticationMethod                         = $getValue.authenticationMethod
                AuthenticationPeriodInSeconds                = $getValue.authenticationPeriodInSeconds
                AuthenticationRetryDelayPeriodInSeconds      = $getValue.authenticationRetryDelayPeriodInSeconds
                AuthenticationType                           = $getValue.authenticationType
                CacheCredentials                             = $getValue.cacheCredentials
                ConnectAutomatically                         = $getValue.connectAutomatically
                ConnectToPreferredNetwork                    = $getValue.connectToPreferredNetwork
                ConnectWhenNetworkNameIsHidden               = $getValue.connectWhenNetworkNameIsHidden
                Description                                  = $getValue.Description
                DeviceManagementApplicabilityRuleDeviceMode  = $applicabilityRules.DeviceMode
                DeviceManagementApplicabilityRuleOsEdition   = $applicabilityRules.OsEdition
                DeviceManagementApplicabilityRuleOsVersion   = $applicabilityRules.OsVersion
                DisableUserPromptForServerValidation         = $getValue.disableUserPromptForServerValidation
                DisplayName                                  = $getValue.DisplayName
                EapolStartPeriodInSeconds                    = $getValue.eapolStartPeriodInSeconds
                EapType                                      = $getValue.eapType
                EnablePairwiseMasterKeyCaching               = $getValue.enablePairwiseMasterKeyCaching
                EnablePreAuthentication                      = $getValue.enablePreAuthentication
                ForceFIPSCompliance                          = $getValue.forceFIPSCompliance
                Id                                           = $getValue.Id
                IdentityCertificateForClientAuthentication   = $certificates.identityCertificateForClientAuthentication | Select-Object -First 1
                InnerAuthenticationProtocolForEAPTTLS        = $getValue.innerAuthenticationProtocolForEAPTTLS
                MaximumAuthenticationFailures                = $getValue.maximumAuthenticationFailures
                MaximumAuthenticationTimeoutInSeconds        = $getValue.maximumAuthenticationTimeoutInSeconds
                MaximumEAPOLStartMessages                    = $getValue.maximumEAPOLStartMessages
                MaximumNumberOfPairwiseMasterKeysInCache     = $getValue.maximumNumberOfPairwiseMasterKeysInCache
                MaximumPairwiseMasterKeyCacheTimeInMinutes   = $getValue.maximumPairwiseMasterKeyCacheTimeInMinutes
                MaximumPreAuthenticationAttempts             = $getValue.maximumPreAuthenticationAttempts
                MeteredConnectionLimit                       = $getValue.meteredConnectionLimit
                NetworkName                                  = $getValue.networkName
                NetworkSingleSignOn                          = $getValue.networkSingleSignOn
                OuterIdentityPrivacyTemporaryValue           = $getValue.outerIdentityPrivacyTemporaryValue
                PerformServerValidation                      = $getValue.performServerValidation
                PromptForAdditionalAuthenticationCredentials = $getValue.promptForAdditionalAuthenticationCredentials
                ProxyAutomaticConfigurationUrl               = $getValue.proxyAutomaticConfigurationUrl
                ProxyManualAddress                           = $getValue.proxyManualAddress
                ProxyManualPort                              = $getValue.proxyManualPort
                ProxySetting                                 = $getValue.proxySetting
                RequireCryptographicBinding                  = $getValue.requireCryptographicBinding
                RoleScopeTagIds                              = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                RootCertificateForClientValidation           = $certificates.rootCertificateForClientValidation | Select-Object -First 1
                RootCertificatesForServerValidation          = $certificates.rootCertificatesForServerValidation
                Ssid                                         = $getValue.ssid
                TrustedServerCertificateNames                = $getValue.trustedServerCertificateNames
                UserBasedVirtualLan                          = $getValue.userBasedVirtualLan
                WifiSecurityType                             = $getValue.wifiSecurityType
                Ensure                                       = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementDeviceConfigurationAssignment -DeviceConfigurationId $getValue.Id -ErrorAction SilentlyContinue
            }
            $result.Add('Assignments', $assignmentResult)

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

        Write-Verbose -Message "Setting configuration of the Intune Wifi Enterprise Configuration Policy for Windows 10 with Id {$($this.Id)}"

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
            $boundParameters.Remove('Assignments') | Out-Null

            $certificateTypes = [IntuneWifiEnterpriseConfigurationPolicyWindows10]::GetCertificateTypes()
            $certificateIds = @{}
            foreach ($certificateName in $certificateTypes.Keys)
            {
                if ($this.Ensure -eq 'Present' -and $boundParameters.ContainsKey($certificateName))
                {
                    $certificateIds[$certificateName] = Resolve-M365DSCIntuneCertificateId -Certificate $boundParameters[$certificateName] `
                        -ODataType $certificateTypes[$certificateName]
                }
                $boundParameters.Remove($certificateName) | Out-Null
            }

            $boundParameters.Add('@odata.type', '#microsoft.graph.windowsWifiEnterpriseEAPConfiguration')

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Wifi Enterprise Configuration Policy for Windows 10 with Id {$($this.Id)}"

                $createParameters = $boundParameters
                $resourceUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl
                foreach ($certificateName in $certificateIds.Keys)
                {
                    $references = @()
                    foreach ($certificateId in $certificateIds[$certificateName])
                    {
                        $references += "$($resourceUrl)beta/deviceManagement/deviceConfigurations('$certificateId')"
                    }

                    if ($certificateName -eq 'rootCertificatesForServerValidation')
                    {
                        $createParameters.Add("$certificateName@odata.bind", $references)
                    }
                    elseif ($references.Count -gt 0)
                    {
                        $createParameters.Add("$certificateName@odata.bind", $references[0])
                    }
                }

                $createdInstance = New-MgBetaDeviceManagementDeviceConfiguration -BodyParameter $createParameters

                $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                if ($createdInstance.Id)
                {
                    Update-DeviceConfigurationPolicyAssignment `
                        -DeviceConfigurationPolicyId $createdInstance.Id `
                        -Targets $assignmentsHash `
                        -Repository 'deviceManagement/deviceConfigurations'
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Wifi Enterprise Configuration Policy for Windows 10 with Id {$($this.Id)}"

                $updateParameters = $boundParameters

                # Graph rejects existing values that the new setting does not support
                foreach ($dependency in [IntuneWifiEnterpriseConfigurationPolicyWindows10]::GetSettingDependencies())
                {
                    $settingName = $dependency.Setting
                    if (-not $updateParameters.ContainsKey($settingName) -or $this.$settingName -in $dependency.Values)
                    {
                        continue
                    }

                    foreach ($propertyName in $dependency.Properties)
                    {
                        if ([System.String]::IsNullOrEmpty($updateParameters[$propertyName]))
                        {
                            $updateParameters[$propertyName] = $null
                        }
                    }
                }

                Update-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $currentInstance.Id -BodyParameter $updateParameters | Out-Null

                foreach ($certificateName in $certificateIds.Keys)
                {
                    Update-M365DSCIntuneCertificateReference -PolicyId $currentInstance.Id `
                        -ODataType 'microsoft.graph.windowsWifiEnterpriseEAPConfiguration' `
                        -Name $certificateName `
                        -CertificateId $certificateIds[$certificateName]
                }

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                    if ($currentInstance.Id)
                    {
                        Update-DeviceConfigurationPolicyAssignment `
                            -DeviceConfigurationPolicyId $currentInstance.Id `
                            -Targets $assignmentsHash `
                            -Repository 'deviceManagement/deviceConfigurations'
                    }
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Wifi Enterprise Configuration Policy for Windows 10 with Id {$($this.Id)}"

                Remove-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $currentInstance.Id | Out-Null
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
        return Get-M365DSCExportCachedCollection -Collection 'deviceConfigurations' `
            -ODataType 'microsoft.graph.windowsWifiEnterpriseEAPConfiguration' `
            -Filter $this.Filter
    }

    hidden static [System.Collections.Hashtable[]] GetSettingDependencies()
    {
        return @(
            @{
                Setting    = 'EapType'
                Values     = @('peap')
                Properties = @('disableUserPromptForServerValidation', 'performServerValidation', 'requireCryptographicBinding')
            }
            @{
                Setting    = 'EapType'
                Values     = @('eapTtls')
                Properties = @('innerAuthenticationProtocolForEAPTTLS')
            }
            @{
                Setting    = 'EapType'
                Values     = @('eapTtls', 'peap')
                Properties = @('outerIdentityPrivacyTemporaryValue')
            }
            @{
                Setting    = 'NetworkSingleSignOn'
                Values     = @('postlogon', 'prelogon')
                Properties = @('maximumAuthenticationTimeoutInSeconds', 'promptForAdditionalAuthenticationCredentials', 'userBasedVirtualLan')
            }
            @{
                Setting    = 'ProxySetting'
                Values     = @('automatic')
                Properties = @('proxyAutomaticConfigurationUrl')
            }
            @{
                Setting    = 'ProxySetting'
                Values     = @('manual')
                Properties = @('proxyManualAddress', 'proxyManualPort')
            }
        )
    }

    hidden static [System.Collections.Hashtable] GetCertificateTypes()
    {
        $rootCertificateTypes = @('#microsoft.graph.windows81TrustedRootCertificate')
        return @{
            identityCertificateForClientAuthentication = @(
                '#microsoft.graph.windows10ImportedPFXCertificateProfile'
                '#microsoft.graph.windows10PkcsCertificateProfile'
                '#microsoft.graph.windows81SCEPCertificateProfile'
            )
            rootCertificateForClientValidation         = $rootCertificateTypes
            rootCertificatesForServerValidation        = $rootCertificateTypes
        }
    }
}

class MSFT_DeviceManagementApplicabilityRuleDeviceMode
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name for object')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Applicability rule for device mode')]
    [ValidateSet('standardConfiguration', 'sModeConfiguration')]
    [System.String] $DeviceMode

    [DscProperty()]
    [System.ComponentModel.Description('Applicability Rule type')]
    [ValidateSet('include', 'exclude')]
    [System.String] $RuleType
}

class MSFT_DeviceManagementApplicabilityRuleOsEdition
{
    [DscProperty()]
    [System.ComponentModel.Description('Name for object')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Applicability rule OS edition type')]
    [System.String[]] $OsEditionTypes

    [DscProperty()]
    [System.ComponentModel.Description('Applicability Rule type')]
    [ValidateSet('include', 'exclude')]
    [System.String] $RuleType
}

class MSFT_DeviceManagementApplicabilityRuleOsVersion
{
    [DscProperty()]
    [System.ComponentModel.Description('Name for object')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Min OS version for Applicability Rule')]
    [System.String] $MinOSVersion

    [DscProperty()]
    [System.ComponentModel.Description('Max OS version for Applicability Rule')]
    [System.String] $MaxOSVersion

    [DscProperty()]
    [System.ComponentModel.Description('Applicability Rule type')]
    [ValidateSet('include', 'exclude')]
    [System.String] $RuleType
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
