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
    -DscResource 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache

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
                    Assignments                          = @(
                        @{
                            dataType                                   = '#microsoft.graph.allDevicesAssignmentTarget'
                            deviceAndAppManagementAssignmentFilterType = 'none'
                        }
                    )
                    Description                          = 'FakeStringValue'
                    DisplayName                          = 'FakeStringValue'
                    Id                                   = 'FakeStringValue'
                    RoleScopeTagIds                      = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    '@odata.type'                        = '#microsoft.graph.macOSWiredNetworkConfiguration'
                    authenticationMethod                 = 'certificate'
                    deploymentChannel                    = 'deviceChannel'
                    eapFastConfiguration                 = 'noProtectedAccessCredential'
                    eapType                              = 'eapTls'
                    enableOuterIdentityPrivacy           = 'FakeStringValue'
                    networkInterface                     = 'anyEthernet'
                    networkName                          = 'FakeStringValue'
                    nonEapAuthenticationMethodForEapTtls = 'unencryptedPassword'
                    trustedServerCertificateNames        = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                }
            }

            Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                return Get-MgBetaDeviceManagementDeviceConfiguration
            }
            Mock -CommandName Get-MgBetaDeviceManagementDeviceConfigurationAssignment -MockWith {
            }

            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "IntuneDeviceConfigurationWiredNetworkPolicyMacOS 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                       = 'certificate'
                    DeploymentChannel                          = 'deviceChannel'
                    Description                                = 'FakeStringValue'
                    DisplayName                                = 'FakeStringValue'
                    EapFastConfiguration                       = 'noProtectedAccessCredential'
                    EapType                                    = 'eapTls'
                    EnableOuterIdentityPrivacy                 = 'FakeStringValue'
                    Id                                         = 'FakeStringValue'
                    NetworkInterface                           = 'anyEthernet'
                    NetworkName                                = 'FakeStringValue'
                    NonEapAuthenticationMethodForEapTtls       = 'unencryptedPassword'
                    RoleScopeTagIds                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    TrustedServerCertificateNames              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    IdentityCertificateForClientAuthentication = 'Contoso Certificate'
                    RootCertificateForServerValidation         = 'Contoso Certificate'
                    Ensure                                     = 'Present'
                    Credential                                 = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1
                Should -Invoke -CommandName New-MgBetaDeviceManagementDeviceConfiguration -Exactly 1 -ParameterFilter {
                    $BodyParameter['identityCertificateForClientAuthentication@odata.bind'] -like "*('certificate-id')" -and
                    $BodyParameter['rootCertificateForServerValidation@odata.bind'] -like "*('certificate-id')"
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'FakeStringValue'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                       = 'certificate'
                    DeploymentChannel                          = 'deviceChannel'
                    Description                                = 'FakeStringValue'
                    DisplayName                                = 'FakeStringValue'
                    EapFastConfiguration                       = 'noProtectedAccessCredential'
                    EapType                                    = 'eapTls'
                    EnableOuterIdentityPrivacy                 = 'FakeStringValue'
                    Id                                         = 'FakeStringValue'
                    NetworkInterface                           = 'anyEthernet'
                    NetworkName                                = 'FakeStringValue'
                    NonEapAuthenticationMethodForEapTtls       = 'unencryptedPassword'
                    RoleScopeTagIds                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    TrustedServerCertificateNames              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    IdentityCertificateForClientAuthentication = 'Contoso Certificate'
                    RootCertificateForServerValidation         = 'Contoso Certificate'
                    Ensure                                     = 'Present'
                    Credential                                 = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.AuthenticationMethod | Should -Be 'certificate'
                $result.DeploymentChannel | Should -Be 'deviceChannel'
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.EapFastConfiguration | Should -Be 'noProtectedAccessCredential'
                $result.EapType | Should -Be 'eapTls'
                $result.EnableOuterIdentityPrivacy | Should -Be 'FakeStringValue'
                $result.Id | Should -Be 'FakeStringValue'
                $result.NetworkInterface | Should -Be 'anyEthernet'
                $result.NetworkName | Should -Be 'FakeStringValue'
                $result.NonEapAuthenticationMethodForEapTtls | Should -Be 'unencryptedPassword'
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.TrustedServerCertificateNames | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AuthenticationMethod                       = 'certificate'
                    DeploymentChannel                          = 'deviceChannel'
                    Description                                = 'FakeStringValueDrift' # Updated property
                    DisplayName                                = 'FakeStringValue'
                    EapFastConfiguration                       = 'noProtectedAccessCredential'
                    EapType                                    = 'eapTls'
                    EnableOuterIdentityPrivacy                 = 'FakeStringValue'
                    Id                                         = 'FakeStringValue'
                    NetworkInterface                           = 'anyEthernet'
                    NetworkName                                = 'FakeStringValue'
                    NonEapAuthenticationMethodForEapTtls       = 'unencryptedPassword'
                    RoleScopeTagIds                            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    TrustedServerCertificateNames              = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    IdentityCertificateForClientAuthentication = 'Contoso Certificate'
                    RootCertificateForServerValidation         = 'Contoso Certificate'
                    Ensure                                     = 'Present'
                    Credential                                 = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1
                Should -Invoke -CommandName Update-M365DSCIntuneCertificateReference -Exactly 1 -ParameterFilter {
                    $CertificateIds['identityCertificateForClientAuthentication'] -eq 'certificate-id' -and
                    $CertificateIds['rootCertificateForServerValidation'] -eq 'certificate-id'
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
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneDeviceConfigurationWiredNetworkPolicyMacOS' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
