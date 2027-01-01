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
        IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner-Example'
        {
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
            CertificateAccessType          = "specificApps";
            CertificateStore               = "user";
            CertificateValidityPeriodScale = "years";
            CertificateValidityPeriodValue = 1;
            CustomSubjectAlternativeNames  = @(
                MSFT_MicrosoftGraphcustomSubjectAlternativeName{
                    Name    = "{{UserPrincipalName}}"
                    SanType = "userPrincipalName"
                }
            );
            Description                    = "Certificate for the sign-in to Wi-Fi and VPN on Android device owner devices";
            DisplayName                    = "User Authentication Certificate (Android device owner)";
            ExtendedKeyUsages              = @(
                MSFT_MicrosoftGraphextendedKeyUsage{
                    Name             = "Client Authentication"
                    ObjectIdentifier = "1.3.6.1.5.5.7.3.2"
                }
            );
            HashAlgorithm                  = @("sha2");
            KeySize                        = "size2048";
            KeyUsage                       = @("digitalSignature", "keyEncipherment");
            RenewalThresholdPercentage     = 30; # Updated Property
            RoleScopeTagIds                = @("0");
            RootCertificate                = "Contoso Root CA (Android Device Owner)";
            ScepServerUrls                 = @("https://ndes.contoso.com/certsrv/mscep/mscep.dll");
            SilentCertificateAccessDetails = @(
                MSFT_MicrosoftGraphAndroidDeviceOwnerSilentCertificateAccess{
                    PackageId = "com.microsoft.office.outlook"
                }
            );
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
