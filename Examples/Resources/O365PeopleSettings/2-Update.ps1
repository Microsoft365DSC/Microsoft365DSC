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
        O365PeopleSettings 'O365PeopleSettings-Example'
        {
            IsSingleInstance                         = "Yes"
            IsPronounsEnabledInOrganization          = $true # Updated Property
            IsNamePronunciationEnabledInOrganization = $true
            PhotoUpdateSource                        = "cloud"
            PhotoUpdateAllowedRoles                  = @("Global Administrator", "User Administrator")
            PrioritizedProfileSources                = @("Contoso HR System", "Microsoft Entra ID")
            ApplicationId                            = $ApplicationId
            TenantId                                 = $TenantId
            CertificateThumbprint                    = $CertificateThumbprint
        }
    }
}
