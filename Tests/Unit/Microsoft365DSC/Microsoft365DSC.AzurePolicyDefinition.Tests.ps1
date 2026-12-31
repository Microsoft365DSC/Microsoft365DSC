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

            Mock -CommandName Invoke-AzRestMethod -MockWith {
                return @{
                    StatusCode = 200
                    Content    = $Script:policyDefinition
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            $Script:policyDefinition = ConvertTo-Json -Depth 10 -InputObject @{
                id         = '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/storage-account-locations'
                name       = 'storage-account-locations'
                properties = @{
                    displayName = 'Allowed locations for storage accounts'
                    description = 'Audits storage accounts outside of the allowed locations.'
                    metadata    = @{
                        category  = 'Storage'
                        createdBy = 'FakeUserId'
                        createdOn = '2026-12-31T14:41:59.4967271Z'
                        updatedBy = 'FakeUserId'
                        updatedOn = '2026-12-31T14:41:59.4967271Z'
                    }
                    mode        = 'Indexed'
                    parameters  = @{
                        allowedLocations = @{
                            type         = 'Array'
                            defaultValue = @('westeurope')
                        }
                    }
                    policyRule  = @{
                        if   = @{
                            field = 'location'
                            notIn = "[parameters('allowedLocations')]"
                        }
                        then = @{
                            effect = 'audit'
                        }
                    }
                    policyType  = 'Custom'
                    version     = '1.0.0'
                }
            }
        }

        # Test contexts
        Context -Name 'The AzurePolicyDefinition should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name        = 'storage-account-locations'
                    ScopeId     = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName = 'Allowed locations for storage accounts'
                    Description = 'Audits storage accounts outside of the allowed locations.'
                    Metadata    = '{"category":"Storage"}'
                    Mode        = 'Indexed'
                    Parameters  = '{ "allowedLocations": { "defaultValue": ["westeurope"], "type": "array" } }'
                    PolicyRule  = '{"then":{"effect":"audit"},"if":{"field":"location","notIn":"[parameters(''allowedLocations'')]"}}'
                    Version     = '1.0.0'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -eq 'GET' } -MockWith {
                    return @{
                        StatusCode = 404
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the policy definition from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $Path -like '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyDefinitions/storage-account-locations?*' -and
                    $properties.policyType -eq 'Custom' -and
                    $properties.metadata.category -eq 'Storage' -and
                    $properties.parameters.allowedLocations.defaultValue[0] -eq 'westeurope' -and
                    $properties.policyRule.then.effect -eq 'audit'
                }
            }
        }

        Context -Name 'The AzurePolicyDefinition exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'storage-account-locations'
                    ScopeId    = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the policy definition from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' }
            }
        }

        Context -Name 'The AzurePolicyDefinition exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name        = 'storage-account-locations'
                    ScopeId     = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName = 'Allowed locations for storage accounts'
                    Description = 'Audits storage accounts outside of the allowed locations.'
                    Metadata    = '{"category":"Storage"}'
                    Mode        = 'Indexed'
                    Parameters  = '{ "allowedLocations": { "defaultValue": ["westeurope"], "type": "array" } }'
                    PolicyRule  = '{"then":{"effect":"audit"},"if":{"field":"location","notIn":"[parameters(''allowedLocations'')]"}}'
                    Version     = '1.0.0'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return the metadata without the values of the service from the Get method' {
                $testParams.Metadata = '{"category":"Other"}'
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Get().ToHashtable().Metadata | Should -Be '{"category":"Storage"}'
                $testParams.Metadata = '{"category":"Storage"}'
            }

            It 'Should return true from the Test method when the JSON only differs in its format' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return false from the Test method when the policy rule is different' {
                $params = $testParams.Clone()
                $params.PolicyRule = $params.PolicyRule.Replace('audit', 'deny')
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $params).Test() | Should -Be $false
            }
        }

        Context -Name 'The AzurePolicyDefinition exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name        = 'storage-account-locations'
                    ScopeId     = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName = 'Allowed locations for storage accounts'
                    Description = 'Audits storage accounts outside of the allowed locations.'
                    Metadata    = '{"category":"Storage"}'
                    Mode        = 'All' # Updated property
                    Parameters  = '{ "allowedLocations": { "defaultValue": ["westeurope"], "type": "array" } }'
                    PolicyRule  = '{"then":{"effect":"audit"},"if":{"field":"location","notIn":"[parameters(''allowedLocations'')]"}}'
                    Version     = '1.0.0'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should keep the values that are not part of the configuration from the Set method' {
                $testParams.Remove('Description')
                $testParams.Remove('PolicyRule')
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $properties.mode -eq 'All' -and
                    $properties.description -eq 'Audits storage accounts outside of the allowed locations.' -and
                    $properties.policyRule.if.field -eq 'location'
                }
            }

            It 'Should throw from the Set method when Azure rejects the request' {
                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -eq 'PUT' } -MockWith {
                    return @{
                        StatusCode = 400
                        Content    = '{"error":{"code":"InvalidPolicyRule","message":"The policy rule is invalid."}}'
                    }
                }

                { (New-M365DSCResourceInstance -ResourceName 'AzurePolicyDefinition' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*InvalidPolicyRule*'
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                Mock -CommandName Get-M365DSCAzurePolicyObject -MockWith {
                    return ConvertFrom-Json $Script:policyDefinition -DateKind String
                }
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzurePolicyDefinition' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'ScopeId\s+= "/subscriptions/00000000-0000-0000-0000-000000000000"'
                $result | Should -Match 'allowedLocations'
                $result | Should -Not -Match 'createdBy'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
