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
        O365CopilotSettings 'O365CopilotSettings-Example'
        {
            IsSingleInstance                       = "Yes";
            AllowConnectedOfficeExperiences        = "1";
            AllowFeedback                          = "1";
            AllowFileUpload                        = "0";
            AllowInAdminCenters                    = "1";
            AllowLogsInFeedback                    = "1";
            AllowOfficeExperiencesAnalyzingContent = "1";
            AllowOptionalConnectedExperiences      = "1";
            AllowWebSearch                         = "0"; # Updated Property
            BlockAccessToCameraSharing             = "1";
            BlockAccessToOpenFiles                 = "1";
            BlockAccessToScreenSharing             = "1";
            CopilotChatPinning                     = "1";
            CopilotChatSidePane                    = "1";
            CopilotPagesNotebooks                  = "1";
            Frontier                               = "1";
            HarmfulContentProtections              = "1";
            ImageGeneration                        = "1";
            MultipleAccountAccess                  = "1";
            PowerPointDesigner                     = "1";
            Credential                             = $Credential;
        }
    }
}
