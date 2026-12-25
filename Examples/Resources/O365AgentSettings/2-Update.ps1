<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential
    )

    Import-DscResource -ModuleName Microsoft365DSC

    Node localhost
    {
        O365AgentSettings 'O365AgentSettings-Example'
        {
            IsSingleInstance  = "Yes";
            AllowedAgentTypes = MSFT_MicrosoftGraphCopilotPolicySettingAllowedAgentTypesValueObject{
                AreISVAppsAllowed                          = $false # Updated Property
                AreMicrosoftAppsAllowed                    = $true
                AreMicrosoftCertifiedThirdPartyAppsAllowed = $true
                AreTenantScopedAppsAllowed                 = $true
            };
            Sharing           = MSFT_MicrosoftGraphCopilotPolicySettingAgentSharingValueObject{
                AgentSharingLimit                 = MSFT_MicrosoftGraphCopilotPolicySettingAgentSharingLimit{
                    Default = "25"
                }
                IsSharingWithGroupsEnabled        = $true
                IsUserSharingLimitEnabled         = $true
                OrganizationWideSharingAssignment = MSFT_MicrosoftGraphCopilotPolicySettingUserAssignment{
                    UserAssignmentCategory = "noOne"
                }
            };
            UserAccess        = MSFT_MicrosoftGraphCopilotPolicySettingAgentUserAccessValueObject{
                UserAssignmentCategory = "everyone"
            };
            Credential        = $Credential;
        }
    }
}
