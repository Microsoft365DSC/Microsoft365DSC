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
    -DscResource 'AADAppManagementPolicyAssignment' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
                return @{
                    ResourceUrl = 'https://graph.microsoft.com/'
                }
            }

            Mock -CommandName Get-MgBetaApplication -MockWith {
                return @{
                    Id          = 'application-id'
                    AppId       = '11111111-1111-1111-1111-111111111111'
                    DisplayName = 'Contoso Payroll'
                }
            }

            Mock -CommandName Get-MgBetaServicePrincipal -MockWith {
                return @(
                    @{
                        Id          = 'principal-id-1'
                        AppId       = '22222222-2222-2222-2222-222222222222'
                        DisplayName = 'Contoso Portal'
                    }
                    @{
                        Id          = 'principal-id-2'
                        AppId       = '33333333-3333-3333-3333-333333333333'
                        DisplayName = 'Contoso Portal'
                    }
                )
            }

            Mock -CommandName Get-MgBetaPolicyAppManagementPolicy -MockWith {
                return @(
                    @{
                        Id          = 'policy-id-1'
                        DisplayName = 'Application Credential Restrictions'
                    }
                    @{
                        Id          = 'policy-id-2'
                        DisplayName = 'Partner Application Restrictions'
                    }
                )
            }

            Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Uri -eq '/beta/applications/application-id/appManagementPolicies' } -MockWith {
                return @{
                    value = @(
                        @{
                            id          = 'policy-id-1'
                            displayName = 'Application Credential Restrictions'
                        }
                    )
                }
            }

            Mock -ModuleName M365DSCErrorHandler -CommandName Start-Sleep -MockWith {
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstance = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The policy should be assigned but no policy is assigned' -Fixture {
            BeforeAll {
                $testParams = @{
                    Target            = 'Contoso Payroll'
                    TargetType        = 'Application'
                    PolicyDisplayName = 'Application Credential Restrictions'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }

                Mock -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Uri -eq '/beta/applications/application-id/appManagementPolicies' } -MockWith {
                    return @{
                        value = @()
                    }
                }
            }

            It 'Should return Values from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should assign the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'POST' -and
                    $Uri -eq '/beta/applications/application-id/appManagementPolicies/$ref' -and
                    $Body.'@odata.id' -eq 'https://graph.microsoft.com/beta/policies/appManagementPolicies/policy-id-1'
                }
            }

            It 'Should throw from the Set method when the policy does not exist' {
                $testParams.PolicyDisplayName = 'Unknown Policy'
                { (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Set() } | Should -Throw '*Found 0 app management policies*'
            }
        }

        Context -Name 'The target does not exist' -Fixture {
            BeforeAll {
                $testParams = @{
                    Target            = '11111111-1111-1111-1111-111111111111'
                    TargetType        = 'Application'
                    PolicyDisplayName = 'Application Credential Restrictions'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }

                Mock -CommandName Get-MgBetaApplication -MockWith {
                }
            }

            It 'Should search the application id from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName Get-MgBetaApplication -Exactly 1 -ParameterFilter { $Filter -eq "appId eq '11111111-1111-1111-1111-111111111111'" }
            }

            It 'Should throw from the Set method' {
                { (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Set() } | Should -Throw '*Could not find an object of type Application*'
            }
        }

        Context -Name 'Several targets have the same display name' -Fixture {
            BeforeAll {
                $testParams = @{
                    Target            = 'Contoso Portal'
                    TargetType        = 'ServicePrincipal'
                    PolicyDisplayName = 'Application Credential Restrictions'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }
            }

            It 'Should throw from the Get method' {
                { (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Get() } | Should -Throw '*22222222-2222-2222-2222-222222222222 33333333-3333-3333-3333-333333333333*'
            }
        }

        Context -Name 'A policy is assigned but it should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    Target     = 'Contoso Payroll'
                    TargetType = 'Application'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the assignment from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'DELETE' -and
                    $Uri -eq '/beta/applications/application-id/appManagementPolicies/policy-id-1/$ref'
                }
            }
        }

        Context -Name 'The policy is assigned and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Target            = 'Contoso Payroll'
                    TargetType        = 'Application'
                    PolicyDisplayName = 'Application Credential Restrictions'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'A different policy is assigned' -Fixture {
            BeforeAll {
                $testParams = @{
                    Target            = 'Contoso Payroll'
                    TargetType        = 'Application'
                    PolicyDisplayName = 'Partner Application Restrictions'
                    Ensure            = 'Present'
                    Credential        = $Credential
                }
            }

            It 'Should return Values from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Get().ToHashtable().PolicyDisplayName | Should -Be 'Application Credential Restrictions'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should replace the policy from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' -and $Uri -like '*/policy-id-1/$ref' }
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter { $Method -eq 'POST' -and $Body.'@odata.id' -like '*/policy-id-2' }
            }

            It 'Should accept the id of the policy' {
                $idParams = $testParams.Clone()
                $idParams.PolicyDisplayName = 'policy-id-1'
                (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $idParams).Test() | Should -Be $true
            }

            It 'Should assign the previous policy again when the new assignment fails' {
                Mock -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Method -eq 'POST' -and $Body.'@odata.id' -like '*/policy-id-2' } -MockWith {
                    throw 'Assignment refused'
                }

                { (New-M365DSCResourceInstance -ResourceName 'AADAppManagementPolicyAssignment' -Property $testParams).Set() } | Should -Throw '*Assignment refused*'
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter { $Method -eq 'POST' -and $Body.'@odata.id' -like '*/policy-id-1' }
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                Mock -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Uri -like '/beta/policies/appManagementPolicies/policy-id-1/appliesTo*' } -MockWith {
                    return @{
                        value = @(
                            @{
                                '@odata.type' = '#microsoft.graph.application'
                                id            = 'application-id'
                                appId         = '11111111-1111-1111-1111-111111111111'
                                displayName   = 'Contoso Payroll'
                            }
                            @{
                                '@odata.type' = '#microsoft.graph.servicePrincipal'
                                id            = 'principal-id-2'
                                appId         = '33333333-3333-3333-3333-333333333333'
                                displayName   = 'Contoso Portal'
                            }
                        )
                    }
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADAppManagementPolicyAssignment' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'Target\s+= "Contoso Payroll"'
                $result | Should -Match 'Target\s+= "33333333-3333-3333-3333-333333333333"'
                $result | Should -Match 'TargetType\s+= "ServicePrincipal"'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
