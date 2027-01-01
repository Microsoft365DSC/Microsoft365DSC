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
        IntuneDeviceConfigurationPkcsCertificatePolicyMacOS 'IntuneDeviceConfigurationPkcsCertificatePolicyMacOS-Example'
        {
            AllowAllAppsAccess             = $false;
            Assignments                    = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.allDevicesAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.exclusionGroupAssignmentTarget"
                    groupDisplayName = "Intune Excluded Devices"
                }
            );
            CertificateStore               = "user";
            CertificateTemplateName        = "ContosoUserAuthentication";
            CertificateValidityPeriodScale = "years";
            CertificateValidityPeriodValue = 1;
            CertificationAuthority         = "ca01.contoso.com";
            CertificationAuthorityName     = "Contoso Issuing CA";
            CustomSubjectAlternativeNames  = @(
                MSFT_MicrosoftGraphcustomSubjectAlternativeName{
                    Name    = "{{UserPrincipalName}}"
                    SanType = "userPrincipalName"
                }
            );
            Description                    = "Certificate for the sign-in to Wi-Fi and VPN on macOS devices";
            DisplayName                    = "User Authentication Certificate (macOS)";
            RenewalThresholdPercentage     = 30; # Updated Property
            RoleScopeTagIds                = @("0");
            SubjectAlternativeNameType     = @("none");
            SubjectNameFormat              = "custom";
            SubjectNameFormatString        = "CN={{UserName}},E={{EmailAddress}}";
            Ensure                         = "Present";
            ApplicationId                  = $ApplicationId;
            TenantId                       = $TenantId;
            CertificateThumbprint          = $CertificateThumbprint;
        }
    }
}
