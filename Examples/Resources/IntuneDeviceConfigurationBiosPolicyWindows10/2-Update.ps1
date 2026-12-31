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
        IntuneDeviceConfigurationBiosPolicyWindows10 'IntuneDeviceConfigurationBiosPolicyWindows10-Example'
        {
            Assignments                 = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.allDevicesAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.exclusionGroupAssignmentTarget"
                    groupDisplayName = "Intune Excluded Devices"
                }
            );
            ConfigurationFileContent    = "W2NjdGtdCldha2VPbkxhbj1EaXNhYmxlZAo=";
            Description                 = "Settings of the Dell notebooks and desktops"; # Updated Property
            DisplayName                 = "Dell BIOS Settings";
            FileName                    = "dell-bios.cctk";
            HardwareConfigurationFormat = "dell";
            PerDevicePasswordDisabled   = $true;
            RoleScopeTagIds             = @("Default");
            Ensure                      = "Present";
            ApplicationId               = $ApplicationId;
            TenantId                    = $TenantId;
            CertificateThumbprint       = $CertificateThumbprint;
        }
    }
}
