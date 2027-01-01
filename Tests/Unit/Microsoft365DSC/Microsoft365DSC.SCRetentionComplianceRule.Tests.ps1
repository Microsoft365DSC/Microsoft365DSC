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
    -DscResource 'SCRetentionComplianceRule' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Import-PSSession -MockWith {
            }

            Mock -CommandName New-PSSession -MockWith {
            }

            Mock -CommandName Remove-RetentionComplianceRule -MockWith {
            }

            Mock -CommandName New-RetentionComplianceRule -MockWith {
                return @{

                }
            }

            Mock -ModuleName M365DSCUtil -CommandName Start-Sleep -MockWith {
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name "Rule doesn't already exist" -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                    = 'Present'
                    Credential                = $Credential
                    Comment                   = 'This is a Demo Rule'
                    RetentionComplianceAction = 'Keep'
                    RetentionDuration         = 'Unlimited'
                    Name                      = 'TestRule'
                    Policy                    = 'TestPolicy'
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return $null
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set()
            }
        }

        Context -Name 'Rule already exists' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                    = 'Present'
                    Credential                = $Credential
                    Comment                   = 'This is a Demo Rule'
                    RetentionComplianceAction = 'Keep'
                    RetentionDuration         = 'Unlimited'
                    Name                      = 'TestRule'
                    Policy                    = 'TestPolicy'
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return @{
                        Name                      = 'TestRule'
                        Comment                   = 'This is a Demo Rule'
                        RetentionComplianceAction = 'Keep'
                        RetentionDuration         = 'Unlimited'
                    }
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should recreate from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set()
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
        }

        Context -Name 'Rule exists, is not in the desired state and has an empty content query' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                    = 'Present'
                    Credential                = $Credential
                    Comment                   = 'This is a Demo Rule'
                    ContentMatchQuery         = ''
                    RetentionComplianceAction = 'Keep'
                    RetentionDuration         = '365'
                    Name                      = 'TestRule'
                    Policy                    = 'TestPolicy'
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return @{
                        Name                      = 'TestRule'
                        Policy                    = 'TestPolicy'
                        Comment                   = 'This is a Demo Rule'
                        ContentMatchQuery         = ''
                        RetentionComplianceAction = 'Keep'
                        RetentionDuration         = '730'
                    }
                }

                Mock -CommandName Set-RetentionComplianceRule -MockWith {
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the rule without the content query from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-RetentionComplianceRule' -Exactly 1 -ParameterFilter {
                    $RetentionDuration -eq '365' -and -not $PSBoundParameters.ContainsKey('ContentMatchQuery')
                }
            }
        }

        Context -Name 'Rule should not exist' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                    = 'Absent'
                    Credential                = $Credential
                    Comment                   = 'This is a Demo Rule'
                    RetentionComplianceAction = 'Keep'
                    RetentionDuration         = 'Unlimited'
                    Name                      = 'TestRule'
                    Policy                    = 'TestPolicy'
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return @{
                        Name = 'TestRule'
                    }
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should delete from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-RetentionComplianceRule' -Exactly 1 -ParameterFilter { $Confirm -eq $false -and -not $ForceDeletion }
                Should -Invoke -CommandName 'Remove-RetentionComplianceRule' -Exactly 1 -ParameterFilter { $Confirm -eq $false -and $ForceDeletion }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
        }

        Context -Name 'The rule is created but the deployment of its policy fails' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                    = 'Present'
                    Credential                = $Credential
                    Name                      = 'TestRule'
                    Policy                    = 'TestPolicy'
                    RetentionComplianceAction = 'Keep'
                    RetentionDuration         = '365'
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return $null
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }

                Mock -CommandName New-RetentionComplianceRule -MockWith {
                    throw "Policy 'x' failed to be deployed. To fix this issue, please retry the policy operation after some time."
                }
            }

            It 'Should warn instead of throwing from the Set method' {
                { (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set() } | Should -Not -Throw
                Should -Invoke -CommandName 'New-RetentionComplianceRule' -Exactly 1
            }
        }

        Context -Name "The rule publishes a retention label and doesn't exist" -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure               = 'Present'
                    Credential           = $Credential
                    Name                 = 'ctptr-00000000-0000-0000-0000-000000000000'
                    Policy               = 'TestPolicy'
                    PublishComplianceTag = 'TestLabel'
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return $null
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the rule without a name from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-RetentionComplianceRule' -Exactly 1 -ParameterFilter {
                    $PublishComplianceTag -eq 'TestLabel' -and $Policy -eq 'TestPolicy' -and [System.String]::IsNullOrEmpty($Name)
                }
            }
        }

        Context -Name 'The rule publishes a retention label under a different name' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure               = 'Present'
                    Credential           = $Credential
                    Name                 = 'ctptr-00000000-0000-0000-0000-000000000000'
                    Policy               = 'TestPolicy'
                    PublishComplianceTag = 'TestLabel'
                }

                Mock -CommandName Get-RetentionComplianceRule -ParameterFilter { -not [System.String]::IsNullOrEmpty($Identity) } -MockWith {
                    return $null
                }

                Mock -CommandName Get-RetentionComplianceRule -ParameterFilter { $Policy -eq 'TestPolicy' } -MockWith {
                    return @{
                        Name                      = 'ctptr-11111111-1111-1111-1111-111111111111'
                        Policy                    = 'TestPolicy'
                        PublishComplianceTag      = '22222222-2222-2222-2222-222222222222,TestLabel'
                        RetentionComplianceAction = 'KeepAndDelete'
                    }
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }
            }

            It 'Should return Present with the label name from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.PublishComplianceTag | Should -Be 'TestLabel'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name "The rule applies a retention label and doesn't exist" -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                              = 'Present'
                    Credential                          = $Credential
                    Name                                = 'ctaptr-00000000-0000-0000-0000-000000000000'
                    Policy                              = 'TestPolicy'
                    ApplyComplianceTag                  = 'TestLabel'
                    ContentContainsSensitiveInformation = @(
                        ([MSFT_SCDLPSensitiveInformation] @{
                            name     = 'Credit Card Number'
                            mincount = '2'
                        })
                    )
                }

                Mock -CommandName Get-ComplianceTag -MockWith {
                    return $null
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return $null
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the rule without a name from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-RetentionComplianceRule' -Exactly 1 -ParameterFilter {
                    $ApplyComplianceTag -eq 'TestLabel' -and [System.String]::IsNullOrEmpty($Name) -and
                    $ContentContainsSensitiveInformation[0].name -eq 'Credit Card Number' -and
                    $ContentContainsSensitiveInformation[0].mincount -eq '2' -and
                    $ContentContainsSensitiveInformation[0].Keys.Count -eq 2
                }
            }
        }

        Context -Name 'The rule applies a retention label under a different name' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                              = 'Present'
                    Credential                          = $Credential
                    Name                                = 'ctaptr-00000000-0000-0000-0000-000000000000'
                    Policy                              = 'TestPolicy'
                    ApplyComplianceTag                  = 'TestLabel'
                    ContentContainsSensitiveInformation = @(
                        ([MSFT_SCDLPSensitiveInformation] @{
                            name     = 'Credit Card Number'
                            mincount = '2'
                        })
                    )
                }

                Mock -CommandName Get-ComplianceTag -MockWith {
                    return @{
                        Name = 'TestLabel'
                        Guid = '22222222-2222-2222-2222-222222222222'
                    }
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return $null
                }

                Mock -CommandName Get-RetentionComplianceRule -ParameterFilter { $Policy -eq 'TestPolicy' -or $Identity -eq 'ctaptr-11111111-1111-1111-1111-111111111111' } -MockWith {
                    return @{
                        Name                                = 'ctaptr-11111111-1111-1111-1111-111111111111'
                        Policy                              = 'TestPolicy'
                        ApplyComplianceTag                  = '22222222-2222-2222-2222-222222222222'
                        ContentContainsSensitiveInformation = @(
                            @{
                                name            = 'Credit Card Number'
                                mincount        = '2'
                                maxcount        = '-1'
                                confidencelevel = 'High'
                                rulePackId      = '00000000-0000-0000-0000-000000000000'
                            }
                        )
                    }
                }

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }

                Mock -CommandName Set-RetentionComplianceRule -MockWith {
                }
            }

            It 'Should return Present with the label name from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.ApplyComplianceTag | Should -Be 'TestLabel'
                $result.ContentContainsSensitiveInformation[0].name | Should -Be 'Credit Card Number'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return false from the Test method for a different count' {
                $testParams.ContentContainsSensitiveInformation[0].mincount = '5'
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the existing rule from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCRetentionComplianceRule' -Property $testParams).Set()
                Should -Invoke -CommandName 'Set-RetentionComplianceRule' -Exactly 1 -ParameterFilter {
                    $Identity -eq 'ctaptr-11111111-1111-1111-1111-111111111111' -and $ApplyComplianceTag -eq 'TestLabel'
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

                Mock -CommandName Get-RetentionCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }

                Mock -CommandName Get-RetentionComplianceRule -MockWith {
                    return @{
                        Name                      = 'TestRule'
                        Comment                   = 'This is a Demo Rule'
                        Policy                    = 'TestPolicy'
                        RetentionComplianceAction = 'Keep'
                        RetentionDuration         = 'Unlimited'
                    }
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SCRetentionComplianceRule' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
