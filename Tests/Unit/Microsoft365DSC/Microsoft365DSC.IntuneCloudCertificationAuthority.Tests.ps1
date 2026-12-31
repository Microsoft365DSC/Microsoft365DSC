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
    -DscResource 'IntuneCloudCertificationAuthority' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaDeviceManagementCloudCertificationAuthority -MockWith {
                return @{
                    CertificationAuthorityStatus = 'active'
                    Id                           = '22222222-2222-2222-2222-222222222222'
                    VersionNumber                = 1
                }
            }

            Mock -CommandName Update-MgBetaDeviceManagementCloudCertificationAuthority -MockWith {
                return @{
                    CertificationAuthorityStatus = 'active'
                    Id                           = '22222222-2222-2222-2222-222222222222'
                    VersionNumber                = 1
                }
            }

            Mock -CommandName Remove-MgBetaDeviceManagementCloudCertificationAuthority -MockWith {
            }

            Mock -CommandName Invoke-MgBetaChangeDeviceManagementCloudCertificationAuthorityStatus -MockWith {
            }

            Mock -CommandName Revoke-MgBetaDeviceManagementCloudCertificationAuthorityCertificate -MockWith {
            }

            $rootAuthority = @{
                CertificationAuthorityStatus    = 'active'
                CloudCertificationAuthorityType = 'rootCertificationAuthority'
                DisplayName                     = 'Contoso Root CA'
                Id                              = '11111111-1111-1111-1111-111111111111'
            }

            Mock -CommandName Get-MgBetaDeviceManagementCloudCertificationAuthority -MockWith {
                return $rootAuthority
            }

            Mock -CommandName Get-MgBetaDeviceManagementCloudCertificationAuthority -ParameterFilter { $CloudCertificationAuthorityId -ne $rootAuthority.Id } -MockWith {
                return @(
                    $rootAuthority
                    @{
                        CertificateKeySize                          = 'rsa3072'
                        CertificationAuthorityIssuerId              = '11111111-1111-1111-1111-111111111111'
                        CertificationAuthorityStatus                = 'active'
                        CloudCertificationAuthorityHashingAlgorithm = 'sha384'
                        CloudCertificationAuthorityType             = 'issuingCertificationAuthority'
                        CommonName                                  = 'Contoso Issuing CA'
                        CountryName                                 = 'US'
                        Description                                 = 'Issues device certificates'
                        DisplayName                                 = 'Contoso Issuing CA'
                        ExtendedKeyUsages                           = @(
                            @{
                                name             = 'Client auth'
                                objectIdentifier = '1.3.6.1.5.5.7.3.2'
                            }
                        )
                        Id                                          = '22222222-2222-2222-2222-222222222222'
                        LocalityName                                = 'Redmond'
                        OrganizationName                            = 'Contoso'
                        OrganizationUnit                            = 'IT'
                        RoleScopeTagIds                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                        StateName                                   = 'Washington'
                        ValidityPeriodInYears                       = 5
                        VersionNumber                               = 1
                    }
                )
            }

            Invoke-Command -ScriptBlock $Global:DscHelper.InitializeRoleScopeTagCache

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "IntuneCloudCertificationAuthority 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateKeySize                          = 'rsa3072'
                    CertificationAuthorityIssuerId              = 'Contoso Root CA'
                    CertificationAuthorityStatus                = 'active'
                    CloudCertificationAuthorityHashingAlgorithm = 'sha384'
                    CloudCertificationAuthorityType             = 'issuingCertificationAuthority'
                    CommonName                                  = 'Contoso Issuing CA'
                    CountryName                                 = 'US'
                    Description                                 = 'Issues device certificates'
                    DisplayName                                 = 'Contoso Issuing CA'
                    ExtendedKeyUsages                           = @{
                        Name             = 'Client auth'
                        ObjectIdentifier = '1.3.6.1.5.5.7.3.2'
                    }
                    Id                                          = '22222222-2222-2222-2222-222222222222'
                    LocalityName                                = 'Redmond'
                    OrganizationName                            = 'Contoso'
                    OrganizationUnit                            = 'IT'
                    RoleScopeTagIds                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    StateName                                   = 'Washington'
                    ValidityPeriodInYears                       = 5
                    Ensure                                      = 'Present'
                    Credential                                  = $Credential
                }

                Mock -CommandName Get-MgBetaDeviceManagementCloudCertificationAuthority -ParameterFilter { $CloudCertificationAuthorityId -ne $rootAuthority.Id } -MockWith {
                    return @($rootAuthority)
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementCloudCertificationAuthority'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaDeviceManagementCloudCertificationAuthority' -Exactly 1 -ParameterFilter { $BodyParameter.CertificationAuthorityIssuerId -eq $rootAuthority.Id }
                Should -Invoke -CommandName 'Invoke-MgBetaChangeDeviceManagementCloudCertificationAuthorityStatus' -Exactly 0
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'Contoso Issuing CA'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementCloudCertificationAuthority'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Set()
                Should -Invoke -CommandName 'Invoke-MgBetaChangeDeviceManagementCloudCertificationAuthorityStatus' -Exactly 1 -ParameterFilter { $BodyParameter.certificationAuthorityStatus -eq 'paused' }
                Should -Invoke -CommandName 'Revoke-MgBetaDeviceManagementCloudCertificationAuthorityCertificate' -Exactly 1
                Should -Invoke -CommandName 'Remove-MgBetaDeviceManagementCloudCertificationAuthority' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateKeySize                          = 'rsa3072'
                    CertificationAuthorityIssuerId              = 'Contoso Root CA'
                    CertificationAuthorityStatus                = 'active'
                    CloudCertificationAuthorityHashingAlgorithm = 'sha384'
                    CloudCertificationAuthorityType             = 'issuingCertificationAuthority'
                    CommonName                                  = 'Contoso Issuing CA'
                    CountryName                                 = 'US'
                    Description                                 = 'Issues device certificates'
                    DisplayName                                 = 'Contoso Issuing CA'
                    ExtendedKeyUsages                           = @{
                        Name             = 'Client auth'
                        ObjectIdentifier = '1.3.6.1.5.5.7.3.2'
                    }
                    Id                                          = '22222222-2222-2222-2222-222222222222'
                    LocalityName                                = 'Redmond'
                    OrganizationName                            = 'Contoso'
                    OrganizationUnit                            = 'IT'
                    RoleScopeTagIds                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    StateName                                   = 'Washington'
                    ValidityPeriodInYears                       = 5
                    Ensure                                      = 'Present'
                    Credential                                  = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.CertificateKeySize | Should -Be 'rsa3072'
                $result.CertificationAuthorityIssuerId | Should -Be 'Contoso Root CA'
                $result.CertificationAuthorityStatus | Should -Be 'active'
                $result.CloudCertificationAuthorityHashingAlgorithm | Should -Be 'sha384'
                $result.CloudCertificationAuthorityType | Should -Be 'issuingCertificationAuthority'
                $result.CommonName | Should -Be 'Contoso Issuing CA'
                $result.CountryName | Should -Be 'US'
                $result.Description | Should -Be 'Issues device certificates'
                $result.DisplayName | Should -Be 'Contoso Issuing CA'
                $result.Id | Should -Be '22222222-2222-2222-2222-222222222222'
                $result.LocalityName | Should -Be 'Redmond'
                $result.OrganizationName | Should -Be 'Contoso'
                $result.OrganizationUnit | Should -Be 'IT'
                $result.RoleScopeTagIds | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.StateName | Should -Be 'Washington'
                $result.ValidityPeriodInYears | Should -Be 5
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementCloudCertificationAuthority'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateKeySize                          = 'rsa3072'
                    CertificationAuthorityIssuerId              = 'Contoso Root CA'
                    CertificationAuthorityStatus                = 'paused' # Updated property
                    CloudCertificationAuthorityHashingAlgorithm = 'sha384'
                    CloudCertificationAuthorityType             = 'issuingCertificationAuthority'
                    CommonName                                  = 'Contoso Issuing CA'
                    CountryName                                 = 'US'
                    Description                                 = 'Issues device certificates'
                    DisplayName                                 = 'Contoso Issuing CA'
                    ExtendedKeyUsages                           = @{
                        Name             = 'Client auth'
                        ObjectIdentifier = '1.3.6.1.5.5.7.3.2'
                    }
                    Id                                          = '22222222-2222-2222-2222-222222222222'
                    LocalityName                                = 'Redmond'
                    OrganizationName                            = 'Contoso'
                    OrganizationUnit                            = 'IT'
                    RoleScopeTagIds                             = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    StateName                                   = 'Washington'
                    ValidityPeriodInYears                       = 5
                    Ensure                                      = 'Present'
                    Credential                                  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementCloudCertificationAuthority'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaDeviceManagementCloudCertificationAuthority' -Exactly 1
                Should -Invoke -CommandName 'Invoke-MgBetaChangeDeviceManagementCloudCertificationAuthorityStatus' -Exactly 1 -ParameterFilter { $BodyParameter.certificationAuthorityStatus -eq 'paused' }
            }

            It 'Should throw from the Set method when a fixed property changes' {
                $fixedParams = $testParams.Clone()
                $fixedParams.CertificateKeySize = 'rsa4096'
                { (New-M365DSCResourceInstance -ResourceName 'IntuneCloudCertificationAuthority' -Property $fixedParams).Set() } | Should -Throw -ExpectedMessage '*cannot be changed after creation*'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'IntuneCloudCertificationAuthority' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaDeviceManagementCloudCertificationAuthority'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
