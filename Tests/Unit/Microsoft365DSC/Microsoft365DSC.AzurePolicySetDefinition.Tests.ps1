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
                    Content    = $Script:policySetDefinition
                }
            }

            # The helper module reads the referenced policy definitions
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                $builtInDefinition = '{"id":"/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId","properties":{"displayName":"Allowed locations"}}'
                $content = '{"value":[]}'
                if ($Path -like '*/policyDefinitions/FakeBuiltInId[?]*')
                {
                    $content = $builtInDefinition
                }
                elseif ($Path -like '/providers/Microsoft.Authorization/policyDefinitions[?]*')
                {
                    $content = "{`"value`":[$builtInDefinition]}"
                }

                return @{
                    StatusCode = 200
                    Content    = $content
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            $Script:policySetDefinition = ConvertTo-Json -Depth 10 -InputObject @{
                id         = '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policySetDefinitions/company-locations'
                name       = 'company-locations'
                properties = @{
                    displayName            = 'Company locations'
                    description            = 'Limits the locations of resources.'
                    metadata               = @{
                        category  = 'General'
                        createdBy = 'FakeUserId'
                    }
                    parameters             = @{
                        allowedLocations = @{
                            type         = 'Array'
                            defaultValue = @('westeurope')
                        }
                    }
                    policyDefinitionGroups = @(
                        @{
                            name        = 'Locations'
                            displayName = 'Allowed locations'
                        }
                    )
                    policyDefinitions      = @(
                        @{
                            policyDefinitionId          = '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId'
                            policyDefinitionReferenceId = 'allowed-locations'
                            definitionVersion           = '1.*.*'
                            groupNames                  = @('Locations')
                            parameters                  = @{
                                listOfAllowedLocations = @{
                                    value = "[parameters('allowedLocations')]"
                                }
                            }
                        }
                    )
                    policyType             = 'Custom'
                    version                = '1.0.0'
                }
            }
        }

        # Test contexts
        Context -Name 'The AzurePolicySetDefinition should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                   = 'company-locations'
                    ScopeId                = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName            = 'Company locations'
                    Description            = 'Limits the locations of resources.'
                    Metadata               = '{"category":"General"}'
                    Parameters             = '{ "allowedLocations": { "defaultValue": ["westeurope"], "type": "array" } }'
                    PolicyDefinitionGroups = @(
                        @{
                            Name        = 'Locations'
                            DisplayName = 'Allowed locations'
                        }
                    )
                    PolicyDefinitions      = @(
                        @{
                            PolicyDefinition            = 'Allowed locations'
                            PolicyDefinitionReferenceId = 'allowed-locations'
                            GroupNames                  = @('Locations')
                            Parameters                  = '{ "listOfAllowedLocations": { "value": "[parameters(''allowedLocations'')]" } }'
                        }
                    )
                    Version                = '1.0.0'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -eq 'GET' } -MockWith {
                    return @{
                        StatusCode = 404
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the policy set definition with the id of the policy definition from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $Path -like '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policySetDefinitions/company-locations?*' -and
                    $properties.policyDefinitionGroups[0].name -eq 'Locations' -and
                    $properties.policyDefinitions[0].policyDefinitionId -eq '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId' -and
                    $properties.policyDefinitions[0].parameters.listOfAllowedLocations.value -eq "[parameters('allowedLocations')]"
                }
            }

            It 'Should throw from the Set method when the policy definition does not exist' {
                $testParams.PolicyDefinitions[0].PolicyDefinition = 'Unknown definition'
                { (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*Could not find an Azure Policy object*'
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 0 -ParameterFilter { $Method -eq 'PUT' }
            }
        }

        Context -Name 'The AzurePolicySetDefinition exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'company-locations'
                    ScopeId    = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the policy set definition from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' }
            }
        }

        Context -Name 'The AzurePolicySetDefinition exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                   = 'company-locations'
                    ScopeId                = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName            = 'Company locations'
                    Description            = 'Limits the locations of resources.'
                    Metadata               = '{"category":"General"}'
                    Parameters             = '{ "allowedLocations": { "defaultValue": ["westeurope"], "type": "array" } }'
                    PolicyDefinitionGroups = @(
                        @{
                            Name        = 'Locations'
                            DisplayName = 'Allowed locations'
                        }
                    )
                    PolicyDefinitions      = @(
                        @{
                            PolicyDefinition            = 'Allowed locations'
                            PolicyDefinitionReferenceId = 'allowed-locations'
                            GroupNames                  = @('Locations')
                            Parameters                  = '{ "listOfAllowedLocations": { "value": "[parameters(''allowedLocations'')]" } }'
                        }
                    )
                    Version                = '1.0.0'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return the display name of the policy definition from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Get().ToHashtable().PolicyDefinitions[0].PolicyDefinition | Should -Be 'Allowed locations'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return true from the Test method when the configuration contains the id of the policy definition' {
                $testParams.PolicyDefinitions[0].PolicyDefinition = '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId'
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The AzurePolicySetDefinition exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                   = 'company-locations'
                    ScopeId                = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName            = 'Company locations'
                    Description            = 'Another description' # Updated property
                    Metadata               = '{"category":"General"}'
                    Parameters             = '{ "allowedLocations": { "defaultValue": ["westeurope"], "type": "array" } }'
                    PolicyDefinitionGroups = @(
                        @{
                            Name        = 'Locations'
                            DisplayName = 'Allowed locations'
                        }
                    )
                    PolicyDefinitions      = @(
                        @{
                            PolicyDefinition            = 'Allowed locations'
                            PolicyDefinitionReferenceId = 'allowed-locations'
                            GroupNames                  = @('Locations')
                            Parameters                  = '{ "listOfAllowedLocations": { "value": "[parameters(''allowedLocations'')]" } }'
                        }
                    )
                    Version                = '1.0.0'
                    Ensure                 = 'Present'
                    Credential             = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should keep the values of a reference that are not part of the configuration from the Set method' {
                $params = $testParams.Clone()
                $params.PolicyDefinitions = @(
                    @{
                        PolicyDefinition            = 'Allowed locations'
                        PolicyDefinitionReferenceId = 'allowed-locations'
                    }
                )
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $params).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $reference = (ConvertFrom-Json "$Payload").properties.policyDefinitions | Select-Object -First 1
                    $Method -eq 'PUT' -and
                    $reference.definitionVersion -eq '1.*.*' -and
                    $reference.groupNames -contains 'Locations' -and
                    $reference.parameters.listOfAllowedLocations.value -eq "[parameters('allowedLocations')]"
                }
            }

            It 'Should keep the values that are not part of the configuration from the Set method' {
                $testParams.Remove('PolicyDefinitions')
                $testParams.Remove('PolicyDefinitionGroups')
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicySetDefinition' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $properties.description -eq 'Another description' -and
                    $properties.policyDefinitionGroups[0].name -eq 'Locations' -and
                    $properties.policyDefinitions[0].policyDefinitionId -eq '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId'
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

                Mock -CommandName Get-M365DSCAzurePolicyObject -MockWith {
                    return ConvertFrom-Json $Script:policySetDefinition -DateKind String
                }
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzurePolicySetDefinition' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'ScopeId\s+= "/subscriptions/00000000-0000-0000-0000-000000000000"'
                $result | Should -Match 'PolicyDefinition = "Allowed locations"'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
