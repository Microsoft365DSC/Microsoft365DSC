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
        IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwnerBasic-Example'
        {
            DisplayName                    = 'Warehouse Scanner Wi-Fi'
            Description                    = 'Wi-Fi for company-owned barcode scanners in the warehouse'
            Assignments                    = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    deviceAndAppManagementAssignmentFilterType = 'none'
                    dataType                                   = '#microsoft.graph.allLicensedUsersAssignmentTarget'
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = '#microsoft.graph.exclusionGroupAssignmentTarget'
                    groupDisplayName = 'Intune Excluded Users'
                }
            )
            ConnectAutomatically           = $true # Updated Property
            ConnectWhenNetworkNameIsHidden = $false
            MacAddressRandomizationMode    = 'automatic'
            NetworkName                    = 'Contoso Warehouse'
            PreSharedKey                   = '<wifi-pre-shared-key>'
            PreSharedKeyIsSet              = $true
            ProxyExclusionList             = 'intranet.contoso.com,*.contoso.local'
            ProxyManualAddress             = 'proxy.contoso.com'
            ProxyManualPort                = 8080
            ProxySettings                  = 'manual'
            RoleScopeTagIds                = @('0')
            Ssid                           = 'Contoso-Warehouse'
            WiFiSecurityType               = 'wpaPersonal'
            Ensure                         = 'Present'
            ApplicationId                  = $ApplicationId;
            TenantId                       = $TenantId;
            CertificateThumbprint          = $CertificateThumbprint;
        }
    }
}
