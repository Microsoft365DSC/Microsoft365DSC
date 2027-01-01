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
        AADAppManagementPolicy "AADAppManagementPolicy-Example"
        {
            Description           = "Restricts client secrets and limits credential lifetimes to 90 days";
            DisplayName           = "Application Credential Restrictions";
            Ensure                = "Present";
            IsEnabled             = $True;
            Restrictions          = MSFT_AADAppManagementPolicyRestrictions{
                keyCredentials      = @(
                    MSFT_AADAppManagementPolicyRestrictionsCredential{
                        maxLifetime                         = "P90D"
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        restrictionType                     = "asymmetricKeyLifetime"
                        state                               = "enabled"
                    }
                )
                passwordCredentials = @(
                    MSFT_AADAppManagementPolicyRestrictionsCredential{
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        restrictionType                     = "passwordAddition"
                        state                               = "disabled" # Updated Property
                    }
                    MSFT_AADAppManagementPolicyRestrictionsCredential{
                        maxLifetime                         = "P90D"
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        restrictionType                     = "passwordLifetime"
                        state                               = "enabled"
                    }
                    MSFT_AADAppManagementPolicyRestrictionsCredential{
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        restrictionType                     = "symmetricKeyAddition"
                        state                               = "enabled"
                    }
                    MSFT_AADAppManagementPolicyRestrictionsCredential{
                        maxLifetime                         = "P90D"
                        restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                        restrictionType                     = "symmetricKeyLifetime"
                        state                               = "enabled"
                    }
                )
                applicationRestrictions      = MSFT_MicrosoftGraphCustomAppManagementApplicationConfiguration{
                    audiences      = MSFT_MicrosoftGraphAudiencesConfiguration{
                        azureAdMultipleOrgs      = MSFT_MicrosoftGraphAudienceRestriction{
                            restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                            state                               = "audit"
                        }
                        personalMicrosoftAccount = MSFT_MicrosoftGraphAudienceRestriction{
                            restrictForAppsCreatedAfterDateTime = "2026-01-01T00:00:00.0000000Z"
                            state                               = "enabled"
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
                }
                servicePrincipalRestrictions = MSFT_MicrosoftGraphCustomAppManagementServicePrincipalConfiguration{
                    credentials = MSFT_MicrosoftGraphServicePrincipalCredentialConfiguration{
                        credentialAddition                        = MSFT_MicrosoftGraphServicePrincipalCredentialAdditionRestriction{
                            excludeActors                                    = MSFT_MicrosoftGraphAppManagementPolicyActorExemptions{
                                customSecurityAttributes = @(
                                    MSFT_MicrosoftGraphCustomSecurityAttributeStringValueExemption{
                                        id        = "Operations_Automation"
                                        odataType = "#microsoft.graph.customSecurityAttributeStringValueExemption"
                                        operator  = "equals"
                                        value     = "Approved"
                                    }
                                )
                            }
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
                }
            };
            ApplicationId         = $ApplicationId;
            TenantId              = $TenantId;
            CertificateThumbprint = $CertificateThumbprint;
        }
    }
}
