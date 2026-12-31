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
        O365BrowserSiteList 'O365BrowserSiteList-Example'
        {
            Description           = "Intranet sites that need Internet Explorer mode"; # Updated Property
            DisplayName           = "Contoso Intranet";
            SharedCookies         = @(
                MSFT_MicrosoftGraphBrowserSharedCookie{
                    Comment           = "Sign-in of the intranet"
                    DisplayName       = "SessionCookie"
                    HostOnly          = $false
                    HostOrDomain      = "contoso.com"
                    Path              = "/"
                    SourceEnvironment = "both"
                }
            );
            Sites                 = @(
                MSFT_MicrosoftGraphBrowserSite{
                    AllowRedirect     = $true
                    Comment           = "Intranet"
                    CompatibilityMode = "internetExplorer11" # Updated Property
                    MergeType         = "noMerge"
                    TargetEnvironment = "internetExplorerMode"
                    WebUrl            = "intranet.contoso.com"
                }
                MSFT_MicrosoftGraphBrowserSite{
                    AllowRedirect     = $true
                    Comment           = "HR portal"
                    CompatibilityMode = "default"
                    MergeType         = "noMerge"
                    TargetEnvironment = "microsoftEdge"
                    WebUrl            = "hr.contoso.com"
                }
            );
            Status                = "published";
            Ensure                = "Present";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
