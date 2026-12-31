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
    -DscResource 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Get-M365DSCIntuneCertificateName -MockWith {
                return 'Contoso Certificate'
            }

            Mock -CommandName Resolve-M365DSCIntuneCertificateId -MockWith {
                return @('certificate-id')
            }

            Mock -CommandName Update-M365DSCIntuneCertificateReference -MockWith {
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName Update-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }

            Mock -CommandName New-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }

            Mock -CommandName Remove-MgBetaDeviceManagementDeviceConfiguration -MockWith {
            }
            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }
            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                return Get-MgBetaDeviceManagementDeviceConfiguration
            }
            Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                return @{
                    NetworkName                           = 'FakeStringValue'
                    '@odata.type'                         = '#microsoft.graph.androidDeviceOwnerEnterpriseWiFiConfiguration'
                    PreSharedKey                          = 'FakeStringValue'
                    WiFiSecurityType                      = 'open'
                    ConnectAutomatically                  = $True
                    Ssid                                  = 'FakeStringValue'
                    ProxyManualAddress                    = 'FakeStringValue'
                    ProxySettings                         = 'none'
                    ConnectWhenNetworkNameIsHidden        = $True
                    ProxyAutomaticConfigurationUrl        = 'FakeStringValue'
                    PreSharedKeyIsSet                     = $True
                    ProxyExclusionList                    = 'FakeStringValue'
                    ProxyManualPort                       = 25
                    AuthenticationMethod                  = 'certificate'
                    EapType                               = 'eapTls'
                    InnerAuthenticationProtocolForEapTtls = 'microsoftChapVersionTwo'
                    InnerAuthenticationProtocolForPeap    = 'microsoftChapVersionTwo'
                    MacAddressRandomizationMode           = 'automatic'
                    OuterIdentityPrivacyTemporaryValue    = 'FakeStringValue'
                    TrustedServerCertificateNames         = @('FakeStringValue')
                    Description                           = 'FakeStringValue'
                    DisplayName                           = 'FakeStringValue'
                    Id                                    = 'FakeStringValue'

                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                       = 'certificate'
                    ConnectAutomatically                       = $True
                    ConnectWhenNetworkNameIsHidden             = $True
                    Description                                = 'FakeStringValue'
                    DisplayName                                = 'FakeStringValue'
                    EapType                                    = 'eapTls'
                    Id                                         = 'FakeStringValue'
                    InnerAuthenticationProtocolForEapTtls      = 'microsoftChapVersionTwo'
                    InnerAuthenticationProtocolForPeap         = 'microsoftChapVersionTwo'
                    MacAddressRandomizationMode                = 'automatic'
                    NetworkName                                = 'FakeStringValue'
                    OuterIdentityPrivacyTemporaryValue         = 'FakeStringValue'
                    PreSharedKey                               = 'FakeStringValue'
                    PreSharedKeyIsSet                          = $True
                    ProxyAutomaticConfigurationUrl             = 'FakeStringValue'
                    ProxyExclusionList                         = 'FakeStringValue'
                    ProxyManualAddress                         = 'FakeStringValue'
                    ProxyManualPort                            = 25
                    ProxySettings                              = 'none'
                    Ssid                                       = 'FakeStringValue'
                    TrustedServerCertificateNames              = @('FakeStringValue')
                    WiFiSecurityType                           = 'open'
                    IdentityCertificateForClientAuthentication = 'Contoso Certificate'
                    RootCertificateForServerValidation         = 'Contoso Certificate'
                    Ensure                                     = 'Present'
                    Credential                                 = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                    return $null
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Test() | Should -Be $false
            }
            It 'Should Create the group from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaDeviceManagementDeviceConfiguration -Exactly 1
                Should -Invoke -CommandName New-MgBetaDeviceManagementDeviceConfiguration -Exactly 1 -ParameterFilter {
                    $BodyParameter['identityCertificateForClientAuthentication@odata.bind'] -like "*('certificate-id')" -and
                    $BodyParameter['rootCertificateForServerValidation@odata.bind'] -like "*('certificate-id')"
                }
            }
        }

        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                  = 'certificate'
                    ConnectAutomatically                  = $True
                    ConnectWhenNetworkNameIsHidden        = $True
                    Description                           = 'FakeStringValue'
                    DisplayName                           = 'FakeStringValue'
                    EapType                               = 'eapTls'
                    Id                                    = 'FakeStringValue'
                    InnerAuthenticationProtocolForEapTtls = 'microsoftChapVersionTwo'
                    InnerAuthenticationProtocolForPeap    = 'microsoftChapVersionTwo'
                    MacAddressRandomizationMode           = 'automatic'
                    NetworkName                           = 'FakeStringValue'
                    OuterIdentityPrivacyTemporaryValue    = 'FakeStringValue'
                    PreSharedKey                          = 'FakeStringValue'
                    PreSharedKeyIsSet                     = $True
                    ProxyAutomaticConfigurationUrl        = 'FakeStringValue'
                    ProxyExclusionList                    = 'FakeStringValue'
                    ProxyManualAddress                    = 'FakeStringValue'
                    ProxyManualPort                       = 25
                    ProxySettings                         = 'none'
                    Ssid                                  = 'FakeStringValue'
                    TrustedServerCertificateNames         = @('FakeStringValue')
                    WiFiSecurityType                      = 'open'
                    Ensure                                = 'Absent'
                    Credential                            = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should Remove the group from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-MgBetaDeviceManagementDeviceConfiguration -Exactly 1
            }
        }
        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner Exists and Values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                       = 'certificate'
                    ConnectAutomatically                       = $True
                    ConnectWhenNetworkNameIsHidden             = $True
                    Description                                = 'FakeStringValue'
                    DisplayName                                = 'FakeStringValue'
                    EapType                                    = 'eapTls'
                    Id                                         = 'FakeStringValue'
                    InnerAuthenticationProtocolForEapTtls      = 'microsoftChapVersionTwo'
                    InnerAuthenticationProtocolForPeap         = 'microsoftChapVersionTwo'
                    MacAddressRandomizationMode                = 'automatic'
                    NetworkName                                = 'FakeStringValue'
                    OuterIdentityPrivacyTemporaryValue         = 'FakeStringValue'
                    PreSharedKey                               = 'UpdatedFakeStringValue'
                    PreSharedKeyIsSet                          = $True
                    ProxyAutomaticConfigurationUrl             = 'FakeStringValue'
                    ProxyExclusionList                         = 'FakeStringValue'
                    ProxyManualAddress                         = 'FakeStringValue'
                    ProxyManualPort                            = 25
                    ProxySettings                              = 'none'
                    Ssid                                       = 'FakeStringValue'
                    TrustedServerCertificateNames              = @('FakeStringValue')
                    WiFiSecurityType                           = 'open'
                    IdentityCertificateForClientAuthentication = 'Contoso Certificate'
                    RootCertificateForServerValidation         = 'Contoso Certificate'
                    Ensure                                     = 'Present'
                    Credential                                 = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                       = 'certificate'
                    ConnectAutomatically                       = $True
                    ConnectWhenNetworkNameIsHidden             = $True
                    Description                                = 'FakeStringValue'
                    DisplayName                                = 'FakeStringValue'
                    EapType                                    = 'eapTls'
                    Id                                         = 'FakeStringValue'
                    InnerAuthenticationProtocolForEapTtls      = 'microsoftChap'
                    InnerAuthenticationProtocolForPeap         = 'none'
                    MacAddressRandomizationMode                = 'hardware'
                    NetworkName                                = 'FakeStringValue'
                    OuterIdentityPrivacyTemporaryValue         = 'FakeStringValue2'
                    PreSharedKey                               = 'FakeStringValue'
                    PreSharedKeyIsSet                          = $True
                    ProxyAutomaticConfigurationUrl             = 'FakeStringValue'
                    ProxyExclusionList                         = 'FakeStringValue'
                    ProxyManualAddress                         = 'FakeStringValue'
                    ProxyManualPort                            = 8443 # Updated property
                    ProxySettings                              = 'none'
                    Ssid                                       = 'FakeStringValue'
                    TrustedServerCertificateNames              = @('FakeStringValue')
                    WiFiSecurityType                           = 'open'
                    IdentityCertificateForClientAuthentication = 'Contoso Certificate'
                    RootCertificateForServerValidation         = 'Contoso Certificate'
                    Ensure                                     = 'Present'
                    Credential                                 = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaDeviceManagementDeviceConfiguration -Exactly 1
                Should -Invoke -CommandName Update-M365DSCIntuneCertificateReference -Exactly 1 -ParameterFilter {
                    $CertificateIds['identityCertificateForClientAuthentication'] -eq 'certificate-id' -and
                    $CertificateIds['rootCertificateForServerValidation'] -eq 'certificate-id'
                }
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {

                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneWifiConfigurationPolicyAndroidEnterpriseDeviceOwner' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
