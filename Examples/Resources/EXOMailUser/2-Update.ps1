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
        EXOMailUser 'EXOMailUser-Example'
        {
            MicrosoftOnlineServicesID              = "megan.bowen@$TenantId"
            Name                                   = 'Megan Bowen'
            Password                               = New-Object System.Management.Automation.PSCredential('Password', (ConvertTo-SecureString ((New-Guid).ToString()) -AsPlainText -Force))
            Alias                                  = 'megan.bowen'
            DisplayName                            = 'Megan Bowen'
            ExternalEmailAddress                   = 'megan.bowen@fabrikam.com'
            EmailAddresses                         = @("megan.bowen@$TenantId")
            HiddenFromAddressListsEnabled          = $false
            MailTip                                = 'Megan works for Fabrikam' # Updated Property
            MaxReceiveSize                         = '35MB' # Updated Property
            MaxSendSize                            = '25MB'
            RequireSenderAuthenticationEnabled     = $false
            MacAttachmentFormat                    = 'BinHex'
            MessageBodyFormat                      = 'TextAndHtml'
            MessageFormat                          = 'Mime'
            UsePreferMessageFormat                 = $true
            UseMapiRichTextFormat                  = 'Never'
            ModeratedBy                            = @("AdeleV@$TenantId")
            ModerationEnabled                      = $true
            SendModerationNotifications            = 'Internal'
            AcceptMessagesOnlyFromSendersOrMembers = @("AdeleV@$TenantId", "AlexW@$TenantId")
            GrantSendOnBehalfTo                    = @("AdeleV@$TenantId")
            MailTipTranslations                    = @('DE:Megan ist eine externe Beraterin.')
            SimpleDisplayName                      = 'Megan Bowen Consultant'
            CustomAttribute1                       = 'Consultant'
            CustomAttribute2                       = 'Fabrikam'
            CustomAttribute3                       = 'Zurich'
            CustomAttribute4                       = 'Project Aurora'
            CustomAttribute5                       = 'Contract 5120'
            CustomAttribute6                       = 'Procurement'
            CustomAttribute7                       = 'Net 30'
            CustomAttribute8                       = 'Part Time'
            CustomAttribute9                       = 'External'
            CustomAttribute10                      = 'English'
            CustomAttribute11                      = 'W. Europe Standard Time'
            CustomAttribute12                      = 'Badge 7734'
            CustomAttribute13                      = 'Renews 2027'
            CustomAttribute14                      = 'Finance Systems'
            CustomAttribute15                      = 'Active'
            ExtensionCustomAttribute1              = @("Finance Portal")
            ExtensionCustomAttribute2              = @("Finance Portal", "Expense Reporting")
            ExtensionCustomAttribute3              = @("Steering Committee", "Weekly Status")
            ExtensionCustomAttribute4              = @("Security Training", "Code of Conduct")
            ExtensionCustomAttribute5              = @("Quarterly Business Review")
            Ensure                                 = 'Present'
            ApplicationId                          = $ApplicationId
            TenantId                               = $TenantId
            CertificateThumbprint                  = $CertificateThumbprint
        }
    }
}
