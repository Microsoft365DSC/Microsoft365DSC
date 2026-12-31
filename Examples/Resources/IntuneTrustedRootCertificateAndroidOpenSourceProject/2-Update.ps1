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
        IntuneTrustedRootCertificateAndroidOpenSourceProject 'IntuneTrustedRootCertificateAndroidOpenSourceProject-Example'
        {
            Assignments            = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.allDevicesAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.exclusionGroupAssignmentTarget"
                    groupDisplayName = "Intune Excluded Devices"
                }
            );
            CertFileName           = "ContosoRootCA-2027.cer"; # Updated Property
            Description            = "Deploys the Contoso issuing root certificate to corporate Android AOSP devices";
            DisplayName            = "Contoso Root CA (Android AOSP)";
            RoleScopeTagIds        = @("0");
            TrustedRootCertificate = "<base64-encoded-root-certificate-updated>"; # Updated Property
            Ensure                 = "Present";
            ApplicationId          = $ApplicationId;
            TenantId               = $TenantId;
            CertificateThumbprint  = $CertificateThumbprint;
        }
    }
}
