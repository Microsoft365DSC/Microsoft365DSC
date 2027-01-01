[CmdletBinding()]
param(
)
$M365DSCTestFolder = Join-Path -Path $PSScriptRoot `
    -ChildPath '..\..\Unit' `
    -Resolve
$CmdletModule = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Microsoft365.psm1' `
        -Resolve)
$GenericStubPath = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Generic.psm1' `
        -Resolve)
Import-Module -Name (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\UnitTestHelper.psm1' `
        -Resolve)

$Global:DscHelper = New-M365DscUnitTestHelper -StubModule $CmdletModule `
    -DscResource 'AADApplication' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {
            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName Update-MgBetaApplication -MockWith {
            }

            Mock -CommandName Update-MgBetaApplication -MockWith {
            }

            Mock -CommandName Remove-MgBetaApplication -MockWith {
            }

            Mock -CommandName Get-MgBetaDirectoryDeletedItemAsApplication -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
            }

            Mock -CommandName Get-MgBetaPolicyTokenLifetimePolicy -MockWith {
            }

            Mock -CommandName New-MgApplicationTokenLifetimePolicyByRef -MockWith {
            }

            Mock -CommandName Remove-MgApplicationTokenLifetimePolicyTokenLifetimePolicyByRef -MockWith {
            }

            Mock -CommandName New-MgBetaApplication -MockWith {
                return @{
                    ID    = '12345-12345-12345-12345-12345'
                    AppId = '12345-12345-12345-12345-12345'
                }
            }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgBetaApplication -MockWith { }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -MockWith {
                return @{
                    AppId       = '00000003-0000-0000-c000-000000000000'
                    DisplayName = 'Microsoft Graph'
                }
            }

            Mock -CommandName Get-MgServicePrincipal -MockWith {
                return @{
                    DisplayName = 'Microsoft Graph'
                    ObjectID = '12345-12345-12345-12345-12345'
                    AppRoles = @(@{Value = "User.Read.All";Id="123"})
                }
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstance =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The application should exist but it does not' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                     = 'App1'
                    Description                     = 'App description'
                    GroupMembershipClaims           = '0'
                    Homepage                        = 'https://app.contoso.com'
                    IdentifierUris                  = 'https://app.contoso.com'
                    KnownClientApplications         = ''
                    LogoutURL                       = 'https://app.contoso.com/logout'
                    PublicClient                    = $false
                    ReplyURLs                       = @('https://app.contoso.com')
                    IsDeviceOnlyAuthSupported       = $false
                    IsDisabled                      = $false
                    NativeAuthenticationApisEnabled = 'none'
                    Notes                           = 'Reviewed annually by the identity governance team'
                    SamlMetadataUrl                 = 'https://app.contoso.com/federationmetadata.xml'
                    Tags                            = @('Finance', 'Expense Reporting')
                    TokenEncryptionKeyId            = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    Api                             = [MSFT_MicrosoftGraphapiApplication] @{
                        Oauth2PermissionScopes    = @(
                            [MSFT_MicrosoftGraphAPIOauth2PermissionScopes] @{
                                adminConsentDisplayName = 'Read tasks'
                                isEnabled               = $true
                                type                    = 'User'
                                value                   = 'Task.Read'
                            }
                        )
                        PreAuthorizedApplications = @(
                            [MSFT_MicrosoftGraphPreAuthorizedApplication] @{
                                AppId         = 'Microsoft Graph'
                                PermissionIds = @('Task.Read')
                            }
                        )
                    }
                    Ensure                          = 'Present'
                    Credential                      = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return $null
                }
            }

            It 'Should return values from the get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaApplication' -Exactly 1
            }
            It 'Should return false from the test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Test() | Should -Be $false
            }
            It 'Should create the application from the set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaApplication' -Exactly 1 -ParameterFilter {
                    -not [System.String]::IsNullOrEmpty($BodyParameter.api.Oauth2PermissionScopes[0].id) -and
                    $BodyParameter.api.PreAuthorizedApplications[0].permissionIds -contains $BodyParameter.api.Oauth2PermissionScopes[0].id
                }
            }
        }

        Context -Name 'The application should exist and a soft-deleted instance exists' -Fixture {
            BeforeAll {
                $testParams = @{
                    AppId       = '22222222-2222-2222-2222-222222222222'
                    DisplayName = 'App1'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    if ($PesterBoundParameters.ContainsKey('ApplicationId'))
                    {
                        return @{
                            Id          = '11111111-1111-1111-1111-111111111111'
                            AppId       = '22222222-2222-2222-2222-222222222222'
                            DisplayName = 'App1'
                            Owners      = @()
                        }
                    }
                    return $null
                }

                Mock -CommandName Get-MgBetaDirectoryDeletedItemAsApplication -ParameterFilter {
                    $Filter -eq "AppId eq '22222222-2222-2222-2222-222222222222'"
                } -MockWith {
                    return @{
                        Id              = '11111111-1111-1111-1111-111111111111'
                        AppId           = '22222222-2222-2222-2222-222222222222'
                        DisplayName     = 'App1'
                        DeletedDateTime = [System.DateTime]::Now.AddDays(-1)
                    }
                }

                Mock -CommandName Restore-MgBetaDirectoryDeletedItem -MockWith {
                }
            }

            It 'Should restore the deleted application from the set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'Restore-MgBetaDirectoryDeletedItem' -Exactly 1 -ParameterFilter {
                    $DirectoryObjectId -eq '11111111-1111-1111-1111-111111111111'
                }
                Should -Invoke -CommandName 'New-MgBetaApplication' -Exactly 0
            }
        }

        Context -Name 'The application exists but it should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    ObjectId                  = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                    DisplayName               = 'App1'
                    Description               = 'App description'
                    GroupMembershipClaims     = '0'
                    Homepage                  = 'https://app.contoso.com'
                    IdentifierUris            = 'https://app.contoso.com'
                    KnownClientApplications   = ''
                    LogoutURL                 = 'https://app.contoso.com/logout'
                    PublicClient              = $false
                    ReplyURLs                 = 'https://app.contoso.com'
                    IsDeviceOnlyAuthSupported = $false
                    IsDisabled                = $false
                    NativeAuthenticationApisEnabled = 'none'
                    Notes                     = 'Reviewed annually by the identity governance team'
                    SamlMetadataUrl           = 'https://app.contoso.com/federationmetadata.xml'
                    Tags                      = @('Finance', 'Expense Reporting')
                    TokenEncryptionKeyId      = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    Ensure                    = 'Absent'
                    Credential                = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @{
                        DisplayName = 'App1'
                        Id = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        AvailableToOtherTenants = $false
                        Description = 'App description'
                        GroupMembershipClaims = 0
                        Homepage = 'https://app.contoso.com'
                        IdentifierUris = 'https://app.contoso.com'
                        KnownClientApplications = ''
                        LogoutURL = 'https://app.contoso.com/logout'
                        Oauth2RequirePostResponse = $false
                        PublicClient = $false
                        ReplyURLs = 'https://app.contoso.com'
                        IsDeviceOnlyAuthSupported = $false
                        IsDisabled = $false
                        NativeAuthenticationApisEnabled = 'none'
                        Notes = 'Reviewed annually by the identity governance team'
                        SamlMetadataUrl = 'https://app.contoso.com/federationmetadata.xml'
                        Tags = @('Expense Reporting', 'Finance')
                        TokenEncryptionKeyId = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    }
                }
            }

            It 'Should return values from the get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaApplication' -Exactly 1
            }

            It 'Should return false from the test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the app from the set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaApplication' -Exactly 1
            }
        }

        Context -Name 'The app exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                       = 'App1'
                    Description                       = 'App description'
                    GroupMembershipClaims             = '0'
                    Homepage                          = 'https://app.contoso.com'
                    IdentifierUris                    = 'https://app.contoso.com'
                    KnownClientApplications           = ''
                    LogoutURL                         = 'https://app.contoso.com/logout'
                    PublicClient                      = $false
                    ReplyURLs                         = 'https://app.contoso.com'
                    AppRoles                          = @(
                        [MSFT_MicrosoftGraphappRole] @{
                            AllowedMemberTypes = @('Application')
                            Id = 'Task Reader'
                            IsEnabled = $True
                            Origin = 'Application'
                            Description = 'Readers have ability to read task'
                            Value = 'Task.Read'
                            DisplayName = 'Readers'
                        }
                        [MSFT_MicrosoftGraphappRole] @{
                            AllowedMemberTypes = @('Application')
                            Id = 'Task Writer'
                            IsEnabled = $True
                            Origin = 'Application'
                            Description = 'Writers have ability to write task'
                            Value = 'Task.Write'
                            DisplayName = 'Writers'
                        }
                    )
                    PasswordCredentials               = @(
                        [MSFT_MicrosoftGraphpasswordCredential] @{
                            KeyId = 'keyid'
                            EndDateTime = '2025-03-15T19:50:29.0310000+00:00'
                            Hint = 'VsO'
                            DisplayName = 'Super Secret'
                            StartDateTime = '2024-09-16T19:50:29.0310000+00:00'
                        }
                    )
                    KeyCredentials                    = @(
                        [MSFT_MicrosoftGraphkeyCredential] @{
                            Usage = 'Verify'
                            StartDateTime = '2024-09-25T09:13:11.0000000+00:00'
                            Type = 'AsymmetricX509Cert'
                            KeyId = 'Key ID'
                            EndDateTime = '2025-09-25T09:33:11.0000000+00:00'
                            DisplayName = 'anexas_test_2'
                        }
                    )
                    OptionalClaims                    = [MSFT_MicrosoftGraphoptionalClaims] @{
                        Saml2Token = @(
                            [MSFT_MicrosoftGraphOptionalClaim] @{
                                Name = 'groups'
                                Essential = $False
                            }
                        )
                        AccessToken = @(
                            [MSFT_MicrosoftGraphOptionalClaim] @{
                                Name = 'groups'
                                Essential = $False
                            }
                        )
                        IdToken = @(
                            [MSFT_MicrosoftGraphOptionalClaim] @{
                                Name = 'acrs'
                                Essential = $False
                            }
                            [MSFT_MicrosoftGraphOptionalClaim] @{
                                Name = 'groups'
                                Essential = $False
                            }
                        )
                    }
                    AuthenticationBehaviors           = [MSFT_MicrosoftGraphauthenticationBehaviors] @{
                             blockAzureADGraphAccess       = 'false'
                             coopEnforcement               = 'true'
                             extendRefreshTokenLifetime    = 'false'
                             removeUnverifiedEmailClaim    = 'true'
                     }
                    Api                               = [MSFT_MicrosoftGraphapiApplication] @{
                        PreAuthorizedApplications = @(
                            [MSFT_MicrosoftGraphPreAuthorizedApplication] @{
                                AppId = 'Microsoft Graph'
                                PermissionIds = @('12345-12345-12345-12345-12345')
                            }
                        )
                    }
                    IsDeviceOnlyAuthSupported         = $false
                    IsDisabled                        = $false
                    NativeAuthenticationApisEnabled   = 'none'
                    Notes                             = 'Reviewed annually by the identity governance team'
                    SamlMetadataUrl                   = 'https://app.contoso.com/federationmetadata.xml'
                    Tags                              = @('Finance', 'Expense Reporting')
                    TokenEncryptionKeyId              = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    EnableIdTokenIssuance             = $true
                    EnableAccessTokenIssuance         = $false
                    ServicePrincipalLockConfiguration = [MSFT_AADApplicationServicePrincipalLockConfiguration] @{
                        IsEnabled        = $true
                        AllProperties    = $true
                        EnforcementScope = 'everywhere'
                    }
                    ParentalControlSettings           = [MSFT_MicrosoftGraphParentalControlSettings] @{
                        CountriesBlockedForMinors = @('CH')
                        LegalAgeGroupRule         = 'BlockMinors'
                    }
                    SignInAudienceRestrictions        = [MSFT_MicrosoftGraphSignInAudienceRestrictions] @{
                        AllowedTenantIds = @('72f988bf-86f1-41af-91ab-2d7cd011db47')
                        odataType        = '#microsoft.graph.allowedTenantsAudience'
                    }
                    RequestSignatureVerification      = [MSFT_AADApplicationRequestSignatureVerification] @{
                        IsSignedRequestRequired = $true
                        AllowedWeakAlgorithms   = 'rsaSha1'
                    }
                    Ensure                            = 'Present'
                    Credential                        = $Credential
                }
                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @{
                        DisplayName                       = 'App1'
                        Id                                = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        Description                       = 'App description'
                        GroupMembershipClaims             = 0
                        SignInAudience                    = 'AzureADMyOrg'
                        servicePrincipalLockConfiguration = @{
                            isEnabled                  = $true
                            allProperties              = $true
                            credentialsWithUsageSign   = $null
                            credentialsWithUsageVerify = $null
                            identifierUris             = $null
                            tokenEncryptionKeyId       = $null
                            enforcementScope           = 'everywhere'
                        }
                        parentalControlSettings           = @{
                            countriesBlockedForMinors = @('CH')
                            legalAgeGroupRule         = 'BlockMinors'
                        }
                        signInAudienceRestrictions        = @{
                            '@odata.type'       = '#microsoft.graph.allowedTenantsAudience'
                            allowedTenantIds    = @('72f988bf-86f1-41af-91ab-2d7cd011db47')
                            isHomeTenantAllowed = $true
                        }
                        requestSignatureVerification      = @{
                            isSignedRequestRequired = $true
                            allowedWeakAlgorithms   = 'rsaSha1'
                        }
                        IsDeviceOnlyAuthSupported         = $false
                        IsDisabled                        = $false
                        NativeAuthenticationApisEnabled   = 'none'
                        Notes                             = 'Reviewed annually by the identity governance team'
                        SamlMetadataUrl                   = 'https://app.contoso.com/federationmetadata.xml'
                        Tags                              = @('Expense Reporting', 'Finance')
                        TokenEncryptionKeyId              = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                        OptionalClaims                    = @{
                            Saml2Token = @(
                                @{
                                    Name = 'groups'
                                    Essential = $False
                                }
                            )
                            AccessToken = @(
                                @{
                                    Name = 'groups'
                                    Essential = $False
                                }
                            )
                            IdToken = @(
                                @{
                                    Name = 'acrs'
                                    Essential = $False
                                }
                                @{
                                    Name = 'groups'
                                    Essential = $False
                                }
                            )
                        }
                        Web                               = @{
                            HomepageUrl           = 'https://app.contoso.com'
                            LogoutURL             = 'https://app.contoso.com/logout'
                            RedirectUris          = @('https://app.contoso.com')
                            implicitGrantSettings = @{
                                enableIdTokenIssuance     = $true
                                enableAccessTokenIssuance = $false
                            }
                        }
                        AppRoles                          = @(
                            @{
                                AllowedMemberTypes = @('Application')
                                Id = 'Task Reader'
                                IsEnabled = $True
                                Origin = 'Application'
                                Description = 'Readers have ability to read task'
                                Value = 'Task.Read'
                                DisplayName = 'Readers'
                            }
                            @{
                                AllowedMemberTypes = @('Application')
                                Id = 'Task Writer'
                                IsEnabled = $True
                                Origin = 'Application'
                                Description = 'Writers have ability to write task'
                                Value = 'Task.Write'
                                DisplayName = 'Writers'
                            }
                        )
                        KeyCredentials                    = @(
                            @{
                                Usage = 'Verify'
                                StartDateTime = '2024-09-25T09:13:11.0000000+00:00'
                                Type = 'AsymmetricX509Cert'
                                KeyId = 'Key ID'
                                EndDateTime = '2025-09-25T09:33:11.0000000+00:00'
                                DisplayName = 'anexas_test_2'
                            }
                        )
                        PasswordCredentials               = @(
                            @{
                                KeyId = 'keyid'
                                EndDateTime = '2025-03-15T19:50:29.0310000+00:00'
                                Hint = 'VsO'
                                DisplayName = 'Super Secret'
                                StartDateTime = '2024-09-16T19:50:29.0310000+00:00'
                            }
                        )
                        API                               = @{
                            KnownClientApplications = ''
                            PreAuthorizedApplications = @(
                                @{
                                    AppId = '12345-12345-12345-12345-12345'
                                    PermissionIds = @('12345-12345-12345-12345-12345')
                                }
                            )
                            OAuth2PermissionScopes = @(
                                @{
                                    Id = '12345-12345-12345-12345-12345'
                                    Value = '12345-12345-12345-12345-12345'
                                }
                            )
                        }
                        IdentifierUris                    = @('https://app.contoso.com')
                        Oauth2RequirePostResponse         = $false
                        PublicClient                      = $false
                        AuthenticationBehaviors           = @{
                            blockAzureADGraphAccess       = 'false'
                            coopEnforcement               = 'true'
                            extendRefreshTokenLifetime    = 'false'
                            removeUnverifiedEmailClaim    = 'true'
                        }
                    }
                }
            }

            It 'Should return Values from the get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Get().ToHashtable()
                Should -Invoke -CommandName 'Get-MgBetaApplication' -Exactly 1
                $result.ServicePrincipalLockConfiguration.EnforcementScope | Should -Be 'everywhere'
                $result.RequestSignatureVerification.IsSignedRequestRequired | Should -Be $true
                $result.EnableIdTokenIssuance | Should -Be $true
                $result.EnableAccessTokenIssuance | Should -Be $false
            }

            It 'Should return true from the test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should ignore PasswordCredentials in the test method' {
                $params = $testParams.Clone()
                $params.PasswordCredentials = @(
                    [MSFT_MicrosoftGraphpasswordCredential] @{
                        KeyId       = 'otherkeyid'
                        DisplayName = 'Rotated Secret'
                        Hint        = 'Abc'
                    }
                )
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $params).Test() | Should -Be $true
            }
        }

        Context -Name 'Values are not in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                       = 'App1'
                    Description                       = 'App description'
                    GroupMembershipClaims             = '0'
                    Homepage                          = 'https://app1.contoso.com' #drift
                    IdentifierUris                    = 'https://app.contoso.com'
                    KnownClientApplications           = ''
                    LogoutURL                         = 'https://app.contoso.com/logout'
                    PublicClient                      = $false
                    ReplyURLs                         = 'https://app.contoso.com'
                    IsDeviceOnlyAuthSupported         = $false
                    IsDisabled                        = $true
                    NativeAuthenticationApisEnabled   = 'none'
                    Notes                             = 'Reviewed annually by the identity governance team'
                    SamlMetadataUrl                   = 'https://app.contoso.com/federationmetadata.xml'
                    Tags                              = @('Finance', 'Expense Reporting')
                    TokenEncryptionKeyId              = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    EnableIdTokenIssuance             = $false
                    EnableAccessTokenIssuance         = $true
                    ServicePrincipalLockConfiguration = [MSFT_AADApplicationServicePrincipalLockConfiguration] @{
                        IsEnabled        = $true
                        AllProperties    = $true
                        EnforcementScope = 'everywhere'
                    }
                    ParentalControlSettings           = [MSFT_MicrosoftGraphParentalControlSettings] @{
                        CountriesBlockedForMinors = @('CH')
                        LegalAgeGroupRule         = 'BlockMinors'
                    }
                    SignInAudienceRestrictions        = [MSFT_MicrosoftGraphSignInAudienceRestrictions] @{
                        AllowedTenantIds = @('72f988bf-86f1-41af-91ab-2d7cd011db47')
                        odataType        = '#microsoft.graph.allowedTenantsAudience'
                    }
                    RequestSignatureVerification      = [MSFT_AADApplicationRequestSignatureVerification] @{
                        IsSignedRequestRequired = $true
                        AllowedWeakAlgorithms   = 'rsaSha1'
                    }
                    Api                               = [MSFT_MicrosoftGraphapiApplication] @{
                        PreAuthorizedApplications = @(
                            [MSFT_MicrosoftGraphPreAuthorizedApplication] @{
                                AppId         = 'Microsoft Graph'
                                PermissionIds = @('Task.Read')
                            }
                        )
                    }
                    Ensure                            = 'Present'
                    Credential                        = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @{
                        DisplayName                       = 'App1'
                        Id                                = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        AvailableToOtherTenants           = $false
                        servicePrincipalLockConfiguration = @{
                            isEnabled        = $true
                            allProperties    = $true
                            enforcementScope = 'foreignTenantOnly'
                        }
                        parentalControlSettings           = @{
                            countriesBlockedForMinors = @('CH')
                            legalAgeGroupRule         = 'Allow'
                        }
                        signInAudienceRestrictions        = @{
                            '@odata.type'       = '#microsoft.graph.unrestrictedAudience'
                            allowedTenantIds    = @('72f988bf-86f1-41af-91ab-2d7cd011db47')
                            isHomeTenantAllowed = $true
                        }
                        requestSignatureVerification      = @{
                            isSignedRequestRequired = $false
                            allowedWeakAlgorithms   = 'rsaSha1'
                        }
                        Web                               = @{
                            implicitGrantSettings = @{
                                enableIdTokenIssuance     = $true
                                enableAccessTokenIssuance = $false
                            }
                        }
                        API                               = @{
                            PreAuthorizedApplications = @()
                            OAuth2PermissionScopes    = @(
                                @{
                                    Id    = '6a5b2c1d-3e4f-4a5b-8c6d-7e8f9a0b1c2d'
                                    Value = 'Task.Read'
                                }
                            )
                        }
                        Description                       = 'App description'
                        GroupMembershipClaims             = 0
                        Homepage                          = 'https://app.contoso.com'
                        IdentifierUris                    = 'https://app.contoso.com'
                        KnownClientApplications           = ''
                        LogoutURL                         = 'https://app.contoso.com/logout'
                        Oauth2RequirePostResponse         = $false
                        PublicClient                      = $false
                        ReplyURLs                         = 'https://app.contoso.com'
                        IsDeviceOnlyAuthSupported         = $false
                        IsDisabled                        = $false
                        NativeAuthenticationApisEnabled   = 'none'
                        Notes                             = 'Reviewed annually by the identity governance team'
                        SamlMetadataUrl                   = 'https://app.contoso.com/federationmetadata.xml'
                        Tags                              = @('Expense Reporting', 'Finance')
                        TokenEncryptionKeyId              = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    }
                }
            }

            It 'Should return values from the get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Get().ToHashtable()
                Should -Invoke -CommandName 'Get-MgBetaApplication' -Exactly 1
            }

            It 'Should return false from the test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaApplication' -Exactly 1
                Should -Invoke -CommandName 'Update-MgBetaApplication' -ParameterFilter {
                    $BodyParameter.servicePrincipalLockConfiguration.enforcementScope -eq 'everywhere' -and
                    $BodyParameter.requestSignatureVerification.isSignedRequestRequired -eq $true -and
                    $BodyParameter.parentalControlSettings.legalAgeGroupRule -eq 'BlockMinors' -and
                    $BodyParameter.signInAudienceRestrictions.'@odata.type' -eq '#microsoft.graph.allowedTenantsAudience' -and
                    $BodyParameter.web.implicitGrantSettings.enableIdTokenIssuance -eq $false -and
                    $BodyParameter.web.implicitGrantSettings.enableAccessTokenIssuance -eq $true -and
                    $BodyParameter.api.PreAuthorizedApplications.permissionIds -contains '6a5b2c1d-3e4f-4a5b-8c6d-7e8f9a0b1c2d'
                } -Exactly 1
            }
        }

        Context -Name 'AppRoles are not in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'App1'
                    AppRoles    = @(
                        [MSFT_MicrosoftGraphappRole] @{
                            AllowedMemberTypes = @('Application')
                            Id                 = 'Task Reader'
                            IsEnabled          = $True
                            Origin             = 'Application'
                            Description        = 'Readers have ability to read and list tasks'
                            Value              = 'Task.Read'
                            DisplayName        = 'Readers'
                        }
                    )
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @{
                        DisplayName = 'App1'
                        Id          = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        AppId       = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        AppRoles    = $Script:CurrentAppRoles
                    }
                }
            }

            It 'Disables only the roles to remove before removing them' {
                $Script:CurrentAppRoles = @(
                    @{ AllowedMemberTypes = @('Application'); Id = 'Task Reader'; IsEnabled = $true; Origin = 'Application'; Description = 'Readers have ability to read task'; Value = 'Task.Read'; DisplayName = 'Readers' }
                    @{ AllowedMemberTypes = @('Application'); Id = 'Task Writer'; IsEnabled = $true; Origin = 'Application'; Description = 'Writers have ability to write task'; Value = 'Task.Write'; DisplayName = 'Writers' }
                )
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaApplication' -Exactly 1 -ParameterFilter {
                    $AppRoles.Count -eq 2 -and ($AppRoles | Where-Object { $_.displayName -eq 'Readers' }).isEnabled -and
                    -not ($AppRoles | Where-Object { $_.displayName -eq 'Writers' }).isEnabled
                }
                Should -Invoke -CommandName 'Update-MgBetaApplication' -Exactly 1 -ParameterFilter {
                    $AppRoles.Count -eq 1 -and $AppRoles[0].displayName -eq 'Readers' -and $AppRoles[0].isEnabled
                }
            }

            It 'Updates the roles in a single call when no role is removed' {
                $Script:CurrentAppRoles = @(
                    @{ AllowedMemberTypes = @('Application'); Id = 'Task Reader'; IsEnabled = $true; Origin = 'Application'; Description = 'Readers have ability to read task'; Value = 'Task.Read'; DisplayName = 'Readers' }
                )
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaApplication' -Exactly 1 -ParameterFilter { $null -ne $AppRoles }
            }
        }

        Context -Name 'Assigning Authentication Behaviors to a new Application' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName               = 'App1'
                    Description               = 'App description'
                    GroupMembershipClaims     = '0'
                    IdentifierUris            = 'https://app.contoso.com'
                    KnownClientApplications   = ''
                    LogoutURL                 = 'https://app.contoso.com/logout'
                    PublicClient              = $false
                    ReplyURLs                 = 'https://app.contoso.com'
                    AuthenticationBehaviors   = [MSFT_MicrosoftGraphauthenticationBehaviors] @{
                            blockAzureADGraphAccess       = 'false'
                            coopEnforcement               = 'true'
                            extendRefreshTokenLifetime    = 'false'
                            removeUnverifiedEmailClaim    = 'true'
                    }
                    IsDeviceOnlyAuthSupported = $false
                    IsDisabled                = $false
                    NativeAuthenticationApisEnabled = 'none'
                    Notes                     = 'Reviewed annually by the identity governance team'
                    SamlMetadataUrl           = 'https://app.contoso.com/federationmetadata.xml'
                    Tags                      = @('Finance', 'Expense Reporting')
                    TokenEncryptionKeyId      = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    Ensure                  = 'Present'
                    Credential              = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @(
                        @{
                            id = '12345-12345-12345-12345-12345'
                            appId = '12345-12345-12345-12345-12345'
                            DisplayName               = 'App1'
                        }
                    )
                }
            }

            It 'Should return values from the get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Get().ToHashtable()
                Should -Invoke -CommandName 'Get-MgBetaApplication' -Exactly 1
            }

            It 'Should return false from the test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the new method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaApplication' -Exactly 2
            }
        }

        Context -Name 'Assigning RequiredResourceAccess to a new Application' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName               = 'App1'
                    Description               = 'App description'
                    GroupMembershipClaims     = '0'
                    IdentifierUris            = 'https://app.contoso.com'
                    KnownClientApplications   = ''
                    LogoutURL                 = 'https://app.contoso.com/logout'
                    PublicClient              = $false
                    ReplyURLs                 = 'https://app.contoso.com'
                    RequiredResourceAccess    = @([MSFT_AADApplicationPermission] @{
                            Name                = 'User.Read'
                            Type                = 'Delegated'
                            SourceAPI           = 'Microsoft Graph'
                            AdminConsentGranted = $false
                        }
                        [MSFT_AADApplicationPermission] @{
                            Name                = 'User.ReadWrite.All'
                            type                = 'Delegated'
                            SourceAPI           = 'Microsoft Graph'
                            AdminConsentGranted = $True
                        }
                        [MSFT_AADApplicationPermission] @{
                            Name                = 'User.Read.All'
                            type                = 'AppOnly'
                            SourceAPI           = 'Microsoft Graph'
                            AdminConsentGranted = $True
                        }
                    )
                    IsDeviceOnlyAuthSupported = $false
                    IsDisabled                = $false
                    NativeAuthenticationApisEnabled = 'none'
                    Notes                     = 'Reviewed annually by the identity governance team'
                    SamlMetadataUrl           = 'https://app.contoso.com/federationmetadata.xml'
                    Tags                      = @('Finance', 'Expense Reporting')
                    TokenEncryptionKeyId      = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    Ensure                  = 'Present'
                    Credential              = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return $null
                }
            }

            It 'Should return values from the get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Get().ToHashtable()
                Should -Invoke -CommandName 'Get-MgBetaApplication' -Exactly 1
            }

            It 'Should return false from the test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the new method' {
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaApplication' -Exactly 1
            }

            It 'Should compare the admin consent and warn in the set method' {
                $Script:roleAssignments = @(@{ AppRoleId = '3'; ResourceId = 'GraphPrincipalId' })
                Mock -CommandName Write-Warning -MockWith {
                }
                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @{
                        Id                     = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        AppId                  = '12345-12345-12345-12345-12345'
                        DisplayName            = 'App1'
                        RequiredResourceAccess = @(
                            @{
                                ResourceAppId  = 'GraphAppId'
                                ResourceAccess = @(
                                    @{ Id = '1'; Type = 'Scope' }
                                    @{ Id = '2'; Type = 'Scope' }
                                    @{ Id = '3'; Type = 'Role' }
                                )
                            }
                        )
                    }
                }
                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        @{ id = 'AppServicePrincipal'; body = @{ value = @(@{ id = 'AppPrincipalId' }) } }
                        @{
                            id   = 'SourceAPI|GraphAppId'
                            body = @{
                                value = @(
                                    @{
                                        id                        = 'GraphPrincipalId'
                                        displayName               = 'Microsoft Graph'
                                        publishedPermissionScopes = @(@{ id = '1'; value = 'User.Read' }, @{ id = '2'; value = 'User.ReadWrite.All' })
                                        appRoles                  = @(@{ id = '3'; value = 'User.Read.All' })
                                    }
                                )
                            }
                        }
                        @{
                            id   = 'oAuth2grant'
                            body = @{
                                value = @(
                                    @{ consentType = 'AllPrincipals'; resourceId = 'GraphPrincipalId'; scope = 'User.ReadWrite.All' }
                                    @{ consentType = 'Principal'; resourceId = 'GraphPrincipalId'; scope = 'User.Read' }
                                    @{ consentType = 'AllPrincipals'; resourceId = 'OtherPrincipalId'; scope = 'User.Read' }
                                )
                            }
                        }
                        @{ id = 'roleAssignments'; body = @{ value = $Script:roleAssignments } }
                    )
                }
                $params = @{
                    DisplayName            = 'App1'
                    RequiredResourceAccess = $testParams.RequiredResourceAccess
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }

                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $params).Test() | Should -Be $true

                $Script:roleAssignments = @(@{ AppRoleId = '3'; ResourceId = 'OtherPrincipalId' })
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $params).Test() | Should -BeFalse

                $Script:roleAssignments = @()
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $params).Test() | Should -Be $false
                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $params).Set()
                Should -Invoke -CommandName Write-Warning -Exactly 1 -ParameterFilter { $Message -like '*{Microsoft Graph/User.Read.All}*' }
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @{
                        DisplayName = 'App1'
                        Id = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        AvailableToOtherTenants = $false
                        Description = 'App description'
                        GroupMembershipClaims = 0
                        Homepage = 'https://app.contoso.com'
                        IdentifierUris = 'https://app.contoso.com'
                        KnownClientApplications = ''
                        LogoutURL = 'https://app.contoso.com/logout'
                        Oauth2RequirePostResponse = $false
                        PublicClient = $false
                        ReplyURLs = 'https://app.contoso.com'
                        IsDeviceOnlyAuthSupported = $false
                        IsDisabled = $false
                        NativeAuthenticationApisEnabled = 'none'
                        Notes = 'Reviewed annually by the identity governance team'
                        SamlMetadataUrl = 'https://app.contoso.com/federationmetadata.xml'
                        Tags = @('Expense Reporting', 'Finance')
                        TokenEncryptionKeyId = '2b5d1c0f-6a72-4b19-9e27-8c5a3d94f1ab'
                    }
                }
            }

            It 'Should reverse engineer resource from the export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADApplication' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }

            It 'Should write one warning and only read the failed application again when the policies are refused' {
                Mock -CommandName Write-Warning -MockWith {
                }
                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    $responses = foreach ($request in $Requests)
                    {
                        $responseStatus = 200
                        if ($request.url -like '*/onPremisesPublishing' -or $request.url -like '*22222222*/tokenLifetimePolicies')
                        {
                            $responseStatus = 403
                        }
                        @{ id = $request.id; status = $responseStatus; body = @{ value = @() } }
                    }
                    if (-not $SkipErrorCheck)
                    {
                        throw 'Insufficient privileges to complete the operation.'
                    }
                    return $responses
                }
                $applications = @(
                    @{ Id = '11111111-1111-1111-1111-111111111111' }
                    @{ Id = '22222222-2222-2222-2222-222222222222' }
                )

                $instance = New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams
                $instance.PrefetchNavigationWindow($applications, 0, 250)

                Should -Invoke -CommandName Write-Warning -Exactly 1
                $instance.ResourceCache['NavigationCache'].Keys | Should -Be '11111111-1111-1111-1111-111111111111'
            }
        }

        Context -Name 'Existing owners are preserved when Owners is not specified' -Fixture {
            BeforeAll {
                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @{
                        DisplayName = 'App1'
                        Id          = '5dcb2237-c61b-4258-9c85-eae2aaeba9d6'
                        AppId       = '22222222-2222-2222-2222-222222222222'
                        Description = 'Old description'
                    }
                }

                Mock -CommandName Get-MgApplicationOwner -MockWith {
                    return @(
                        @{
                            Id                = 'owner-object-id-1'
                            userPrincipalName = 'owner1@contoso.com'
                        }
                    )
                }

                Mock -CommandName Get-M365DSCUserIdByPrincipalName -MockWith {
                    return 'owner-object-id-1'
                }

                Mock -CommandName Remove-MgApplicationOwnerDirectoryObjectByRef -MockWith {
                }
            }

            It 'Should not remove existing owners when Owners is not specified' {
                $testParams = @{
                    DisplayName = 'App1'
                    Description = 'Updated description'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaApplication -Exactly 1
                Should -Invoke -CommandName Remove-MgApplicationOwnerDirectoryObjectByRef -Exactly 0
            }

            It 'Should remove existing owners when Owners is explicitly set to an empty array' {
                $testParams = @{
                    DisplayName = 'App1'
                    Description = 'Updated description'
                    Owners      = @()
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                (New-M365DSCResourceInstance -ResourceName 'AADApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-MgApplicationOwnerDirectoryObjectByRef -Exactly 1
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
