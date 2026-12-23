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
        AADOrganizationalBranding 'AADOrganizationalBranding-Example'
        {
            Id                                = "fr-FR";
            BackgroundColor                   = "#FFFFFF";
            BannerLogo                        = MSFT_MicrosoftGraphMimeContent{
                Type  = "image/png"
                Value = "<base64-encoded-banner-logo>"
            };
            CustomAccountResetCredentialsUrl  = "https://support.contoso.com/fr/reset";
            CustomCannotAccessYourAccountText = "Probleme de connexion ?";
            CustomCSS                         = ".ext-sign-in-box { border-radius: 8px; }";
            CustomForgotMyPasswordText        = "Nouveau mot de passe";
            CustomPrivacyAndCookiesText       = "Vie privee";
            CustomPrivacyAndCookiesUrl        = "https://www.contoso.com/fr/privacy";
            CustomTermsOfUseText              = "Conditions";
            CustomTermsOfUseUrl               = "https://www.contoso.com/fr/terms";
            Favicon                           = MSFT_MicrosoftGraphMimeContent{
                Type  = "image/png"
                Value = "<base64-encoded-favicon>"
            };
            HeaderBackgroundColor             = "#0F6CBD";
            HeaderLogo                        = MSFT_MicrosoftGraphMimeContent{
                Type  = "image/png"
                Value = "<base64-encoded-header-logo>"
            };
            LoginPageLayoutConfiguration      = MSFT_MicrosoftGraphLoginPageLayoutConfiguration{
                IsFooterShown      = $true
                IsHeaderShown      = $true
                LayoutTemplateType = "verticalSplit"
            };
            LoginPageTextVisibilitySettings   = MSFT_MicrosoftGraphLoginPageTextVisibilitySettings{
                HideAccountResetCredentials = $false
                HideCannotAccessYourAccount = $false
                HideForgotMyPassword        = $false
                HidePrivacyAndCookies       = $false
                HideResetItNow              = $false
                HideTermsOfUse              = $false
            };
            SignInPageText                    = "Assistance informatique au poste 4300"; # Updated Property
            SquareLogo                        = MSFT_MicrosoftGraphMimeContent{
                Type  = "image/png"
                Value = "<base64-encoded-square-logo>"
            };
            SquareLogoDark                    = MSFT_MicrosoftGraphMimeContent{
                Type  = "image/png"
                Value = "<base64-encoded-square-logo-dark>"
            };
            UsernameHintText                  = "prenom.nom@contoso.com";
            Ensure                            = "Present";
            ApplicationId                     = $ApplicationId;
            TenantId                          = $TenantId;
            CertificateThumbprint             = $CertificateThumbprint;
        }
    }
}
