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
    -DscResource 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName New-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }

            Mock -CommandName Update-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }

            Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                return @{
                    Assignments                                  = @(
                        @{
                            dataType                                   = '#microsoft.graph.allDevicesAssignmentTarget'
                            deviceAndAppManagementAssignmentFilterType = 'none'
                        }
                    )
                    Description                                  = 'FakeStringValue'
                    DeviceManagementApplicabilityRuleDeviceMode  = @{
                        deviceMode = 'standardConfiguration'
                        name       = 'FakeStringValue'
                        ruleType   = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsEdition   = @{
                        name           = 'FakeStringValue'
                        osEditionTypes = 'windows10Enterprise'
                        ruleType       = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsVersion   = @{
                        maxOSVersion = 'FakeStringValue'
                        minOSVersion = 'FakeStringValue'
                        name         = 'FakeStringValue'
                        ruleType     = 'include'
                    }
                    DisplayName                                  = 'FakeStringValue'
                    Id                                           = 'FakeStringValue'
                    RoleScopeTagIds                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    '@odata.type'                                = '#microsoft.graph.windowsWifiEnterpriseEAPConfiguration'
                    authenticationMethod                         = 'certificate'
                    authenticationPeriodInSeconds                = 25
                    authenticationRetryDelayPeriodInSeconds      = 25
                    authenticationType                           = 'none'
                    cacheCredentials                             = $true
                    connectAutomatically                         = $true
                    connectToPreferredNetwork                    = $true
                    connectWhenNetworkNameIsHidden               = $true
                    disableUserPromptForServerValidation         = $true
                    eapolStartPeriodInSeconds                    = 25
                    eapType                                      = 'eapTls'
                    enablePairwiseMasterKeyCaching               = $true
                    enablePreAuthentication                      = $true
                    forceFIPSCompliance                          = $true
                    innerAuthenticationProtocolForEAPTTLS        = 'unencryptedPassword'
                    maximumAuthenticationFailures                = 25
                    maximumAuthenticationTimeoutInSeconds        = 25
                    maximumEAPOLStartMessages                    = 25
                    maximumNumberOfPairwiseMasterKeysInCache     = 25
                    maximumPairwiseMasterKeyCacheTimeInMinutes   = 25
                    maximumPreAuthenticationAttempts             = 25
                    meteredConnectionLimit                       = 'unrestricted'
                    networkName                                  = 'FakeStringValue'
                    networkSingleSignOn                          = 'disabled'
                    outerIdentityPrivacyTemporaryValue           = 'FakeStringValue'
                    performServerValidation                      = $true
                    promptForAdditionalAuthenticationCredentials = $true
                    proxyAutomaticConfigurationUrl               = 'FakeStringValue'
                    proxyManualAddress                           = 'FakeStringValue'
                    proxyManualPort                              = 25
                    proxySetting                                 = 'none'
                    requireCryptographicBinding                  = $true
                    ssid                                         = 'FakeStringValue'
                    trustedServerCertificateNames                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    userBasedVirtualLan                          = $true
                    wifiSecurityType                             = 'open'
                }
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache
            Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                return Get-MgBetaDeviceManagementDeviceConfiguration
            }
            Mock -CommandName Get-MgBetaDeviceManagementDeviceConfigurationAssignment -MockWith {
            }

            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
                return @{
                    ResourceUrl = 'https://graph.microsoft.com/'
                }
            }

            Mock -CommandName Get-M365DSCIntuneCertificateReference -MockWith {
                if ($Name -eq 'rootCertificateForClientValidation')
                {
                    return $null
                }

                return @{
                    id          = "$Name-id"
                    displayName = "$Name-name"
                }
            }

            Mock -CommandName Resolve-M365DSCIntuneCertificateId -MockWith {
                return @($Certificate | ForEach-Object -Process { $_ -replace '-name$', '-id' })
            }

            Mock -CommandName Update-M365DSCIntuneCertificateReference -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "IntuneWifiEnterpriseConfigurationPolicyWindows10 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                         = 'certificate'
                    AuthenticationPeriodInSeconds                = 25
                    AuthenticationRetryDelayPeriodInSeconds      = 25
                    AuthenticationType                           = 'none'
                    CacheCredentials                             = $true
                    ConnectAutomatically                         = $true
                    ConnectToPreferredNetwork                    = $true
                    ConnectWhenNetworkNameIsHidden               = $true
                    Description                                  = 'FakeStringValue'
                    DeviceManagementApplicabilityRuleDeviceMode  = @{
                        DeviceMode = 'standardConfiguration'
                        Name       = 'FakeStringValue'
                        RuleType   = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsEdition   = @{
                        Name           = 'FakeStringValue'
                        OsEditionTypes = 'windows10Enterprise'
                        RuleType       = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsVersion   = @{
                        MaxOSVersion = 'FakeStringValue'
                        MinOSVersion = 'FakeStringValue'
                        Name         = 'FakeStringValue'
                        RuleType     = 'include'
                    }
                    DisableUserPromptForServerValidation         = $true
                    DisplayName                                  = 'FakeStringValue'
                    EapolStartPeriodInSeconds                    = 25
                    EapType                                      = 'eapTls'
                    EnablePairwiseMasterKeyCaching               = $true
                    EnablePreAuthentication                      = $true
                    ForceFIPSCompliance                          = $true
                    Id                                           = 'FakeStringValue'
                    IdentityCertificateForClientAuthentication   = 'identityCertificateForClientAuthentication-name'
                    InnerAuthenticationProtocolForEAPTTLS        = 'unencryptedPassword'
                    MaximumAuthenticationFailures                = 25
                    MaximumAuthenticationTimeoutInSeconds        = 25
                    MaximumEAPOLStartMessages                    = 25
                    MaximumNumberOfPairwiseMasterKeysInCache     = 25
                    MaximumPairwiseMasterKeyCacheTimeInMinutes   = 25
                    MaximumPreAuthenticationAttempts             = 25
                    MeteredConnectionLimit                       = 'unrestricted'
                    NetworkName                                  = 'FakeStringValue'
                    NetworkSingleSignOn                          = 'disabled'
                    OuterIdentityPrivacyTemporaryValue           = 'FakeStringValue'
                    PerformServerValidation                      = $true
                    PromptForAdditionalAuthenticationCredentials = $true
                    ProxyAutomaticConfigurationUrl               = 'FakeStringValue'
                    ProxyManualAddress                           = 'FakeStringValue'
                    ProxyManualPort                              = 25
                    ProxySetting                                 = 'none'
                    RequireCryptographicBinding                  = $true
                    RoleScopeTagIds                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RootCertificatesForServerValidation          = @('rootCertificatesForServerValidation-name')
                    Ssid                                         = 'FakeStringValue'
                    TrustedServerCertificateNames                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    UserBasedVirtualLan                          = $true
                    WifiSecurityType                             = 'open'
                    Ensure                                       = 'Present'
                    Credential                                   = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1 -ParameterFilter {
                    $BodyParameter.'identityCertificateForClientAuthentication@odata.bind' -like "*('identityCertificateForClientAuthentication-id')" -and
                    $BodyParameter.'rootCertificatesForServerValidation@odata.bind'[0] -like "*('rootCertificatesForServerValidation-id')" -and
                    -not $BodyParameter.ContainsKey('IdentityCertificateForClientAuthentication')
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                                = 'FakeStringValue'
                    IdentityCertificateForClientAuthentication = 'identityCertificateForClientAuthentication-name'
                    Ensure                                     = 'Absent'
                    Credential                                 = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1
                Should -Invoke -CommandName 'Resolve-M365DSCIntuneCertificateId' -Exactly 0
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                         = 'certificate'
                    AuthenticationPeriodInSeconds                = 25
                    AuthenticationRetryDelayPeriodInSeconds      = 25
                    AuthenticationType                           = 'none'
                    CacheCredentials                             = $true
                    ConnectAutomatically                         = $true
                    ConnectToPreferredNetwork                    = $true
                    ConnectWhenNetworkNameIsHidden               = $true
                    Description                                  = 'FakeStringValue'
                    DeviceManagementApplicabilityRuleDeviceMode  = @{
                        DeviceMode = 'standardConfiguration'
                        Name       = 'FakeStringValue'
                        RuleType   = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsEdition   = @{
                        Name           = 'FakeStringValue'
                        OsEditionTypes = 'windows10Enterprise'
                        RuleType       = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsVersion   = @{
                        MaxOSVersion = 'FakeStringValue'
                        MinOSVersion = 'FakeStringValue'
                        Name         = 'FakeStringValue'
                        RuleType     = 'include'
                    }
                    DisableUserPromptForServerValidation         = $true
                    DisplayName                                  = 'FakeStringValue'
                    EapolStartPeriodInSeconds                    = 25
                    EapType                                      = 'eapTls'
                    EnablePairwiseMasterKeyCaching               = $true
                    EnablePreAuthentication                      = $true
                    ForceFIPSCompliance                          = $true
                    Id                                           = 'FakeStringValue'
                    IdentityCertificateForClientAuthentication   = 'identityCertificateForClientAuthentication-name'
                    InnerAuthenticationProtocolForEAPTTLS        = 'unencryptedPassword'
                    MaximumAuthenticationFailures                = 25
                    MaximumAuthenticationTimeoutInSeconds        = 25
                    MaximumEAPOLStartMessages                    = 25
                    MaximumNumberOfPairwiseMasterKeysInCache     = 25
                    MaximumPairwiseMasterKeyCacheTimeInMinutes   = 25
                    MaximumPreAuthenticationAttempts             = 25
                    MeteredConnectionLimit                       = 'unrestricted'
                    NetworkName                                  = 'FakeStringValue'
                    NetworkSingleSignOn                          = 'disabled'
                    OuterIdentityPrivacyTemporaryValue           = 'FakeStringValue'
                    PerformServerValidation                      = $true
                    PromptForAdditionalAuthenticationCredentials = $true
                    ProxyAutomaticConfigurationUrl               = 'FakeStringValue'
                    ProxyManualAddress                           = 'FakeStringValue'
                    ProxyManualPort                              = 25
                    ProxySetting                                 = 'none'
                    RequireCryptographicBinding                  = $true
                    RoleScopeTagIds                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RootCertificatesForServerValidation          = @('rootCertificatesForServerValidation-name')
                    Ssid                                         = 'FakeStringValue'
                    TrustedServerCertificateNames                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    UserBasedVirtualLan                          = $true
                    WifiSecurityType                             = 'open'
                    Ensure                                       = 'Present'
                    Credential                                   = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.AuthenticationMethod | Should -Be 'certificate'
                $result.AuthenticationPeriodInSeconds | Should -Be 25
                $result.AuthenticationRetryDelayPeriodInSeconds | Should -Be 25
                $result.AuthenticationType | Should -Be 'none'
                $result.CacheCredentials | Should -Be $true
                $result.ConnectAutomatically | Should -Be $true
                $result.ConnectToPreferredNetwork | Should -Be $true
                $result.ConnectWhenNetworkNameIsHidden | Should -Be $true
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisableUserPromptForServerValidation | Should -Be $true
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.EapolStartPeriodInSeconds | Should -Be 25
                $result.EapType | Should -Be 'eapTls'
                $result.EnablePairwiseMasterKeyCaching | Should -Be $true
                $result.EnablePreAuthentication | Should -Be $true
                $result.ForceFIPSCompliance | Should -Be $true
                $result.Id | Should -Be 'FakeStringValue'
                $result.IdentityCertificateForClientAuthentication | Should -Be 'identityCertificateForClientAuthentication-name'
                $result.InnerAuthenticationProtocolForEAPTTLS | Should -Be 'unencryptedPassword'
                $result.MaximumAuthenticationFailures | Should -Be 25
                $result.MaximumAuthenticationTimeoutInSeconds | Should -Be 25
                $result.MaximumEAPOLStartMessages | Should -Be 25
                $result.MaximumNumberOfPairwiseMasterKeysInCache | Should -Be 25
                $result.MaximumPairwiseMasterKeyCacheTimeInMinutes | Should -Be 25
                $result.MaximumPreAuthenticationAttempts | Should -Be 25
                $result.MeteredConnectionLimit | Should -Be 'unrestricted'
                $result.NetworkName | Should -Be 'FakeStringValue'
                $result.NetworkSingleSignOn | Should -Be 'disabled'
                $result.OuterIdentityPrivacyTemporaryValue | Should -Be 'FakeStringValue'
                $result.PerformServerValidation | Should -Be $true
                $result.PromptForAdditionalAuthenticationCredentials | Should -Be $true
                $result.ProxyAutomaticConfigurationUrl | Should -Be 'FakeStringValue'
                $result.ProxyManualAddress | Should -Be 'FakeStringValue'
                $result.ProxyManualPort | Should -Be 25
                $result.ProxySetting | Should -Be 'none'
                $result.RequireCryptographicBinding | Should -Be $true
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.RootCertificateForClientValidation | Should -BeNullOrEmpty
                $result.RootCertificatesForServerValidation | Should -Be @('rootCertificatesForServerValidation-name')
                $result.Ssid | Should -Be 'FakeStringValue'
                $result.TrustedServerCertificateNames | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.UserBasedVirtualLan | Should -Be $true
                $result.WifiSecurityType | Should -Be 'open'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                         = 'certificate'
                    AuthenticationPeriodInSeconds                = 25
                    AuthenticationRetryDelayPeriodInSeconds      = 25
                    AuthenticationType                           = 'none'
                    CacheCredentials                             = $true
                    ConnectAutomatically                         = $true
                    ConnectToPreferredNetwork                    = $true
                    ConnectWhenNetworkNameIsHidden               = $true
                    Description                                  = 'FakeStringValueDrift' # Updated property
                    DeviceManagementApplicabilityRuleDeviceMode  = @{
                        DeviceMode = 'standardConfiguration'
                        Name       = 'FakeStringValue'
                        RuleType   = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsEdition   = @{
                        Name           = 'FakeStringValue'
                        OsEditionTypes = 'windows10Enterprise'
                        RuleType       = 'include'
                    }
                    DeviceManagementApplicabilityRuleOsVersion   = @{
                        MaxOSVersion = 'FakeStringValue'
                        MinOSVersion = 'FakeStringValue'
                        Name         = 'FakeStringValue'
                        RuleType     = 'include'
                    }
                    DisableUserPromptForServerValidation         = $true
                    DisplayName                                  = 'FakeStringValue'
                    EapolStartPeriodInSeconds                    = 25
                    EapType                                      = 'eapTls'
                    EnablePairwiseMasterKeyCaching               = $true
                    EnablePreAuthentication                      = $true
                    ForceFIPSCompliance                          = $true
                    Id                                           = 'FakeStringValue'
                    IdentityCertificateForClientAuthentication   = 'identityCertificateForClientAuthentication-name'
                    InnerAuthenticationProtocolForEAPTTLS        = 'unencryptedPassword'
                    MaximumAuthenticationFailures                = 25
                    MaximumAuthenticationTimeoutInSeconds        = 25
                    MaximumEAPOLStartMessages                    = 25
                    MaximumNumberOfPairwiseMasterKeysInCache     = 25
                    MaximumPairwiseMasterKeyCacheTimeInMinutes   = 25
                    MaximumPreAuthenticationAttempts             = 25
                    MeteredConnectionLimit                       = 'unrestricted'
                    NetworkName                                  = 'FakeStringValue'
                    NetworkSingleSignOn                          = 'disabled'
                    OuterIdentityPrivacyTemporaryValue           = 'FakeStringValue'
                    PerformServerValidation                      = $true
                    PromptForAdditionalAuthenticationCredentials = $true
                    ProxyAutomaticConfigurationUrl               = 'FakeStringValue'
                    ProxyManualAddress                           = 'FakeStringValue'
                    ProxyManualPort                              = 25
                    ProxySetting                                 = 'none'
                    RequireCryptographicBinding                  = $true
                    RoleScopeTagIds                              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RootCertificatesForServerValidation          = @('rootCertificatesForServerValidation-name')
                    Ssid                                         = 'FakeStringValue'
                    TrustedServerCertificateNames                = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    UserBasedVirtualLan                          = $true
                    WifiSecurityType                             = 'open'
                    Ensure                                       = 'Present'
                    Credential                                   = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1
                Should -Invoke -CommandName 'Update-M365DSCIntuneCertificateReference' -Exactly 2
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneWifiEnterpriseConfigurationPolicyWindows10' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
