<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.String]
        $CertificateThumbprint
    )

    Import-DscResource -ModuleName Microsoft365DSC

    Node localhost
    {
        IntuneWifiEnterpriseConfigurationPolicyWindows10 'IntuneWifiEnterpriseConfigurationPolicyWindows10-Example'
        {
            DisplayName                                  = "Contoso Corporate Wi-Fi (802.1X)"
            AuthenticationMethod                         = "certificate"
            AuthenticationPeriodInSeconds                = 30
            AuthenticationRetryDelayPeriodInSeconds      = 5
            AuthenticationType                           = "machineOrUser"
            CacheCredentials                             = $true
            ConnectAutomatically                         = $true
            ConnectToPreferredNetwork                    = $false
            ConnectWhenNetworkNameIsHidden               = $true
            Description                                  = "Certificate-based wireless network for managed Windows laptops and tablets" # Updated Property
            DeviceManagementApplicabilityRuleOsEdition   = MSFT_DeviceManagementApplicabilityRuleOsEdition{
                Name           = "Enterprise and Professional editions only"
                OsEditionTypes = @("windows10Enterprise", "windows10Professional")
                RuleType       = "include"
            }
            DeviceManagementApplicabilityRuleOsVersion   = MSFT_DeviceManagementApplicabilityRuleOsVersion{
                Name         = "Windows 11 22H2 or later"
                MinOSVersion = "10.0.22621.0"
                MaxOSVersion = "10.0.26100.9999"
                RuleType     = "include"
            }
            DeviceManagementApplicabilityRuleDeviceMode  = MSFT_DeviceManagementApplicabilityRuleDeviceMode{
                Name       = "Standard configuration devices only"
                DeviceMode = "standardConfiguration"
                RuleType   = "include"
            }
            DisableUserPromptForServerValidation         = $true
            EapolStartPeriodInSeconds                    = 10
            EapType                                      = "peap"
            EnablePairwiseMasterKeyCaching               = $true
            EnablePreAuthentication                      = $true
            ForceFIPSCompliance                          = $false
            IdentityCertificateForClientAuthentication   = "User Authentication Certificate"
            MaximumAuthenticationFailures                = 3
            MaximumAuthenticationTimeoutInSeconds        = 60
            MaximumEAPOLStartMessages                    = 3
            MaximumNumberOfPairwiseMasterKeysInCache     = 128
            MaximumPairwiseMasterKeyCacheTimeInMinutes   = 720
            MaximumPreAuthenticationAttempts             = 3
            MeteredConnectionLimit                       = "unrestricted"
            NetworkName                                  = "Contoso Corporate"
            NetworkSingleSignOn                          = "prelogon"
            OuterIdentityPrivacyTemporaryValue           = "anonymous"
            PerformServerValidation                      = $true
            PromptForAdditionalAuthenticationCredentials = $false
            ProxyManualAddress                           = "proxy.contoso.com"
            ProxyManualPort                              = 8080
            ProxySetting                                 = "manual"
            RequireCryptographicBinding                  = $true
            RoleScopeTagIds                              = @("0")
            RootCertificateForClientValidation           = "Contoso Root CA Trust"
            RootCertificatesForServerValidation          = @("Contoso Root CA Trust")
            Ssid                                         = "CONTOSO-CORP"
            TrustedServerCertificateNames                = @("radius.contoso.com")
            UserBasedVirtualLan                          = $false
            WifiSecurityType                             = "wpa2Enterprise"
            Assignments                                  = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.allDevicesAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.exclusionGroupAssignmentTarget"
                    groupDisplayName = "Intune Excluded Devices"
                }
            )
            Ensure                                       = "Present"
            ApplicationId                                = $ApplicationId
            TenantId                                     = $TenantId
            CertificateThumbprint                        = $CertificateThumbprint
        }
    }
}
