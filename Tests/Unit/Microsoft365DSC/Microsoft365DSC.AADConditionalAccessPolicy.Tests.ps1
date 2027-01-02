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
    -DscResource 'AADConditionalAccessPolicy' -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope

        BeforeAll {
            $secpasswd = ConvertTo-SecureString ((New-Guid).ToString()) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgUser -MockWith {
                return @{
                    Id                = '76d3c3f6-8269-462b-9385-37435cb33f1e'
                    UserPrincipalName = 'alexw@contoso.com'
                }
            }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -ParameterFilter { $GroupId -eq 'f1eb1a09-c0c2-4df4-9e69-fee01f00db31' } -MockWith {
                return @{
                    Id          = 'f1eb1a09-c0c2-4df4-9e69-fee01f00db31'
                    DisplayName = 'Group 01'
                }
            }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -ParameterFilter { $Filter -eq "DisplayName eq 'Group 01'" } -MockWith {
                return @(@{
                    Id          = 'f1eb1a09-c0c2-4df4-9e69-fee01f00db31'
                    DisplayName = 'Group 01'
                })
            }
            Mock -CommandName Get-MgDirectoryRoleTemplate -MockWith {
                return @{
                    Id          = '17315797-102d-40b4-93e0-432062caca18'
                    DisplayName = 'Compliance Administrator'
                }
            }
            Mock -CommandName Get-MgBetaIdentityConditionalAccessNamedLocation -MockWith {
                return @{
                    Id          = '9e4ca5f3-0ba9-4257-b906-74d3038ac970'
                    DisplayName = 'Contoso LAN'
                }
            }
            Mock -CommandName Get-MgBetaPolicyAuthenticationStrengthPolicy -MockWith {
                return @{
                    Id          = "00000000-0000-0000-0000-000000000004"
                    DisplayName = "Phishing-resistant MFA"
                }
            }
            Mock -CommandName Get-MgBetaAgreement -MockWith {
                return @(
                    @{
                        Id          = '4a2f1c8b-1b59-4f0e-9d21-2f8e5c3d7a10'
                        DisplayName = 'Contractor Data Handling Agreement'
                    },
                    @{
                        Id          = 'b7c3e5d9-6f42-4a1b-8c07-19d4e2f6a5b3'
                        DisplayName = 'Employee Acceptable Use Policy'
                    }
                )
            }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgBetaApplication -MockWith { }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -MockWith { }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -ParameterFilter {
                $Filter -in @("appId eq '00000012-0000-0000-c000-000000000000'", "displayName eq 'Microsoft Rights Management Services'")
            } -MockWith {
                return @{
                    AppId       = '00000012-0000-0000-c000-000000000000'
                    DisplayName = 'Microsoft Rights Management Services'
                }
            }

            Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                return @{
                    Id              = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                    DisplayName     = 'Allin'
                    State           = 'disabled'
                    Conditions      = @{
                        Applications     = @{
                            IncludeApplications = @('All')
                            ExcludeApplications = @('00000012-0000-0000-c000-000000000000', 'Office365')
                            IncludeUserActions  = @('urn:user:registersecurityinfo')
                        }
                        Users            = @{
                            IncludeUsers  = 'All'
                            ExcludeUsers  = '76d3c3f6-8269-462b-9385-37435cb33f1e'
                            IncludeGroups = @('f1eb1a09-c0c2-4df4-9e69-fee01f00db31')
                            ExcludeGroups = @('f1eb1a09-c0c2-4df4-9e69-fee01f00db31')
                            IncludeRoles  = @('17315797-102d-40b4-93e0-432062caca18')
                            ExcludeRoles  = @('17315797-102d-40b4-93e0-432062caca18')
                            IncludeGuestsOrExternalUsers = @{
                                guestOrExternalUserTypes = 'b2bCollaborationGuest'
                                externalTenants          = @{
                                    membershipKind       = 'enumerated'
                                    members = @('11111111-1111-1111-1111-111111111111')
                                }
                            }
                            ExcludeGuestsOrExternalUsers = @{
                                guestOrExternalUserTypes = 'internalGuest,b2bCollaborationMember'
                                externalTenants          = @{
                                    membershipKind       = 'all'
                                }
                            }
                        }
                        Platforms        = @{
                            IncludePlatforms = @('Android', 'IOS')
                            ExcludePlatforms = @('Windows', 'WindowsPhone', 'MacOS')
                        }
                        Locations        = @{
                            IncludeLocations = 'AllTrusted'
                            ExcludeLocations = '9e4ca5f3-0ba9-4257-b906-74d3038ac970'
                        }
                        Devices          = @{
                            IncludeDevices = @('All')
                            ExcludeDevices = @('Compliant', 'DomainJoined')
                            DeviceFilter   = @{
                                Mode = @('exclude')
                                Rule = @('device.isCompliant -eq True -or device.trustType -eq "ServerAD"')
                            }
                        }
                        ClientAppTypes   = @('Browser', 'MobileAppsAndDesktopClients')
                        SignInRiskLevels = @('High')
                        UserRiskLevels   = @('High')
                        ServicePrincipalRiskLevels = @('High')
                    }
                    GrantControls   = @{
                        Operator       = 'AND'
                        BuiltInControls = @('Mfa', 'CompliantDevice', 'DomainJoinedDevice', 'ApprovedApplication', 'CompliantApplication')
                        AuthenticationStrength = @{
                            Id = "00000000-0000-0000-0000-000000000004"
                        }
                    }
                    SessionControls = @{
                        ApplicationEnforcedRestrictions = @{
                            IsEnabled = $True
                        }
                        CloudAppSecurity                = @{
                            IsEnabled            = $True
                            CloudAppSecurityType = 'MonitorOnly'
                        }
                        ContinuousAccessEvaluation = @{
                            mode = 'strictLocation'
                        }
                        SecureSignInSession            = @{
                            IsEnabled = $True
                        }
                        SignInFrequency                 = @{
                            IsEnabled          = $True
                            Type               = 'Days'
                            Value              = 5
                            AuthenticationType = 'primaryAndSecondaryAuthentication'
                        }
                        PersistentBrowser               = @{
                            IsEnabled = $True
                            Mode      = 'Always'
                        }
                        disableResilienceDefaults       = $true
                    }
                }
            }

            Mock -CommandName New-MgBetaIdentityConditionalAccessPolicy -MockWith {
            }

            Mock -CommandName Update-MgBetaIdentityConditionalAccessPolicy -MockWith {
            }

            Mock -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -MockWith {
            }

            Mock -CommandName Remove-MgBetaIdentityConditionalAccessPolicy -MockWith {
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstance =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name "When Conditional Access Policy doesn't exist but should" -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationStrength               = "Phishing-resistant MFA"
                    BuiltInControls                      = @('Mfa', 'CompliantDevice', 'DomainJoinedDevice', 'ApprovedApplication', 'CompliantApplication')
                    ClientAppTypes                       = @('Browser', 'MobileAppsAndDesktopClients')
                    CloudAppSecurityIsEnabled            = $True
                    CloudAppSecurityType                 = 'MonitorOnly'
                    ContinuousAccessEvaluationMode       = 'strictLocation'
                    DisplayName                          = 'Allin'
                    Ensure                               = 'Present'
                    ExcludeApplications                  = @('Microsoft Rights Management Services', 'Office365')
                    ExcludeGroups                        = @('Group 01')
                    ExcludeLocations                     = 'Contoso LAN'
                    ExcludePlatforms                     = @('Windows', 'WindowsPhone', 'MacOS')
                    ExcludeRoles                         = @('Compliance Administrator')
                    ExcludeUsers                         = 'alexw@contoso.com'
                    ExcludeExternalTenantsMembers        = @()
                    ExcludeExternalTenantsMembershipKind = 'all'
                    ExcludeGuestOrExternalUserTypes      = @('internalGuest', 'b2bCollaborationMember')
                    Credential                           = $Credscredential
                    GrantControlOperator                 = 'AND'
                    Id                                   = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                    IncludeApplications                  = @('All')
                    IncludeGroups                        = @('Group 01')
                    IncludeLocations                     = 'AllTrusted'
                    IncludePlatforms                     = @('Android', 'IOS')
                    IncludeRoles                         = @('Compliance Administrator')
                    IncludeUserActions                   = @('urn:user:registersecurityinfo')
                    IncludeUsers                         = 'All'
                    IncludeExternalTenantsMembers        = @('11111111-1111-1111-1111-111111111111')
                    IncludeExternalTenantsMembershipKind = 'enumerated'
                    IncludeGuestOrExternalUserTypes      = @('b2bCollaborationGuest')
                    PersistentBrowserIsEnabled           = $True
                    PersistentBrowserMode                = 'Always'
                    DisableResilienceDefaultsIsEnabled   = $True
                    SecureSignInSessionIsEnabled         = $True
                    SignInFrequencyAuthenticationType    = 'primaryAndSecondaryAuthentication'
                    SignInFrequencyIsEnabled             = $True
                    SignInFrequencyType                  = 'Days'
                    SignInFrequencyValue                 = 5
                    SignInRiskLevels                     = @('High')
                    State                                = 'disabled'
                    UserRiskLevels                       = @('High')
                    DeviceFilterMode                     = 'exclude'
                    DeviceFilterRule                     = 'device.isCompliant -eq True -or device.trustType -eq "ServerAD"'
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return $null
                }
            }

            It 'Should return absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the policy in the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -ParameterFilter {
                    ($BodyParameter.conditions.platforms.includePlatforms -join ',') -ceq 'android,iOS' -and
                    ($BodyParameter.conditions.platforms.excludePlatforms -join ',') -ceq 'windows,windowsPhone,macOS'
                }
            }
        }

        Context -Name 'Continuous access evaluation as the only session control' -Fixture {
            BeforeEach {
                $testParams = @{
                    DisplayName                    = 'Block outside trusted locations'
                    Credential                     = $Credscredential
                    Ensure                         = 'Present'
                    State                          = 'enabled'
                    IncludeApplications            = @('All')
                    IncludeUsers                   = @('All')
                    IncludeLocations               = @('All')
                    ExcludeLocations               = @('AllTrusted')
                    GrantControlOperator           = 'OR'
                    BuiltInControls                = @('block')
                    ContinuousAccessEvaluationMode = 'strictLocation'
                }
                $Script:locationPolicy = @{
                    Id            = 'LocationPolicy'
                    DisplayName   = $testParams.DisplayName
                    State         = 'enabled'
                    Conditions    = @{
                        Applications = @{ IncludeApplications = @('All') }
                        Users        = @{ IncludeUsers = @('All') }
                        Locations    = @{ IncludeLocations = @('All'); ExcludeLocations = @('AllTrusted') }
                    }
                    GrantControls = @{ Operator = 'OR'; BuiltInControls = @('block') }
                }
                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return $Script:locationPolicy
                }
            }

            It 'Should include strict location enforcement when creating the policy' {
                $Script:locationPolicy = $null
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $BodyParameter.grantControls.builtInControls -contains 'block' -and
                    $BodyParameter.sessionControls.continuousAccessEvaluation.mode -ceq 'strictLocation'
                }
            }

            It 'Should update the missing session control and detect when the policy matches' {
                $resource = New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams
                $resource.Test() | Should -BeFalse
                $Global:AllDrifts.DriftInfo.PropertyName | Should -Be 'ContinuousAccessEvaluationMode'
                $resource.Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $BodyParameter.sessionControls.continuousAccessEvaluation.mode -ceq 'strictLocation'
                }
                $Script:locationPolicy.SessionControls = @{ ContinuousAccessEvaluation = @{ Mode = 'strictLocation' } }
                $resource.Test() | Should -BeTrue
            }

            It 'Should omit sessionControls when no session control is configured' {
                $testParams.Remove('ContinuousAccessEvaluationMode')
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    -not $BodyParameter.ContainsKey('sessionControls')
                }
            }

            It 'Should create a policy that only disables continuous access evaluation' {
                $Script:locationPolicy = $null
                $testParams.Remove('GrantControlOperator')
                $testParams.Remove('BuiltInControls')
                $testParams.Remove('IncludeLocations')
                $testParams.Remove('ExcludeLocations')
                $testParams.ContinuousAccessEvaluationMode = 'disabled'
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $BodyParameter.sessionControls.continuousAccessEvaluation.mode -ceq 'disabled'
                }
            }
        }

        Context -Name 'Policy exists but is not in the Desired State' -Fixture {
            BeforeAll {
                $testParams = @{
                    ApplicationEnforcedRestrictionsIsEnabled = $True
                    AuthenticationStrength                   = "Phishing-resistant MFA"
                    BuiltInControls                          = @('Mfa', 'CompliantDevice', 'DomainJoinedDevice', 'ApprovedApplication', 'CompliantApplication')
                    ClientAppTypes                           = @('Browser', 'MobileAppsAndDesktopClients')
                    CloudAppSecurityIsEnabled                = $True
                    CloudAppSecurityType                     = 'MonitorOnly'
                    ContinuousAccessEvaluationMode           = 'strictLocation'
                    DisplayName                              = 'Allin'
                    Ensure                                   = 'Present'
                    ExcludeApplications                      = @('Microsoft Rights Management Services', 'Office365')
                    ExcludeGroups                            = @('Group 01')
                    ExcludeLocations                         = 'Contoso LAN'
                    ExcludePlatforms                         = @('Windows', 'WindowsPhone', 'MacOS')
                    ExcludeRoles                             = @('Compliance Administrator')
                    ExcludeUsers                             = 'alexw@contoso.com'
                    ExcludeExternalTenantsMembers            = @()
                    ExcludeExternalTenantsMembershipKind     = 'all'
                    ExcludeGuestOrExternalUserTypes          = @('internalGuest', 'b2bCollaborationMember')
                    Credential                               = $Credscredential
                    GrantControlOperator                     = 'AND'
                    Id                                       = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                    IncludeApplications                      = @('All')
                    IncludeGroups                            = @('Group 01')
                    IncludeLocations                         = 'AllTrusted'
                    IncludePlatforms                         = @('Android', 'IOS')
                    IncludeRoles                             = @('Compliance Administrator')
                    IncludeUserActions                       = @('urn:user:registersecurityinfo')
                    IncludeUsers                             = 'All'
                    IncludeExternalTenantsMembers            = @('11111111-1111-1111-1111-111111111111')
                    IncludeExternalTenantsMembershipKind     = 'enumerated'
                    IncludeGuestOrExternalUserTypes          = @('b2bCollaborationGuest')
                    PersistentBrowserIsEnabled               = $True
                    PersistentBrowserMode                    = 'Always'
                    DisableResilienceDefaultsIsEnabled       = $True
                    ServicePrincipalRiskLevels               = @('High')
                    SecureSignInSessionIsEnabled             = $True
                    SignInFrequencyAuthenticationType        = 'primaryAndSecondaryAuthentication'
                    SignInFrequencyIsEnabled                 = $True
                    SignInFrequencyType                      = 'Days'
                    SignInFrequencyValue                     = 5
                    SignInRiskLevels                         = @('High')
                    State                                    = 'enabled' # Drift
                    UserRiskLevels                           = @('High')
                    DeviceFilterMode                         = 'exclude'
                    DeviceFilterRule                         = 'device.isCompliant -eq True -or device.trustType -eq "ServerAD"'
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the settings from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1
            }
        }

        Context -Name 'Policy exists but is not in the Desired State. Not all params specified' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                              = 'Allin'
                    Ensure                                   = 'Present'
                    Credential                               = $Credscredential
                    State                                    = 'enabled' # Drift
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the settings from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1
            }
        }

        Context -Name 'Policy exists and is already in the Desired State' -Fixture {
            BeforeAll {
                $testParams = @{
                    ApplicationEnforcedRestrictionsIsEnabled = $True
                    AuthenticationStrength                   = "Phishing-resistant MFA"
                    BuiltInControls                          = @('Mfa', 'CompliantDevice', 'DomainJoinedDevice', 'ApprovedApplication', 'CompliantApplication')
                    ClientAppTypes                           = @('Browser', 'MobileAppsAndDesktopClients')
                    CloudAppSecurityIsEnabled                = $True
                    CloudAppSecurityType                     = 'MonitorOnly'
                    ContinuousAccessEvaluationMode           = 'strictLocation'
                    DisplayName                              = 'Allin'
                    Ensure                                   = 'Present'
                    ExcludeApplications                      = @('Microsoft Rights Management Services', 'Office365')
                    ExcludeGroups                            = @('Group 01')
                    ExcludeLocations                         = 'Contoso LAN'
                    ExcludePlatforms                         = @('Windows', 'WindowsPhone', 'MacOS')
                    ExcludeRoles                             = @('Compliance Administrator')
                    ExcludeUsers                             = 'alexw@contoso.com'
                    ExcludeExternalTenantsMembers            = @()
                    ExcludeExternalTenantsMembershipKind     = 'all'
                    ExcludeGuestOrExternalUserTypes          = @('internalGuest', 'b2bCollaborationMember')
                    Credential                               = $Credscredential
                    GrantControlOperator                     = 'AND'
                    Id                                       = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                    IncludeApplications                      = @('All')
                    IncludeGroups                            = @('Group 01')
                    IncludeLocations                         = 'AllTrusted'
                    IncludePlatforms                         = @('Android', 'IOS')
                    IncludeRoles                             = @('Compliance Administrator')
                    IncludeUserActions                       = @('urn:user:registersecurityinfo')
                    IncludeUsers                             = 'All'
                    IncludeExternalTenantsMembers            = @('11111111-1111-1111-1111-111111111111')
                    IncludeExternalTenantsMembershipKind     = 'enumerated'
                    IncludeGuestOrExternalUserTypes          = @('b2bCollaborationGuest')
                    PersistentBrowserIsEnabled               = $True
                    PersistentBrowserMode                    = 'Always'
                    DisableResilienceDefaultsIsEnabled       = $True
                    SecureSignInSessionIsEnabled             = $True
                    SignInFrequencyAuthenticationType        = 'primaryAndSecondaryAuthentication'
                    SignInFrequencyIsEnabled                 = $True
                    SignInFrequencyType                      = 'Days'
                    SignInFrequencyValue                     = 5
                    SignInRiskLevels                         = @('High')
                    State                                    = 'disabled'
                    UserRiskLevels                           = @('High')
                    DeviceFilterMode                         = 'exclude'
                    DeviceFilterRule                         = 'device.isCompliant -eq True -or device.trustType -eq "ServerAD"'
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'Policy exists but it should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    ApplicationEnforcedRestrictionsIsEnabled = $True
                    AuthenticationStrength                   = "Phishing-resistant MFA"
                    BuiltInControls                          = @('Mfa', 'CompliantDevice', 'DomainJoinedDevice', 'ApprovedApplication', 'CompliantApplication')
                    ClientAppTypes                           = @('Browser', 'MobileAppsAndDesktopClients')
                    CloudAppSecurityIsEnabled                = $True
                    CloudAppSecurityType                     = 'MonitorOnly'
                    ContinuousAccessEvaluationMode           = 'strictLocation'
                    DisplayName                              = 'Allin'
                    Ensure                                   = 'Absent'
                    ExcludeApplications                      = @('Microsoft Rights Management Services', 'Office365')
                    ExcludeGroups                            = @('Group 01')
                    ExcludeLocations                         = 'Contoso LAN'
                    ExcludePlatforms                         = @('Windows', 'WindowsPhone', 'MacOS')
                    ExcludeRoles                             = @('Compliance Administrator')
                    ExcludeUsers                             = 'alexw@contoso.com'
                    Credential                               = $Credscredential
                    GrantControlOperator                     = 'AND'
                    Id                                       = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                    IncludeApplications                      = @('All')
                    IncludeGroups                            = @('Group 01')
                    IncludeLocations                         = 'AllTrusted'
                    IncludePlatforms                         = @('Android', 'IOS')
                    IncludeRoles                             = @('Compliance Administrator')
                    IncludeUserActions                       = @('urn:user:registersecurityinfo')
                    IncludeUsers                             = 'All'
                    PersistentBrowserIsEnabled               = $True
                    PersistentBrowserMode                    = 'Always'
                    DisableResilienceDefaultsIsEnabled       = $True
                    SecureSignInSessionIsEnabled             = $True
                    SignInFrequencyAuthenticationType        = 'primaryAndSecondaryAuthentication'
                    SignInFrequencyIsEnabled                 = $True
                    SignInFrequencyType                      = 'Days'
                    SignInFrequencyValue                     = 5
                    SignInRiskLevels                         = @('High')
                    State                                    = 'disabled'
                    UserRiskLevels                           = @('High')
                    DeviceFilterMode                         = 'exclude'
                    DeviceFilterRule                         = 'device.isCompliant -eq True -or device.trustType -eq "ServerAD"'
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-MgBetaIdentityConditionalAccessPolicy -Exactly 1
            }
        }

        Context -Name 'ServicePrincipal filter with a single custom security attribute that exists in the tenant' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                  = 'Allin'
                    Ensure                       = 'Present'
                    Credential                   = $Credscredential
                    State                        = 'disabled'
                    IncludeApplications          = @('All')
                    IncludeUsers                 = 'All'
                    ServicePrincipalFilterMode   = 'include'
                    ServicePrincipalFilterRule   = "CustomSecurityAttribute.AttributeSet_MyAttribute -eq 'Value1'"
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id          = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName = 'Allin'
                        State       = 'disabled'
                        Conditions  = @{
                            Applications        = @{
                                IncludeApplications = @('All')
                            }
                            Users               = @{
                                IncludeUsers = 'All'
                            }
                            ClientApplications  = @{
                                IncludeServicePrincipals = @()
                                ExcludeServicePrincipals = @()
                                ServicePrincipalFilter   = @{
                                    Mode = 'include'
                                    Rule = "CustomSecurityAttribute.AttributeSet_MyAttribute -eq 'Value1'"
                                }
                            }
                        }
                        GrantControls   = $null
                        SessionControls = $null
                    }
                }

                Mock -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -MockWith {
                    return @(
                        @{ id = 'AttributeSet_MyAttribute' }
                    )
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return the correct ServicePrincipalFilterMode from Get' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).ServicePrincipalFilterMode | Should -Be 'include'
            }

            It 'Should return the correct ServicePrincipalFilterRule from Get' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).ServicePrincipalFilterRule | Should -Be "CustomSecurityAttribute.AttributeSet_MyAttribute -eq 'Value1'"
            }

            It 'Should return true from the Test method when in desired state' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should validate the attributes and update the policy when applying the filter' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -Exactly 1
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1
            }
        }

        Context -Name 'ServicePrincipal filter with multiple custom security attributes that all exist in the tenant' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                  = 'Allin'
                    Ensure                       = 'Present'
                    Credential                   = $Credscredential
                    State                        = 'disabled'
                    IncludeApplications          = @('All')
                    IncludeUsers                 = 'All'
                    ServicePrincipalFilterMode   = 'exclude'
                    ServicePrincipalFilterRule   = "CustomSecurityAttribute.Set1_AttrA -eq 'Foo' -or CustomSecurityAttribute.Set2_AttrB -eq 'Bar'"
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id          = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName = 'Allin'
                        State       = 'disabled'
                        Conditions  = @{
                            Applications        = @{
                                IncludeApplications = @('All')
                            }
                            Users               = @{
                                IncludeUsers = 'All'
                            }
                            ClientApplications  = @{
                                IncludeServicePrincipals = @()
                                ExcludeServicePrincipals = @()
                                ServicePrincipalFilter   = @{
                                    Mode = 'exclude'
                                    Rule = "CustomSecurityAttribute.Set1_AttrA -eq 'Foo' -or CustomSecurityAttribute.Set2_AttrB -eq 'Bar'"
                                }
                            }
                        }
                        GrantControls   = $null
                        SessionControls = $null
                    }
                }

                Mock -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -MockWith {
                    return @(
                        @{ id = 'Set1_AttrA' }
                        @{ id = 'Set2_AttrB' }
                    )
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return the correct ServicePrincipalFilterMode from Get' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).ServicePrincipalFilterMode | Should -Be 'exclude'
            }

            It 'Should return the correct ServicePrincipalFilterRule from Get' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).ServicePrincipalFilterRule | Should -Be "CustomSecurityAttribute.Set1_AttrA -eq 'Foo' -or CustomSecurityAttribute.Set2_AttrB -eq 'Bar'"
            }

            It 'Should return true from the Test method when in desired state' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should validate the attributes and update the policy when applying the filter' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -Exactly 1
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1
            }
        }

        Context -Name 'ServicePrincipal filter with a custom security attribute that does not exist in the tenant' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                  = 'Allin'
                    Ensure                       = 'Present'
                    Credential                   = $Credscredential
                    State                        = 'disabled'
                    IncludeApplications          = @('All')
                    IncludeUsers                 = 'All'
                    ServicePrincipalFilterMode   = 'include'
                    ServicePrincipalFilterRule   = "CustomSecurityAttribute.AttributeSet_NonExistent -eq 'Value1'"
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return $null
                }

                Mock -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -MockWith {
                    return @(

                    )
                }
            }

            It 'Should return absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should throw when applying a filter that references a missing custom attribute' {
                { (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set() } | Should -Throw
            }
        }

        Context -Name 'ServicePrincipal filter drift - mode changed' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                  = 'Allin'
                    Ensure                       = 'Present'
                    Credential                   = $Credscredential
                    State                        = 'disabled'
                    IncludeApplications          = @('All')
                    IncludeUsers                 = 'All'
                    ServicePrincipalFilterMode   = 'exclude'
                    ServicePrincipalFilterRule   = "CustomSecurityAttribute.AttributeSet_MyAttribute -eq 'Value1'"
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id          = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName = 'Allin'
                        State       = 'disabled'
                        Conditions  = @{
                            Applications        = @{
                                IncludeApplications = @('All')
                            }
                            Users               = @{
                                IncludeUsers = 'All'
                            }
                            ClientApplications  = @{
                                IncludeServicePrincipals = @()
                                ExcludeServicePrincipals = @()
                                ServicePrincipalFilter   = @{
                                    Mode = 'include'  # drifted - policy has 'include', desired is 'exclude'
                                    Rule = "CustomSecurityAttribute.AttributeSet_MyAttribute -eq 'Value1'"
                                }
                            }
                        }
                        GrantControls   = $null
                        SessionControls = $null
                    }
                }

                Mock -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -MockWith {
                    return @(
                        @{ id = 'AttributeSet_MyAttribute' }
                    )
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method when ServicePrincipalFilterMode has drifted' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should validate attributes and update the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -Exactly 1
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1
            }
        }

        Context -Name 'ServicePrincipal filter drift - rule changed' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                  = 'Allin'
                    Ensure                       = 'Present'
                    Credential                   = $Credscredential
                    State                        = 'disabled'
                    IncludeApplications          = @('All')
                    IncludeUsers                 = 'All'
                    ServicePrincipalFilterMode   = 'include'
                    ServicePrincipalFilterRule   = "CustomSecurityAttribute.AttributeSet_MyAttribute -eq 'NewValue'"
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id          = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName = 'Allin'
                        State       = 'disabled'
                        Conditions  = @{
                            Applications        = @{
                                IncludeApplications = @('All')
                            }
                            Users               = @{
                                IncludeUsers = 'All'
                            }
                            ClientApplications  = @{
                                IncludeServicePrincipals = @()
                                ExcludeServicePrincipals = @()
                                ServicePrincipalFilter   = @{
                                    Mode = 'include'
                                    Rule = "CustomSecurityAttribute.AttributeSet_MyAttribute -eq 'OldValue'"  # drifted
                                }
                            }
                        }
                        GrantControls   = $null
                        SessionControls = $null
                    }
                }

                Mock -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -MockWith {
                    return @(
                        @{ id = 'AttributeSet_MyAttribute' }
                    )
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method when ServicePrincipalFilterRule has drifted' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should validate attributes and update the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -Exactly 1
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1
            }
        }

        Context -Name 'Policy requires two terms of use' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName          = 'Allin'
                    Ensure               = 'Present'
                    Credential           = $Credscredential
                    State                = 'disabled'
                    IncludeApplications  = @('All')
                    IncludeUsers         = 'All'
                    GrantControlOperator = 'AND'
                    BuiltInControls      = @('Mfa')
                    TermsOfUse           = @('Contractor Data Handling Agreement', 'Employee Acceptable Use Policy')
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id              = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName     = 'Allin'
                        State           = 'disabled'
                        Conditions      = @{
                            Applications = @{
                                IncludeApplications = @('All')
                            }
                            Users        = @{
                                IncludeUsers = 'All'
                            }
                        }
                        GrantControls   = @{
                            Operator        = 'AND'
                            BuiltInControls = @('Mfa')
                            TermsOfUse      = @('4a2f1c8b-1b59-4f0e-9d21-2f8e5c3d7a10', 'b7c3e5d9-6f42-4a1b-8c07-19d4e2f6a5b3')
                        }
                        SessionControls = $null
                    }
                }
            }

            It 'Should resolve every terms of use id from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()
                $result.TermsOfUse | Should -Be @('Contractor Data Handling Agreement', 'Employee Acceptable Use Policy')
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should send every terms of use id from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -ParameterFilter {
                    $BodyParameter.grantControls.termsOfUse.Count -eq 2 -and
                    $BodyParameter.grantControls.termsOfUse[0] -eq '4a2f1c8b-1b59-4f0e-9d21-2f8e5c3d7a10' -and
                    $BodyParameter.grantControls.termsOfUse[1] -eq 'b7c3e5d9-6f42-4a1b-8c07-19d4e2f6a5b3'
                }
            }
        }

        Context -Name 'Policy requires no terms of use' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                        = 'Allin'
                    Ensure                             = 'Present'
                    Credential                         = $Credscredential
                    State                              = 'disabled'
                    IncludeApplications                = @('All')
                    IncludeUsers                       = 'All'
                    GrantControlOperator               = 'AND'
                    BuiltInControls                    = @('Mfa')
                    DisableResilienceDefaultsIsEnabled = $false
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id              = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName     = 'Allin'
                        State           = 'disabled'
                        Conditions      = @{
                            Applications = @{
                                IncludeApplications = @('All')
                            }
                            Users        = @{
                                IncludeUsers = 'All'
                            }
                        }
                        GrantControls   = @{
                            Operator        = 'AND'
                            BuiltInControls = @('Mfa')
                        }
                        SessionControls = $null
                    }
                }
            }

            It 'Should return an empty terms of use collection from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()
                $result.TermsOfUse -is [System.String[]] | Should -BeTrue
                $result.TermsOfUse | Should -BeNullOrEmpty
                $result.DisableResilienceDefaultsIsEnabled | Should -Be $false
                Should -Invoke -CommandName Get-MgBetaAgreement -Exactly 0
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'Terms of use that the tenant does not have' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName          = 'Allin'
                    Ensure               = 'Present'
                    Credential           = $Credscredential
                    State                = 'disabled'
                    IncludeApplications  = @('All')
                    IncludeUsers         = 'All'
                    GrantControlOperator = 'AND'
                    BuiltInControls      = @('Mfa')
                    TermsOfUse           = @('Vendor Confidentiality Agreement')
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id              = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName     = 'Allin'
                        State           = 'disabled'
                        Conditions      = @{
                            Applications = @{
                                IncludeApplications = @('All')
                            }
                            Users        = @{
                                IncludeUsers = 'All'
                            }
                        }
                        GrantControls   = @{
                            Operator        = 'AND'
                            BuiltInControls = @('Mfa')
                        }
                        SessionControls = $null
                    }
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should omit the terms of use grant control from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -ParameterFilter {
                    -not $BodyParameter.grantControls.ContainsKey('termsOfUse')
                }
            }
        }

        Context -Name 'Service principals are configured by display name and by ID' -Fixture {
            BeforeAll {
                $namedId = '11111111-1111-1111-1111-111111111111'
                $declaredId = '22222222-2222-2222-2222-222222222222'
                $missingId = '33333333-3333-3333-3333-333333333333'
                $testParams = @{
                    DisplayName              = 'Allin'
                    Ensure                   = 'Present'
                    Credential               = $Credential
                    IncludeServicePrincipals = @('App 01', $declaredId)
                    ExcludeServicePrincipals = @('App 01')
                }

                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @{
                        Id          = 'bcc0cf19-ee89-46f0-8e12-4b89123ee6f9'
                        DisplayName = 'Allin'
                        Conditions  = @{
                            ClientApplications = @{ IncludeServicePrincipals = @($namedId, $declaredId); ExcludeServicePrincipals = @($namedId, $missingId) }
                        }
                    }
                }
                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -MockWith { }
                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -ParameterFilter { $ServicePrincipalId -in @($namedId, $declaredId) -or $Filter -eq "displayName eq 'App 01'" } -MockWith {
                    return @{ Id = $namedId; DisplayName = 'App 01' }
                }
            }

            It 'Should return names, declared IDs and IDs that do not exist from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get()
                $result.IncludeServicePrincipals | Should -Be @('App 01', $declaredId)
                $result.ExcludeServicePrincipals | Should -Be @('App 01', $missingId)
            }

            It 'Should send IDs from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -ParameterFilter {
                    $clientApplications = $BodyParameter.conditions.clientApplications
                    "$($clientApplications.includeServicePrincipals)" -eq "$namedId $declaredId" -and "$($clientApplications.excludeServicePrincipals)" -eq $namedId
                }
            }

            It 'Should throw when a display name cannot be resolved' {
                $params = @{ DisplayName = 'Allin'; Ensure = 'Present'; Credential = $Credential; IncludeServicePrincipals = @('App 02') }
                { (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $params).Set() } | Should -Throw '*service principal {App 02}*'

                $params = @{ DisplayName = 'Allin'; Ensure = 'Present'; Credential = $Credential; ExcludeApplications = @('Office365', 'App 03') }
                { (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $params).Set() } | Should -Throw '*application {App 03} in ExcludeApplications*'
            }
        }

        Context -Name 'Agent identity conditions' -Fixture {
            BeforeEach {
                $agentId = '44444444-4444-4444-4444-444444444444'
                $otherAgentId = '55555555-5555-5555-5555-555555555555'
                $testParams = @{
                    DisplayName          = 'Block high-risk agents'
                    Ensure               = 'Present'
                    State                = 'disabled'
                    Credential           = $Credscredential
                    IncludeApplications  = @('All')
                    GrantControlOperator = 'OR'
                    BuiltInControls      = @('block')
                }
                $Script:agentPolicy = @{
                    Id            = 'AgentPolicy'
                    DisplayName   = $testParams.DisplayName
                    State         = 'disabled'
                    Conditions    = @{
                        Applications       = @{ IncludeApplications = @('All') }
                        ClientApplications = @{
                            IncludeServicePrincipals        = @()
                            ExcludeServicePrincipals        = @()
                            IncludeAgentIdServicePrincipals = @('All')
                            ExcludeAgentIdServicePrincipals = @()
                        }
                        AgentIdRiskLevels  = 'high'
                    }
                    GrantControls = @{ Operator = 'OR'; BuiltInControls = @('block') }
                }
                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return $Script:agentPolicy
                }
                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -MockWith { }
                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -ParameterFilter {
                    $ServicePrincipalId -eq $agentId -or $Filter -eq "displayName eq 'Invoice agent'"
                } -MockWith {
                    return @{ Id = $agentId; DisplayName = 'Invoice agent'; ServicePrincipalType = 'ServiceIdentity' }
                }
            }

            It 'Should export the agent target and risk level of a disabled block policy' {
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADConditionalAccessPolicy' -MethodName 'Export' -Parameters @{ Credential = $Credscredential }
                $result | Should -Match 'IncludeAgentIdServicePrincipals\s*=\s*@\("All"\)'
                $result | Should -Match 'AgentIdRiskLevels\s*=\s*@\("high"\)'
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -Exactly 0 -Scope It
            }

            It 'Should detect a change to the excluded agent from the retrieved configuration' {
                $Script:agentPolicy.Conditions.ClientApplications.ExcludeAgentIdServicePrincipals = @($agentId)
                $current = (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get().ToHashtable()
                $current.Credential = $Credscredential
                $resource = New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $current
                $resource.Test() | Should -BeTrue
                $Script:agentPolicy.Conditions.ClientApplications.ExcludeAgentIdServicePrincipals = @($otherAgentId)
                $resource.Test() | Should -BeFalse
                $Global:AllDrifts.DriftInfo.PropertyName | Should -Be 'ExcludeAgentIdServicePrincipals'
            }

            It 'Should read agent names, declared IDs, the filter, and multiple risk levels' {
                $testParams.IncludeAgentIdServicePrincipals = @('Invoice agent', $otherAgentId)
                $clients = $Script:agentPolicy.Conditions.ClientApplications
                $clients.IncludeAgentIdServicePrincipals = @($agentId, $otherAgentId)
                $clients.AgentIdServicePrincipalFilter = @{
                    Mode = 'exclude'
                    Rule = "CustomSecurityAttribute.Finance_Department -eq 'Payroll'"
                }
                $Script:agentPolicy.Conditions.AgentIdRiskLevels = 'medium, high'
                $result = (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get()
                $result.IncludeAgentIdServicePrincipals | Should -Be @('Invoice agent', $otherAgentId)
                $result.AgentIdServicePrincipalFilterMode | Should -Be 'exclude'
                $result.AgentIdServicePrincipalFilterRule | Should -Be $clients.AgentIdServicePrincipalFilter.Rule
                $result.AgentIdRiskLevels | Should -Be @('medium', 'high')
            }

            It 'Should create an agent policy with All, an exclusion by name, and a risk condition' {
                $Script:agentPolicy = $null
                $testParams.IncludeAgentIdServicePrincipals = @('All')
                $testParams.ExcludeAgentIdServicePrincipals = @('Invoice agent')
                $testParams.AgentIdRiskLevels = @('high')
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $conditions = $BodyParameter.conditions
                    $conditions.clientApplications.includeAgentIdServicePrincipals[0] -ceq 'All' -and
                    $conditions.clientApplications.excludeAgentIdServicePrincipals[0] -eq $agentId -and
                    $conditions.agentIdRiskLevels -ceq 'high' -and -not $conditions.ContainsKey('users')
                }
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -Exactly 1 -Scope It
            }

            It 'Should update the agent ID, filter, and comma-separated risk levels' {
                $testParams.IncludeAgentIdServicePrincipals = @($agentId)
                $testParams.AgentIdServicePrincipalFilterMode = 'include'
                $testParams.AgentIdServicePrincipalFilterRule = "CustomSecurityAttribute.Finance_Department -eq 'Payroll'"
                $testParams.AgentIdRiskLevels = @('low', 'medium')
                Mock -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -MockWith {
                    return @(@{ Id = 'Finance_Department' })
                }
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $clients = $BodyParameter.conditions.clientApplications
                    $clients.includeAgentIdServicePrincipals[0] -eq $agentId -and
                    $clients.agentIdServicePrincipalFilter.mode -ceq 'include' -and
                    $clients.agentIdServicePrincipalFilter.rule -eq $testParams.AgentIdServicePrincipalFilterRule -and
                    $BodyParameter.conditions.agentIdRiskLevels -ceq 'low,medium'
                }
                Should -Invoke -CommandName Get-MgDirectoryCustomSecurityAttributeDefinition -Exactly 1 -Scope It
            }

            It 'Should send an empty list to remove the last agent exclusion' {
                $Script:agentPolicy.Conditions.ClientApplications.ExcludeAgentIdServicePrincipals = @($agentId)
                $testParams.IncludeAgentIdServicePrincipals = @('All')
                $testParams.ExcludeAgentIdServicePrincipals = @()
                $resource = New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams
                $resource.Test() | Should -BeFalse
                $resource.Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $clients = $BodyParameter.conditions.clientApplications
                    $clients.ContainsKey('excludeAgentIdServicePrincipals') -and
                    $clients.excludeAgentIdServicePrincipals -is [array] -and $clients.excludeAgentIdServicePrincipals.Count -eq 0
                }
                $Script:agentPolicy.Conditions.ClientApplications.ExcludeAgentIdServicePrincipals = @()
                $resource.Test() | Should -BeTrue
            }

            It 'Should find an agent by name when its blueprint principal has the same name' {
                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -ParameterFilter {
                    $Filter -eq "displayName eq 'Invoice agent'"
                } -MockWith {
                    return @(
                        @{ Id = '66666666-6666-6666-6666-666666666666'; DisplayName = 'Invoice agent'; ServicePrincipalType = 'Application' }
                        @{ Id = $agentId; DisplayName = 'Invoice agent'; ServicePrincipalType = 'ServiceIdentity' }
                    )
                }
                $testParams.IncludeAgentIdServicePrincipals = @('Invoice agent')
                $resource = New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams
                $resource.Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    "$($BodyParameter.conditions.clientApplications.includeAgentIdServicePrincipals)" -eq $agentId
                }
                $Script:agentPolicy.Conditions.ClientApplications.IncludeAgentIdServicePrincipals = @($agentId)
                $resource.Get().IncludeAgentIdServicePrincipals | Should -Be @('Invoice agent')
            }

            It 'Should keep the ID of an agent named <_>' -ForEach @('All', '44444444-4444-4444-4444-444444444444') {
                $agentName = $_
                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgServicePrincipal -ParameterFilter {
                    $ServicePrincipalId -eq $otherAgentId
                } -MockWith {
                    return @{ Id = $otherAgentId; DisplayName = $agentName; ServicePrincipalType = 'ServiceIdentity' }
                }
                $clients = $Script:agentPolicy.Conditions.ClientApplications
                $clients.IncludeAgentIdServicePrincipals = @($otherAgentId)
                $clients.ExcludeAgentIdServicePrincipals = @($otherAgentId)
                $result = (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Get()
                $result.IncludeAgentIdServicePrincipals | Should -Be @($otherAgentId)
                $result.ExcludeAgentIdServicePrincipals | Should -Be @($otherAgentId)

                $testParams.IncludeAgentIdServicePrincipals = @($agentName)
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Test() | Should -BeFalse
            }

            It 'Should reject an incomplete agent filter before sending a policy' {
                $testParams.IncludeAgentIdServicePrincipals = @('All')
                $testParams.AgentIdServicePrincipalFilterMode = 'exclude'
                { (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set() } | Should -Throw '*AgentIdServicePrincipalFilterRule*'
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 0 -Scope It
            }

            It 'Should omit empty agent lists when applying a user policy' {
                $testParams.IncludeUsers = @('All')
                $testParams.IncludeAgentIdServicePrincipals = @()
                $testParams.ExcludeAgentIdServicePrincipals = @()
                $testParams.AgentIdRiskLevels = @()
                $Script:agentPolicy = $null
                (New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    -not $BodyParameter.conditions.ContainsKey('clientApplications') -and
                    -not $BodyParameter.conditions.ContainsKey('agentIdRiskLevels')
                }
            }

            It 'Should not add agent conditions to a service principal policy' {
                $testParams.IncludeServicePrincipals = @('ServicePrincipalsInMyTenant')
                $Script:agentPolicy.Conditions.Remove('AgentIdRiskLevels')
                $clients = $Script:agentPolicy.Conditions.ClientApplications
                $clients.IncludeServicePrincipals = @('ServicePrincipalsInMyTenant')
                $clients.IncludeAgentIdServicePrincipals = @()
                $resource = New-M365DSCResourceInstance -ResourceName 'AADConditionalAccessPolicy' -Property $testParams
                $resource.Test() | Should -BeTrue
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADConditionalAccessPolicy' -MethodName 'Export' -Parameters @{ Credential = $Credscredential }
                $result | Should -Not -Match 'AgentId'
                $resource.Set()
                Should -Invoke -CommandName Update-MgBetaIdentityConditionalAccessPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $conditions = $BodyParameter.conditions
                    $conditions.clientApplications.includeServicePrincipals[0] -eq 'ServicePrincipalsInMyTenant' -and
                    -not ($conditions.clientApplications.Keys -match 'AgentId') -and -not $conditions.ContainsKey('agentIdRiskLevels')
                }
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                $Script:exportedPolicy = Get-MgBetaIdentityConditionalAccessPolicy
                Mock -CommandName Get-MgBetaIdentityConditionalAccessPolicy -MockWith {
                    return @($Script:exportedPolicy, $Script:exportedPolicy)
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $Global:M365DSCExportInProgress = $true
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADConditionalAccessPolicy' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName Get-MgUser -Exactly 1
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -Exactly 1
                Should -Invoke -CommandName Get-MgDirectoryRoleTemplate -Exactly 1
                Should -Invoke -CommandName Get-MgBetaIdentityConditionalAccessNamedLocation -Exactly 1
            }

            AfterAll {
                $Global:M365DSCExportInProgress = $false
                Clear-M365DSCDirectoryNameCache
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
