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
    -DscResource 'EXOTransportRule' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {
            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            $Global:PartialExportFileName = 'c:\TestPath'

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            Mock -CommandName Write-Warning -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'Transport Rule should exist. Transport Rule is missing. Test should fail.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                         = 'Contoso Transport Rule'
                    BetweenMemberOf1             = 'Sales Department'
                    BetweenMemberOf2             = 'Brokerage Department'
                    ExceptIfSubjectContainsWords = 'Press Release'
                    RejectMessageReasonText      = 'Messages sent between the Sales and Brokerage departments are strictly prohibited.'
                    Ensure                       = 'Present'
                    Credential                   = $Credential
                }

                Mock -CommandName Get-TransportRule -MockWith {
                    return $null
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Test() | Should -Be $false
            }

            Mock -CommandName Set-TransportRule -MockWith {
                return @{
                    Name                         = 'Contoso Different Transport Rule'
                    BetweenMemberOf1             = 'Sales Department'
                    BetweenMemberOf2             = 'Marketing Department'
                    ExceptIfSubjectContainsWords = 'Press Release'
                    RejectMessageReasonText      = 'Messages sent between the Sales and Marketing departments are strictly prohibited.'
                    FreeBusyAccessLevel          = 'AvailabilityOnly'
                    Ensure                       = 'Present'
                    Credential                   = $Credential
                }
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Set()
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
        }

        Context -Name 'Transport Rule should exist. Transport Rule exists. Test should pass.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                         = 'Contoso Transport Rule'
                    ActivationDate               = '2030-01-01T00:00:00.0000000Z'
                    BetweenMemberOf1             = 'Sales Department'
                    BetweenMemberOf2             = 'Brokerage Department'
                    ExceptIfSubjectContainsWords = 'Press Release'
                    MessageSizeOver              = '10 mb'
                    RejectMessageReasonText      = 'Messages sent between the Sales and Brokerage departments are strictly prohibited.'
                    Credential                   = $Credential
                }

                Mock -CommandName Get-TransportRule -MockWith {
                    return @{
                        Name                         = 'Contoso Transport Rule'
                        ActivationDate               = [System.DateTime]::new(2030, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)
                        BetweenMemberOf1             = 'Sales Department'
                        BetweenMemberOf2             = 'Brokerage Department'
                        ExceptIfSubjectContainsWords = 'Press Release'
                        MessageSizeOver              = '10 MB (10,485,760 bytes)'
                        RejectMessageReasonText      = 'Messages sent between the Sales and Brokerage departments are strictly prohibited.'
                    }
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return Present from the Get Method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
        }

        Context -Name 'Transport Rule should exist. Transport Rule exists, BetweenMemberOf1 mismatch. Test should fail.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                         = 'Contoso Transport Rule'
                    BetweenMemberOf1             = 'Sales Department'
                    BetweenMemberOf2             = 'Brokerage Department'
                    ExceptIfSubjectContainsWords = 'Press Release'
                    HeaderContainsMessageHeader  = 'X-Contoso'
                    HeaderContainsWords          = @('Confidential')
                    RejectMessageReasonText      = 'Messages sent between the Sales and Brokerage departments are strictly prohibited.'
                    Ensure                       = 'Present'
                    Credential                   = $Credential
                }

                Mock -CommandName Set-TransportRule -MockWith {
                }

                Mock -CommandName Get-TransportRule -MockWith {
                    return @{
                        Name                         = 'Contoso Transport Rule'
                        BetweenMemberOf1             = 'Marketing Department'
                        BetweenMemberOf2             = 'Brokerage Department'
                        ExceptIfSubjectContainsWords = 'Press Release'
                        RejectMessageReasonText      = 'Messages sent between the Sales and Brokerage departments are strictly prohibited.'
                    }
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Set()
                Should -Invoke -CommandName Set-TransportRule -Exactly -Times 1 -ParameterFilter {
                    $HeaderContainsMessageHeader -eq 'X-Contoso' -and $HeaderContainsWords -contains 'Confidential'
                }
            }
        }

        Context -Name 'Transport Rule exists without a header condition, disclaimer text mismatch. Set should not send a header condition.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                        = 'Contoso Disclaimer'
                    ApplyHtmlDisclaimerText     = '<p>New disclaimer</p>'
                    ApplyHtmlDisclaimerLocation = 'Append'
                    Ensure                      = 'Present'
                    Credential                  = $Credential
                }

                Mock -CommandName Get-TransportRule -MockWith {
                    return @{
                        Name                        = 'Contoso Disclaimer'
                        ApplyHtmlDisclaimerText     = '<p>Old disclaimer</p>'
                        ApplyHtmlDisclaimerLocation = 'Append'
                        State                       = 'Enabled'
                    }
                }

                Mock -CommandName Set-TransportRule -MockWith {
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call Set-TransportRule without HeaderContainsMessageHeader' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Set()
                Should -Invoke -CommandName Set-TransportRule -Exactly -Times 1 -ParameterFilter {
                    -not $PesterBoundParameters.ContainsKey('HeaderContainsMessageHeader') -and
                    -not $PesterBoundParameters.ContainsKey('HeaderContainsWords')
                }
            }
        }

        Context -Name 'Transport Rule is missing and text properties are empty. Set should create it without them.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                       = 'Contoso Transport Rule'
                    SubjectContainsWords       = 'Confidential'
                    ApplyHtmlDisclaimerText    = ''
                    AttachmentSizeOver         = ''
                    ExceptIfAttachmentSizeOver = ''
                    ExceptIfMessageSizeOver    = ''
                    MessageSizeOver            = ''
                    Ensure                     = 'Present'
                    Credential                 = $Credential
                }

                Mock -CommandName Get-TransportRule -MockWith {
                    return $null
                }

                Mock -CommandName New-TransportRule -MockWith {
                }
            }

            It 'Should call New-TransportRule without the empty parameters' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Set()
                Should -Invoke -CommandName New-TransportRule -Exactly -Times 1 -ParameterFilter {
                    -not $PesterBoundParameters.ContainsKey('ApplyHtmlDisclaimerText') -and
                    -not $PesterBoundParameters.ContainsKey('AttachmentSizeOver') -and
                    -not $PesterBoundParameters.ContainsKey('ExceptIfAttachmentSizeOver') -and
                    -not $PesterBoundParameters.ContainsKey('ExceptIfMessageSizeOver') -and
                    -not $PesterBoundParameters.ContainsKey('MessageSizeOver')
                }
            }
        }

        Context -Name 'Transport Rule exists with a size condition and a disclaimer and both are empty. Set should clear only the existing values.' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                    = 'Contoso Transport Rule'
                    SubjectContainsWords    = 'Confidential'
                    ApplyHtmlDisclaimerText = ''
                    ExceptIfMessageSizeOver = ''
                    MessageSizeOver         = ''
                    Ensure                  = 'Present'
                    Credential              = $Credential
                }

                Mock -CommandName Get-TransportRule -MockWith {
                    return @{
                        Name                    = 'Contoso Transport Rule'
                        SubjectContainsWords    = 'Confidential'
                        ApplyHtmlDisclaimerText = 'Internal use only'
                        MessageSizeOver         = '10 MB (10,485,760 bytes)'
                        State                   = 'Enabled'
                    }
                }

                Mock -CommandName Set-TransportRule -MockWith {
                }
            }

            It 'Should call Set-TransportRule with null for the existing values and without ExceptIfMessageSizeOver' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTransportRule' -Property $testParams).Set()
                Should -Invoke -CommandName Set-TransportRule -Exactly -Times 1 -ParameterFilter {
                    $PesterBoundParameters.ContainsKey('ApplyHtmlDisclaimerText') -and
                    $null -eq $ApplyHtmlDisclaimerText -and
                    $PesterBoundParameters.ContainsKey('MessageSizeOver') -and
                    $null -eq $MessageSizeOver -and
                    -not $PesterBoundParameters.ContainsKey('ExceptIfMessageSizeOver')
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

                $TransportRule = @{
                    Name                         = 'Contoso Transport Rule'
                    BetweenMemberOf1             = 'Sales Department'
                    BetweenMemberOf2             = 'Brokerage Department'
                    ExceptIfSubjectContainsWords = 'Press Release'
                    RejectMessageReasonText      = 'Messages sent between the Sales and Brokerage departments are strictly prohibited.'
                }

                Mock -CommandName Get-TransportRule -MockWith {
                    return $TransportRule
                }
            }

            It 'Should Reverse Engineer resource from the Export method when single' {
                $exported = Invoke-M365DSCResourceMethod -ResourceName 'EXOTransportRule' -MethodName 'Export' -Parameters $testParams
                $exported | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName Get-TransportRule -Exactly 1 -ParameterFilter { $ResultSize -eq 'Unlimited' }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
