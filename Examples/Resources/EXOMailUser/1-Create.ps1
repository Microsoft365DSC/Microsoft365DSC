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
            MicrosoftOnlineServicesID          = "megan.bowen@$TenantId"
            Name                               = 'Megan Bowen'
            Password                           = New-Object System.Management.Automation.PSCredential('Password', (ConvertTo-SecureString ((New-Guid).ToString()) -AsPlainText -Force))
            Alias                              = 'megan.bowen'
            DisplayName                        = 'Megan Bowen'
            ExternalEmailAddress               = 'megan.bowen@fabrikam.com'
            EmailAddresses                     = @("megan.bowen@$TenantId")
            HiddenFromAddressListsEnabled      = $false
            MailTip                            = 'Megan is an external consultant'
            MaxReceiveSize                     = '25MB'
            MaxSendSize                        = '25MB'
            RequireSenderAuthenticationEnabled = $false
            Ensure                             = 'Present'
            ApplicationId                      = $ApplicationId
            TenantId                           = $TenantId
            CertificateThumbprint              = $CertificateThumbprint
        }
    }
}
