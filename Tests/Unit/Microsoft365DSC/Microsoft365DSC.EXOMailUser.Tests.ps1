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
    -DscResource 'EXOMailUser' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName New-MailUser -MockWith {
            }

            Mock -CommandName Set-MailUser -MockWith {
            }

            Mock -CommandName Remove-MailUser -MockWith {
            }

            Mock -CommandName Wait-M365DSCCondition -MockWith {
            }

            Mock -ModuleName M365DSCUtil -CommandName Get-Recipient -MockWith {
                return @{
                    PrimarySmtpAddress = 'john.smith@contoso.com'
                }
            }

            Mock -CommandName Get-MailUser -MockWith {
                return @{
                    MicrosoftOnlineServicesID = 'megan@contoso.com'
                    Name                      = 'Megan'
                    ExternalEmailAddress      = 'SMTP:megan@fabrikam.com'
                    PrimarySmtpAddress        = 'megan@fabrikam.com'
                    EmailAddresses            = @('SMTP:megan@fabrikam.com', 'smtp:megan@contoso.com', 'X500:/o=Contoso')
                    ModeratedBy               = @('d1c43071-85e2-4ade-a8eb-f92d322d83c0')
                    MailTip                   = "<html>`n<body>`nExternal`n</body>`n</html>`n"
                    MailTipTranslations       = @("default:<html>`n<body>`nExternal`n</body>`n</html>`n", "DE:<html>`n<body>`nExtern`n</body>`n</html>`n")
                    MaxSendSize               = '25 MB (26,214,400 bytes)'
                    RecipientTypeDetails      = 'MailUser'
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
        }

        # Test contexts
        Context -Name 'The mail user should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    MicrosoftOnlineServicesID = 'megan@contoso.com'
                    Name                      = 'Megan'
                    Password                  = $Credential
                    ExternalEmailAddress      = 'megan@fabrikam.com'
                    MailTip                   = 'External'
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }

                Mock -CommandName Get-MailUser -MockWith {
                    return $null
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create and then update the mail user from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MailUser' -Exactly 1 -ParameterFilter { $Password -is [System.Security.SecureString] -and $Name -eq 'Megan' }
                Should -Invoke -CommandName 'Set-MailUser' -Exactly 1 -ParameterFilter { $MailTip -eq 'External' }
            }

            It 'Should not create the mail user without a password' {
                $testParams.Remove('Password')
                { (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Set() } | Should -Throw '*Password*'
                Should -Invoke -CommandName 'New-MailUser' -Exactly 0
            }
        }

        Context -Name 'The mail user exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    MicrosoftOnlineServicesID = 'megan@contoso.com'
                    Ensure                    = 'Absent'
                    Credential                = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the mail user from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MailUser' -Exactly 1
            }
        }

        Context -Name 'The mail user is already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    MicrosoftOnlineServicesID = 'megan@contoso.com'
                    Password                  = $Credential
                    ExternalEmailAddress      = 'megan@fabrikam.com'
                    EmailAddresses            = @('X500:/o=Contoso', 'megan@contoso.com')
                    ModeratedBy               = @('john.smith@contoso.com')
                    MailTip                   = 'External'
                    MailTipTranslations       = @('DE:Extern')
                    MaxSendSize               = '25MB'
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The mail user is NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    MicrosoftOnlineServicesID = 'megan@contoso.com'
                    EmailAddresses            = @('megan.bowen@contoso.com')
                    PrimarySmtpAddress        = 'megan@contoso.com'
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should set the primary address together with the other addresses from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailUser' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-MailUser' -Exactly 1 -ParameterFilter {
                    $EmailAddresses[0] -ceq 'SMTP:megan@contoso.com' -and $EmailAddresses[1] -eq 'megan.bowen@contoso.com' -and $null -eq $PrimarySmtpAddress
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'EXOMailUser' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
