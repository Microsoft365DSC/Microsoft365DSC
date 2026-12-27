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
    -DscResource 'EXOTeamsProtectionPolicyRule' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Get-TeamsProtectionPolicy -MockWith {
                return @{
                    Identity = 'Teams Protection Policy'
                    Guid     = [System.Guid] '11111111-1111-1111-1111-111111111111'
                }
            }

            Mock -CommandName New-TeamsProtectionPolicy -MockWith {
                return @{
                    Identity = 'Teams Protection Policy'
                }
            }

            Mock -CommandName New-TeamsProtectionPolicyRule -MockWith {
            }

            Mock -CommandName Set-TeamsProtectionPolicyRule -MockWith {
            }

            Mock -CommandName Get-TeamsProtectionPolicyRule -MockWith {
                return @{
                    Identity                  = 'Teams Protection Policy Rule'
                    Comments                  = 'FakeStringValue'
                    ExceptIfRecipientDomainIs = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ExceptIfSentTo            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ExceptIfSentToMemberOf    = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                }
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "EXOTeamsProtectionPolicyRule 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The rule does not exist yet' -Fixture {
            BeforeAll {
                $testParams = @{
                    ExceptIfRecipientDomainIs = @('contoso.com')
                    IsSingleInstance          = 'Yes'
                    Credential                = $Credential
                }

                Mock -CommandName Get-TeamsProtectionPolicyRule -MockWith {
                    return $null
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTeamsProtectionPolicyRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the rule from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTeamsProtectionPolicyRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-TeamsProtectionPolicyRule' -Exactly 1 -ParameterFilter {
                    $TeamsProtectionPolicy -eq 'Teams Protection Policy'
                }
                Should -Invoke -CommandName 'New-TeamsProtectionPolicy' -Exactly 0
                Should -Invoke -CommandName 'Set-TeamsProtectionPolicyRule' -Exactly 0
            }

            It 'Should create the policy first when Exchange only reports the default policy' {
                Mock -CommandName Get-TeamsProtectionPolicy -MockWith {
                    return @{
                        Identity                         = 'Default Teams Protection Policy'
                        Guid                             = [System.Guid]::Empty
                        ZapEnabled                       = $true
                        MalwareQuarantineTag             = 'AdminOnlyAccessPolicy'
                        HighConfidencePhishQuarantineTag = 'AdminOnlyAccessPolicy'
                    }
                }

                (New-M365DSCResourceInstance -ResourceName 'EXOTeamsProtectionPolicyRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-TeamsProtectionPolicy' -Exactly 1 -ParameterFilter {
                    $ZapEnabled -eq $true -and
                    $MalwareQuarantineTag -eq 'AdminOnlyAccessPolicy' -and
                    $HighConfidencePhishQuarantineTag -eq 'AdminOnlyAccessPolicy'
                }
                Should -Invoke -CommandName 'New-TeamsProtectionPolicyRule' -Exactly 1 -ParameterFilter {
                    $TeamsProtectionPolicy -eq 'Teams Protection Policy'
                }
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Comments                  = 'FakeStringValue'
                    ExceptIfRecipientDomainIs = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ExceptIfSentTo            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ExceptIfSentToMemberOf    = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    IsSingleInstance          = 'Yes'
                    Credential                = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'EXOTeamsProtectionPolicyRule' -Property $testParams).Get().ToHashtable()
                $result.Comments | Should -Be 'FakeStringValue'
                $result.ExceptIfRecipientDomainIs | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.ExceptIfSentTo | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.ExceptIfSentToMemberOf | Should -Be @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                $result.IsSingleInstance | Should -Be 'Yes'
                Should -Invoke -CommandName 'Get-TeamsProtectionPolicyRule'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTeamsProtectionPolicyRule' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Comments                  = 'FakeStringValueDrift' # Updated property
                    ExceptIfRecipientDomainIs = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ExceptIfSentTo            = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    ExceptIfSentToMemberOf    = @('FakeStringArrayValue1', 'FakeStringArrayValue2')
                    IsSingleInstance          = 'Yes'
                    Credential                = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTeamsProtectionPolicyRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOTeamsProtectionPolicyRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-TeamsProtectionPolicyRule' -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'EXOTeamsProtectionPolicyRule' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-TeamsProtectionPolicyRule'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
