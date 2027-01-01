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
        AADTenantAppManagementPolicy "AADTenantAppManagementPolicy-Example"
        {
            ApplicationRestrictions = MSFT_AADTenantAppManagementPolicyRestrictions{
                passwordCredentials = @(
                    MSFT_AADTenantAppManagementPolicyRestrictionsCredential{
                        restrictForAppsCreatedAfterDateTime = "1/1/2021 3:37:00 PM"
                        restrictionType                     = "passwordAddition"
                        state                               = "enabled"
                    }
                    MSFT_AADTenantAppManagementPolicyRestrictionsCredential{
                        maxLifetime                         = "P4DT12H30M5S"
                        restrictForAppsCreatedAfterDateTime = "1/1/2001 3:37:00 PM"
                        restrictionType                     = "passwordLifetime"
                        state                               = "enabled"
                    }
                    MSFT_AADTenantAppManagementPolicyRestrictionsCredential{
                        restrictForAppsCreatedAfterDateTime = "1/1/2002 3:37:00 PM"
                        restrictionType                     = "customPasswordAddition"
                        state                               = "enabled"
                    }
                    MSFT_AADTenantAppManagementPolicyRestrictionsCredential{
                        restrictForAppsCreatedAfterDateTime = "1/1/2003 3:37:00 PM"
                        restrictionType                     = "symmetricKeyAddition"
                        state                               = "enabled"
                    }
                    MSFT_AADTenantAppManagementPolicyRestrictionsCredential{
                        maxLifetime                         = "P40DT0H0M0S"
                        restrictForAppsCreatedAfterDateTime = "1/1/2004 3:37:00 PM"
                        restrictionType                     = "symmetricKeyLifetime"
                        state                               = "enabled"
                    }
                )
                keyCredentials      = @(
                    MSFT_AADTenantAppManagementPolicyRestrictionsCredential{
                        maxLifetime                         = "P30DT0H0M0S"
                        restrictForAppsCreatedAfterDateTime = "1/1/2015 3:37:00 PM"
                        restrictionType                     = "asymmetricKeyLifetime"
                        state                               = "enabled"
                    }
                )
                audiences      = MSFT_MicrosoftGraphAudiencesConfiguration{
                    azureAdMultipleOrgs      = MSFT_MicrosoftGraphAudienceRestriction{
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "audit"
                    }
                    personalMicrosoftAccount = MSFT_MicrosoftGraphAudienceRestriction{
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "audit"
                    }
                }
                identifierUris = MSFT_MicrosoftGraphIdentifierUriConfiguration{
                    nonDefaultUriAddition                    = MSFT_MicrosoftGraphIdentifierUriRestriction{
                        excludeAppsReceivingV2Tokens        = $true
                        excludeSaml                         = $true
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "audit"
                    }
                    uriAdditionWithoutUniqueTenantIdentifier = MSFT_MicrosoftGraphIdentifierUriRestriction{
                        excludeAppsReceivingV2Tokens        = $true
                        excludeSaml                         = $true
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "enabled"
                    }
                }
                redirectUris   = MSFT_MicrosoftGraphRedirectUriConfiguration{
                    uriWithBlockedDomain    = MSFT_MicrosoftGraphRedirectUriBlockedDomainConfiguration{
                        blockedDomains                      = @("tempuri.org")
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "enabled"
                    }
                    uriWithBlockedScheme    = MSFT_MicrosoftGraphRedirectUriBlockedSchemeConfiguration{
                        blockedSchemes                      = @("http")
                        publicClient                        = MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration{
                            exemptFormats = @("http://localhost")
                        }
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "audit"
                    }
                    uriWithoutAllowedDomain = MSFT_MicrosoftGraphRedirectUriAllowedDomainConfiguration{
                        allowedDomains                      = @("contoso.com", "fabrikam.com")
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "audit"
                    }
                    uriWithoutAllowedScheme = MSFT_MicrosoftGraphRedirectUriAllowedSchemeConfiguration{
                        allowedSchemes                      = @("https")
                        publicClient                        = MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration{
                            allowedSchemes = @("http", "msauth")
                        }
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "audit"
                    }
                    uriWithWildcard         = MSFT_MicrosoftGraphRedirectUriWildcardConfiguration{
                        excludeFormats                      = MSFT_MicrosoftGraphRedirectUriWildcardExcludeFormats{
                            excludeWildcardsInPath            = $false
                            excludeWildcardsInPathWithDomains = @("contoso.com")
                        }
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                               = "enabled"
                    }
                }
            };
            Description             = "Default tenant policy that enforces app management restrictions on applications and service principals. To apply policy to targeted resources, create a new policy under appManagementPolicies collection.";
            DisplayName             = "Default app management tenant policy";
            IsSingleInstance        = 'Yes';
            IsEnabled               = $True;
            ServicePrincipalRestrictions = MSFT_AADTenantAppManagementPolicyRestrictions{
                passwordCredentials = @(
                    MSFT_AADTenantAppManagementPolicyRestrictionsCredential{
                        maxLifetime                         = "P180D"
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        restrictionType                     = "passwordLifetime"
                        state                               = "enabled"
                    }
                )
                credentials         = MSFT_MicrosoftGraphServicePrincipalCredentialConfiguration{
                    credentialAddition                        = MSFT_MicrosoftGraphServicePrincipalCredentialAdditionRestriction{
                        excludeKeyCredentials                            = $true
                        excludePasswordCredentials                       = $false
                        excludeSaml                                      = $true
                        restrictForServicePrincipalsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                                            = "audit"
                    }
                    foreignServicePrincipalCredentialAddition = MSFT_MicrosoftGraphForeignServicePrincipalCredentialAdditionRestriction{
                        restrictForServicePrincipalsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        state                                            = "enabled"
                    }
                }
            };
            ApplicationId           = $ApplicationId;
            TenantId                = $TenantId;
            CertificateThumbprint   = $CertificateThumbprint;
        }
    }
}
