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
        IntuneSecurityBaselineLocalAIAgentOpenClaw 'IntuneSecurityBaselineLocalAIAgentOpenClaw-Example'
        {
            AllowWSL              = 1;
            AllowWSL1             = 1;
            Assignments           = @(
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType                                   = "#microsoft.graph.allDevicesAssignmentTarget"
                    deviceAndAppManagementAssignmentFilterType = "none"
                }
                MSFT_DeviceManagementConfigurationPolicyAssignments{
                    dataType         = "#microsoft.graph.exclusionGroupAssignmentTarget"
                    groupDisplayName = "Intune Excluded Devices"
                }
            );
            Description           = "Restricts local AI agents on all managed Windows devices"; # Updated Property
            DisplayName           = "Local AI Agent Restrictions";
            FirewallRuleName      = @(
                MSFT_MicrosoftGraphIntuneSettingsCatalogFirewallRuleName_IntuneSecurityBaselineLocalAIAgentOpenClaw{
                    Direction      = "OUT"
                    Enabled        = 1
                    FilePath       = "%LOCALAPPDATA%\Programs\node\node.exe"
                    InterfaceTypes = @("All")
                    Name           = "block nodejs in LOCALAPPDATA folder"
                    Profiles       = @(2147483647)
                    Protocol       = 6
                    Type           = 0
                }
                MSFT_MicrosoftGraphIntuneSettingsCatalogFirewallRuleName_IntuneSecurityBaselineLocalAIAgentOpenClaw{
                    Direction      = "OUT"
                    Enabled        = 1
                    FilePath       = "%ProgramFiles%\nodejs\node.exe"
                    InterfaceTypes = @("All")
                    Name           = "block nodejs in ProgramFiles folder"
                    Profiles       = @(2147483647)
                    Protocol       = 6
                    Type           = 0
                }
            );
            RoleScopeTagIds       = @("Default");
            Ensure                = "Present";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
