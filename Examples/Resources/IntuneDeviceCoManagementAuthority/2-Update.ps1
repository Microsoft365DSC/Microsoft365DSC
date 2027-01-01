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
        IntuneDeviceCoManagementAuthority 'IntuneDeviceCoManagementAuthority-Example'
        {
            Assignments                                  = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.groupAssignmentTarget"
                    groupDisplayName = "Intune Pilot Devices"
                }
            );
            ConfigurationManagerAgentCommandLineArgument = "CCMSETUPCMD=`"CCMHOSTNAME=contoso.cloudapp.net/CCM_Proxy_MutualAuth/72186325152220500 SMSSITECODE=ABC`"";
            Description                                  = "Installs the Configuration Manager client on all devices from Windows Autopilot"; # Updated Property
            DisplayName                                  = "Autopilot Co-Management";
            InstallConfigurationManagerAgent             = $true;
            ManagedDeviceAuthority                       = 0;
            Priority                                     = 1;
            Ensure                                       = "Present";
            ApplicationId                                = $ApplicationId;
            TenantId                                     = $TenantId;
            CertificateThumbprint                        = $CertificateThumbprint;
        }
    }
}
