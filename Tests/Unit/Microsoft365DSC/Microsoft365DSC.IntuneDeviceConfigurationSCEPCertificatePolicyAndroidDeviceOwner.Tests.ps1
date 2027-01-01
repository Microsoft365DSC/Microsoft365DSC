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
    -DscResource 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -GenericStubModule $GenericStubPath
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
                    Assignments                        = @(
                        @{
                            dataType                                   = '#microsoft.graph.allDevicesAssignmentTarget'
                            deviceAndAppManagementAssignmentFilterType = 'none'
                        }
                    )
                    Description                        = 'FakeStringValue'
                    DisplayName                        = 'FakeStringValue'
                    Id                                 = 'FakeStringValue'
                    RoleScopeTagIds                    = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    '@odata.type'                      = '#microsoft.graph.androidDeviceOwnerScepCertificateProfile'
                    certificateAccessType              = 'userApproval'
                    certificateStore                   = 'user'
                    certificateValidityPeriodScale     = 'days'
                    certificateValidityPeriodValue     = 25
                    customSubjectAlternativeNames      = @(
                        @{
                            name    = 'FakeStringValue'
                            sanType = 'none'
                        }
                    )
                    extendedKeyUsages                  = @(
                        @{
                            name             = 'FakeStringValue'
                            objectIdentifier = 'FakeStringValue'
                        }
                    )
                    hashAlgorithm                      = 'sha1,sha2'
                    keySize                            = 'size1024'
                    keyUsage                           = 'keyEncipherment,digitalSignature'
                    renewalThresholdPercentage         = 25
                    scepServerUrls                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    silentCertificateAccessDetails     = @(
                        @{
                            packageId = 'FakeStringValue'
                        }
                    )
                    subjectAlternativeNameFormatString = 'FakeStringValue'
                    subjectAlternativeNameType         = 'emailAddress,userPrincipalName'
                    subjectNameFormat                  = 'commonName'
                    subjectNameFormatString            = 'FakeStringValue'
                }
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache
            Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                return Get-MgBetaDeviceManagementDeviceConfiguration
            }
            Mock -CommandName Get-MgBetaDeviceManagementDeviceConfigurationAssignment -MockWith {
            }

            Mock -CommandName Get-M365DSCIntuneCertificateName -MockWith {
                return 'Contoso Root CA'
            }

            Mock -CommandName Resolve-M365DSCIntuneCertificateId -MockWith {
                return @('11111111-1111-1111-1111-111111111111')
            }

            Mock -CommandName ConvertTo-M365DSCIntuneCertificateBinding -MockWith {
                return @{
                    'rootCertificate@odata.bind' = 'FakeReference'
                }
            }

            Mock -CommandName Update-M365DSCIntuneCertificateReference -MockWith {
            }

            Mock -CommandName Update-DeviceConfigurationPolicyAssignment -MockWith {
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateAccessType              = 'userApproval'
                    CertificateStore                   = 'user'
                    CertificateValidityPeriodScale     = 'days'
                    CertificateValidityPeriodValue     = 25
                    CustomSubjectAlternativeNames      = @{
                        Name    = 'FakeStringValue'
                        SanType = 'none'
                    }
                    Description                        = 'FakeStringValue'
                    DisplayName                        = 'FakeStringValue'
                    ExtendedKeyUsages                  = @{
                        Name             = 'FakeStringValue'
                        ObjectIdentifier = 'FakeStringValue'
                    }
                    HashAlgorithm                      = @('sha1', 'sha2')
                    Id                                 = 'FakeStringValue'
                    KeySize                            = 'size1024'
                    KeyUsage                           = @('keyEncipherment', 'digitalSignature')
                    RenewalThresholdPercentage         = 25
                    RoleScopeTagIds                    = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RootCertificate                    = 'Contoso Root CA'
                    ScepServerUrls                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    SubjectAlternativeNameFormatString = 'FakeStringValue'
                    SubjectAlternativeNameType         = @('emailAddress', 'userPrincipalName')
                    SubjectNameFormat                  = 'commonName'
                    SubjectNameFormatString            = 'FakeStringValue'
                    Ensure                             = 'Present'
                    Credential                         = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementDeviceConfiguration -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1 -ParameterFilter {
                    $BodyParameter.hashAlgorithm -eq 'sha1,sha2' -and
                    $BodyParameter.'rootCertificate@odata.bind' -eq 'FakeReference' -and
                    $BodyParameter.ContainsKey('silentCertificateAccessDetails')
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
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateAccessType              = 'userApproval'
                    CertificateStore                   = 'user'
                    CertificateValidityPeriodScale     = 'days'
                    CertificateValidityPeriodValue     = 25
                    CustomSubjectAlternativeNames      = @{
                        Name    = 'FakeStringValue'
                        SanType = 'none'
                    }
                    Description                        = 'FakeStringValue'
                    DisplayName                        = 'FakeStringValue'
                    ExtendedKeyUsages                  = @{
                        Name             = 'FakeStringValue'
                        ObjectIdentifier = 'FakeStringValue'
                    }
                    HashAlgorithm                      = @('sha1', 'sha2')
                    Id                                 = 'FakeStringValue'
                    KeySize                            = 'size1024'
                    KeyUsage                           = @('keyEncipherment', 'digitalSignature')
                    RenewalThresholdPercentage         = 25
                    RoleScopeTagIds                    = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RootCertificate                    = 'Contoso Root CA'
                    ScepServerUrls                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    SilentCertificateAccessDetails     = @{
                        PackageId = 'FakeStringValue'
                    }
                    SubjectAlternativeNameFormatString = 'FakeStringValue'
                    SubjectAlternativeNameType         = @('emailAddress', 'userPrincipalName')
                    SubjectNameFormat                  = 'commonName'
                    SubjectNameFormatString            = 'FakeStringValue'
                    Ensure                             = 'Present'
                    Credential                         = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.CertificateAccessType | Should -Be 'userApproval'
                $result.CertificateStore | Should -Be 'user'
                $result.CertificateValidityPeriodScale | Should -Be 'days'
                $result.CertificateValidityPeriodValue | Should -Be 25
                $result.Description | Should -Be 'FakeStringValue'
                $result.DisplayName | Should -Be 'FakeStringValue'
                $result.HashAlgorithm | Should -Be @('sha1', 'sha2')
                $result.Id | Should -Be 'FakeStringValue'
                $result.KeySize | Should -Be 'size1024'
                $result.KeyUsage | Should -Be @('keyEncipherment', 'digitalSignature')
                $result.RenewalThresholdPercentage | Should -Be 25
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.RootCertificate | Should -Be 'Contoso Root CA'
                $result.ScepServerUrls | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.SubjectAlternativeNameFormatString | Should -Be 'FakeStringValue'
                $result.SubjectAlternativeNameType | Should -Be @('emailAddress', 'userPrincipalName')
                $result.SubjectNameFormat | Should -Be 'commonName'
                $result.SubjectNameFormatString | Should -Be 'FakeStringValue'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateAccessType              = 'userApproval'
                    CertificateStore                   = 'user'
                    CertificateValidityPeriodScale     = 'days'
                    CertificateValidityPeriodValue     = 25
                    CustomSubjectAlternativeNames      = @{
                        Name    = 'FakeStringValue'
                        SanType = 'none'
                    }
                    Description                        = 'FakeStringValueDrift' # Updated property
                    DisplayName                        = 'FakeStringValue'
                    ExtendedKeyUsages                  = @{
                        Name             = 'FakeStringValue'
                        ObjectIdentifier = 'FakeStringValue'
                    }
                    HashAlgorithm                      = @('sha1', 'sha2')
                    Id                                 = 'FakeStringValue'
                    KeySize                            = 'size1024'
                    KeyUsage                           = @('keyEncipherment', 'digitalSignature')
                    RenewalThresholdPercentage         = 25
                    RoleScopeTagIds                    = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    RootCertificate                    = 'Contoso Root CA'
                    ScepServerUrls                     = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    SilentCertificateAccessDetails     = @{
                        PackageId = 'FakeStringValue'
                    }
                    SubjectAlternativeNameFormatString = 'FakeStringValue'
                    SubjectAlternativeNameType         = @('emailAddress', 'userPrincipalName')
                    SubjectNameFormat                  = 'commonName'
                    SubjectNameFormatString            = 'FakeStringValue'
                    Ensure                             = 'Present'
                    Credential                         = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDeviceManagementDeviceConfiguration' -Exactly 1
                Should -Invoke -CommandName 'Update-M365DSCIntuneCertificateReference' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneDeviceConfigurationSCEPCertificatePolicyAndroidDeviceOwner' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementDeviceConfiguration'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
