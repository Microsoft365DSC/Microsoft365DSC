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
    -DscResource 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            $rsa = [System.Security.Cryptography.RSA]::Create(2048)
            $request = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new('CN=Contoso Root CA',
                $rsa,
                [System.Security.Cryptography.HashAlgorithmName]::SHA256,
                [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
            $rootCertificate = $request.CreateSelfSigned([System.DateTimeOffset]::UtcNow, [System.DateTimeOffset]::UtcNow.AddYears(5))
            $Script:certificateValue = [System.Convert]::ToBase64String($rootCertificate.RawData)
            $Script:certificateThumbprint = $rootCertificate.Thumbprint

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

            Mock -CommandName Start-Sleep -ModuleName M365DSCErrorHandler -MockWith {
            }

            Mock -CommandName New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -MockWith {
                return @{
                    id = '4b2d1c6e-8f3a-4e7b-9c5d-2a1f0e9d8c7b'
                }
            }

            Mock -CommandName Update-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -MockWith {
            }

            Mock -CommandName Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -MockWith {
            }

            Mock -CommandName New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -MockWith {
            }

            Mock -CommandName Update-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -MockWith {
            }

            Mock -CommandName Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -MockWith {
            }

            Mock -CommandName Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -MockWith {
                return @{
                    displayName = 'Contoso PKI'
                    id          = '4b2d1c6e-8f3a-4e7b-9c5d-2a1f0e9d8c7b'
                    status      = 'succeeded'
                }
            }

            Mock -CommandName Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority -MockWith {
                return @(
                    @{
                        certificate                       = $Script:certificateValue
                        certificateAuthorityType          = 'root'
                        certificateRevocationListUrl      = 'http://pki.contoso.com/root.crl'
                        deltaCertificateRevocationListUrl = 'http://pki.contoso.com/root-delta.crl'
                        displayName                       = 'Contoso Root CA'
                        id                                = '7e6d5c4b-3a29-4180-9f8e-7d6c5b4a3928'
                        isIssuerHintEnabled               = $true
                        thumbprint                        = $Script:certificateThumbprint
                    }
                )
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "AADPublicKeyInfrastructureCertificateBasedAuthConfiguration 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateAuthorities = @(
                        @{
                            Certificate                       = $Script:certificateValue
                            CertificateAuthorityType          = 'root'
                            CertificateRevocationListUrl      = 'http://pki.contoso.com/root.crl'
                            DeltaCertificateRevocationListUrl = 'http://pki.contoso.com/root-delta.crl'
                            IsIssuerHintEnabled               = $true
                        }
                    )
                    DisplayName            = 'Contoso PKI'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }

                Mock -CommandName Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance and its certificate authority from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Exactly 1
                Should -Invoke -CommandName 'New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority' -Exactly 1 -ParameterFilter {
                    $CertificateBasedAuthPkiId -eq '4b2d1c6e-8f3a-4e7b-9c5d-2a1f0e9d8c7b' -and
                    $BodyParameter.certificate -eq $Script:certificateValue -and
                    -not $BodyParameter.ContainsKey('thumbprint') -and
                    -not $BodyParameter.ContainsKey('expirationDateTime')
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'Contoso PKI'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance and its certificate authorities from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority' -Exactly 1 -ParameterFilter {
                    $CertificateAuthorityDetailId -eq '7e6d5c4b-3a29-4180-9f8e-7d6c5b4a3928'
                }
                Should -Invoke -CommandName 'Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Exactly 1
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateAuthorities = @(
                        @{
                            Certificate                       = $Script:certificateValue
                            CertificateAuthorityType          = 'root'
                            CertificateRevocationListUrl      = 'http://pki.contoso.com/root.crl'
                            DeltaCertificateRevocationListUrl = 'http://pki.contoso.com/root-delta.crl'
                            IsIssuerHintEnabled               = $true
                        }
                    )
                    DisplayName            = 'Contoso PKI'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.DisplayName | Should -Be 'Contoso PKI'
                $result.Id | Should -Be '4b2d1c6e-8f3a-4e7b-9c5d-2a1f0e9d8c7b'
                $result.CertificateAuthorities.Count | Should -Be 1
                $result.CertificateAuthorities[0].Certificate | Should -Be $Script:certificateValue
                $result.CertificateAuthorities[0].IsIssuerHintEnabled | Should -Be $true
                Should -Invoke -CommandName 'Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    CertificateAuthorities = @(
                        @{
                            Certificate                       = $Script:certificateValue
                            CertificateAuthorityType          = 'root'
                            CertificateRevocationListUrl      = 'http://pki.contoso.com/root.crl'
                            DeltaCertificateRevocationListUrl = 'http://pki.contoso.com/root-delta.crl'
                            IsIssuerHintEnabled               = $false # Updated property
                        }
                    )
                    DisplayName            = 'Contoso PKI'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the certificate authority from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority' -Exactly 1 -ParameterFilter {
                    $CertificateAuthorityDetailId -eq '7e6d5c4b-3a29-4180-9f8e-7d6c5b4a3928' -and
                    $BodyParameter.isIssuerHintEnabled -eq $false
                }
                Should -Invoke -CommandName 'New-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority' -Exactly 0
                Should -Invoke -CommandName 'Remove-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfigurationCertificateAuthority' -Exactly 0
                Should -Invoke -CommandName 'Update-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration' -Exactly 0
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADPublicKeyInfrastructureCertificateBasedAuthConfiguration' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgDirectoryPublicKeyInfrastructureCertificateBasedAuthConfiguration'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
