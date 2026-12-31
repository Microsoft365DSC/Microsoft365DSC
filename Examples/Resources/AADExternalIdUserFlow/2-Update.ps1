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
        AADExternalIdUserFlow 'AADExternalIdUserFlow-Example'
        {
            Applications          = @("Woodgrove Online Shop");
            Attributes            = @(
                MSFT_MicrosoftGraphAuthenticationAttributeCollectionInputConfiguration{
                    Attribute        = "email"
                    Label            = "Email Address"
                    InputType        = "text"
                    Hidden           = $true
                    Editable         = $false
                    Required         = $true
                    WriteToDirectory = $true
                    ValidationRegEx  = "^[a-zA-Z0-9.!#`$%&'*+/=?^_``{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)*`$"
                }
                MSFT_MicrosoftGraphAuthenticationAttributeCollectionInputConfiguration{
                    Attribute        = "displayName"
                    Label            = "Full Name"
                    InputType        = "text"
                    Hidden           = $false
                    Editable         = $true
                    Required         = $true
                    WriteToDirectory = $true
                    ValidationRegEx  = "^.*"
                }
                MSFT_MicrosoftGraphAuthenticationAttributeCollectionInputConfiguration{
                    Attribute        = "country"
                    Label            = "Country"
                    InputType        = "radioSingleSelect"
                    DefaultValue     = "CH"
                    Hidden           = $false
                    Editable         = $true
                    Required         = $false
                    WriteToDirectory = $true
                    ValidationRegEx  = "^.*"
                    Options          = @(
                        MSFT_MicrosoftGraphAuthenticationAttributeCollectionOptionConfiguration{
                            Label = "Switzerland"
                            Value = "CH"
                        }
                        MSFT_MicrosoftGraphAuthenticationAttributeCollectionOptionConfiguration{
                            Label = "Germany"
                            Value = "DE"
                        }
                    )
                }
            );
            Description           = "Sign-up and sign-in for customers of the online shop in Europe"; # Updated Property
            DisplayName           = "Online Shop Sign-up";
            IdentityProviders     = @("Email with password");
            IsSignUpAllowed       = $true;
            PageDescription       = "We need a few details to create your account";
            PageTitle             = "Create your account";
            Ensure                = "Present";
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
