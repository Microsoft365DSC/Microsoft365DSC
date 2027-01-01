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
        SPOSiteGroup 'SPOSiteGroup-Example'
        {
            Url                            = "https://contoso.sharepoint.com/sites/Mark8ProjectTeam"
            Identity                       = "Mark 8 Design Reviewers"
            Owner                          = "MeganB@$TenantId" # Updated Property
            PermissionLevels               = @("Edit", "Read")
            AllowMembersEditMembership     = $false
            AllowRequestToJoinLeave        = $true
            AutoAcceptRequestToJoinLeave   = $false
            OnlyAllowMembersViewMembership = $true
            RequestToJoinEmail             = "AdeleV@$TenantId"
            Ensure                         = "Present"
            ApplicationId                  = $ApplicationId
            TenantId                       = $TenantId
            CertificateThumbprint          = $CertificateThumbprint
        }
    }
}
