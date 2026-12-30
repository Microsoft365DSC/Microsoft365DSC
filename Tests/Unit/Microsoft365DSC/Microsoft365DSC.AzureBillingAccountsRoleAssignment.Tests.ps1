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

$CurrentScriptPath = $PSCommandPath.Split('\')
$CurrentScriptName = $CurrentScriptPath[$CurrentScriptPath.Length -1]
$ResourceName      = $CurrentScriptName.Split('.')[1]
$Global:DscHelper = New-M365DscUnitTestHelper -StubModule $CmdletModule `
    -DscResource $ResourceName -GenericStubModule $GenericStubPath

Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return "Credentials"
            }

            Mock -CommandName New-M365DSCAzureBillingAccountsRoleAssignment -MockWith {
            }

            Mock -CommandName Remove-M365DSCAzureBillingAccountsRoleAssignment -MockWith {
            }

            Mock -CommandName Get-M365DSCAzureBillingAccountsRoleAssignment -MockWith {
                return @{
                    value = @(
                        @{
                            id = '/assignment/22222-22222-22222-22222-22222'
                            properties = @{
                                principalId = '12345-12345-12345-12345-12345'
                                principalType = 'User'
                                RoleDefinitionId = '/providers/Microsoft.Billing/billingAccounts/1e5b9e50-a1ea-581e-fb3a-778b93a06854:6487d5cf-0a7b-42e6-9549-23ca416fb8bf_2019-05-31/billingRoleDefinitions/22222-22222-22222-22222-22222'
                                principalTenantId = '9c888910-6b3b-4c17-8cff-844fefb026d4'
                            }
                        }
                    )
                }
            }

            Mock -CommandName Get-M365DSCAzureBillingAccountsRoleDefinition -MockWith {
                return @{
                    properties = @{
                        roleName = 'Billing account owner'
                    }
                }
            }

            Mock -CommandName Get-M365DSCAzureBillingAccount -MockWith {
                return @{
                    value = @(
                        @{
                            name = "12345-12345-12345-12345-12345"
                            properties = @{
                                displayName = 'MyBillingAccount'
                            }
                        }
                    )
                }
            }

            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgUser -MockWith {
                return @(
                    @{
                        id = '12345-12345-12345-12345-12345'
                        UserPrincipalName = 'John.Smith@Contoso.com'
                    }
                )
            }

            Mock -CommandName Get-M365DSCAzureBillingAccountsRoleAssignment -MockWith {
                return @{
                    value = @(
                        @{
                            id = '/assignment/22222-22222-22222-22222-22222'
                            properties = @{
                                principalId = '12345-12345-12345-12345-12345'
                                principalType = 'User'
                                RoleDefinitionId = '/providers/Microsoft.Billing/billingAccounts/1e5b9e50-a1ea-581e-fb3a-778b93a06854:6487d5cf-0a7b-42e6-9549-23ca416fb8bf_2019-05-31/billingRoleDefinitions/22222-22222-22222-22222-22222'
                                principalTenantId = '9c888910-6b3b-4c17-8cff-844fefb026d4'
                            }
                        }
                    )
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }
        # Test contexts
        Context -Name "The instance should exist but it DOES NOT" -Fixture {
            BeforeAll {
                $testParams = @{
                    BillingAccount        = "MyBillingAccount";
                    PrincipalName         = "John.Smith@contoso.onmicrosoft.com";
                    PrincipalType         = "User";
                    PrincipalTenantId     = '9c888910-6b3b-4c17-8cff-844fefb026d4'
                    RoleDefinition        = "Billing account owner";
                    Ensure                = 'Present'
                    SubscriptionId        = "00000000-0000-0000-0000-000000000000"
                    Credential            = $Credential;
                }

                Mock -CommandName Get-M365DSCAzureBillingAccountsRoleAssignment -MockWith {
                    return $null
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsRoleAssignment' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsRoleAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create a new instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsRoleAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName New-M365DSCAzureBillingAccountsRoleAssignment -Exactly 1
            }
        }

        Context -Name "The instance exists but it SHOULD NOT" -Fixture {
            BeforeAll {
                $testParams = @{
                    BillingAccount        = "MyBillingAccount";
                    PrincipalName         = "John.Smith@contoso.onmicrosoft.com";
                    PrincipalType         = "User";
                    PrincipalTenantId     = '9c888910-6b3b-4c17-8cff-844fefb026d4'
                    RoleDefinition        = "Billing account owner";
                    Ensure                = 'Absent'
                    SubscriptionId        = "00000000-0000-0000-0000-000000000000"
                    Credential            = $Credential;
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsRoleAssignment' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsRoleAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsRoleAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-M365DSCAzureBillingAccountsRoleAssignment -Exactly 1
            }
        }

        Context -Name "The instance exists and values are already in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    BillingAccount        = "MyBillingAccount";
                    PrincipalName         = "John.Smith@contoso.onmicrosoft.com";
                    PrincipalType         = "User";
                    PrincipalTenantId     = '9c888910-6b3b-4c17-8cff-844fefb026d4'
                    RoleDefinition        = "Billing account owner";
                    Ensure                = 'Present'
                    SubscriptionId        = "00000000-0000-0000-0000-000000000000"
                    Credential            = $Credential;
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzureBillingAccountsRoleAssignment' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    SubscriptionId = "00000000-0000-0000-0000-000000000000"
                    Credential     = $Credential;
                }
            }
            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzureBillingAccountsRoleAssignment' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName Get-M365DSCAzureBillingAccountsRoleAssignment -Exactly 1
            }
        }

        Context -Name 'ReverseDSC Tests when the role assignments of one billing account cannot be read' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    SubscriptionId = "00000000-0000-0000-0000-000000000000"
                    Credential     = $Credential;
                }

                Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
                }

                Mock -CommandName Get-M365DSCAzureBillingAccount -MockWith {
                    return @{
                        value = @(
                            @{
                                name       = 'unreadable-account'
                                properties = @{
                                    displayName = 'UnreadableAccount'
                                }
                            }
                            @{
                                name       = "12345-12345-12345-12345-12345"
                                properties = @{
                                    displayName = 'MyBillingAccount'
                                }
                            }
                        )
                    }
                }

                Mock -CommandName Get-M365DSCAzureBillingAccountsRoleAssignment -ParameterFilter { $BillingAccountId -eq 'unreadable-account' } -MockWith {
                    throw 'Azure Billing GET failed (403 Forbidden): AuthorizationFailed'
                }
            }

            It 'Should export the role assignments of the other billing accounts' {
                $Global:M365DSCExportInstanceErrors = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
                try
                {
                    $result = Invoke-M365DSCResourceMethod -ResourceName 'AzureBillingAccountsRoleAssignment' -MethodName 'Export' -Parameters $testParams
                    $result | Should -Match 'MyBillingAccount'
                    $result | Should -Not -Match 'UnreadableAccount'
                    Should -Invoke -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -Exactly 1
                    $Global:M365DSCExportInstanceErrors.Count | Should -Be 1
                    $Global:M365DSCExportInstanceErrors[0].ResourceName | Should -Be 'AzureBillingAccountsRoleAssignment'
                    $Global:M365DSCExportInstanceErrors[0].InstanceName | Should -Be 'UnreadableAccount'
                }
                finally
                {
                    $Global:M365DSCExportInstanceErrors = $null
                }
            }

            It 'Should fail the export when the error is transient' {
                Mock -CommandName Get-M365DSCAzureBillingAccountsRoleAssignment -ParameterFilter { $BillingAccountId -eq 'unreadable-account' } -MockWith {
                    throw 'Azure Billing GET failed (429 TooManyRequests): Throttled'
                }

                { Invoke-M365DSCResourceMethod -ResourceName 'AzureBillingAccountsRoleAssignment' -MethodName 'Export' -Parameters $testParams } |
                    Should -Throw -ExpectedMessage '*429*'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
