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
                    Content    = $Script:policyObject
                }
            }

            # The helper module reads the referenced object
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                $referencedObject = '{"id":"/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId","properties":{"displayName":"Allowed locations"}}'
                $content = '{"value":[]}'
                if ($Path -like '*/FakeBuiltInId[?]*')
                {
                    $content = $referencedObject
                }
                elseif ($Path -like '/providers/Microsoft.Authorization/policyDefinitions[?]*')
                {
                    $content = "{`"value`":[$referencedObject]}"
                }

                return @{
                    StatusCode = 200
                    Content    = $content
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            $Script:policyObject = ConvertTo-Json -Depth 10 -InputObject @{
                id         = '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/company-locations'
                name       = 'company-locations'
                location   = 'westeurope'
                identity   = @{
                    type        = 'SystemAssigned'
                    principalId = 'FakePrincipalId'
                }
                properties = @{
                    displayName           = 'Company locations'
                    enforcementMode       = 'DoNotEnforce'
                    metadata              = @{
                        assignedBy = 'Platform Team'
                        createdBy  = 'FakeUserId'
                    }
                    nonComplianceMessages = @(
                        @{
                            message = 'Resources are only allowed in the locations of the company.'
                        }
                    )
                    notScopes             = @('/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/global-services')
                    parameters            = @{
                        listOfAllowedLocations = @{
                            value = @('westeurope')
                        }
                    }
                    policyDefinitionId    = '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId'
                    resourceSelectors     = @(
                        @{
                            name      = 'Storage accounts'
                            selectors = @(
                                @{
                                    kind = 'resourceType'
                                    in   = @('Microsoft.Storage/storageAccounts')
                                }
                            )
                        }
                    )
                }
            }
        }

        # Test contexts
        Context -Name 'The AzurePolicyAssignment should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                  = 'company-locations'
                    ScopeId               = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName           = 'Company locations'
                    EnforcementMode       = 'DoNotEnforce'
                    IdentityType          = 'SystemAssigned'
                    Location              = 'westeurope'
                    Metadata              = '{"assignedBy":"Platform Team"}'
                    NonComplianceMessages = @(
                        @{
                            Message = 'Resources are only allowed in the locations of the company.'
                        }
                    )
                    NotScopes             = @('/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/global-services')
                    Parameters            = '{ "listOfAllowedLocations": { "value": ["westeurope"] } }'
                    PolicyDefinition      = 'Allowed locations'
                    ResourceSelectors     = @(
                        @{
                            Name      = 'Storage accounts'
                            Selectors = @(
                                @{
                                    Kind = 'resourceType'
                                    In   = @('Microsoft.Storage/storageAccounts')
                                }
                            )
                        }
                    )
                    Ensure                = 'Present'
                    Credential            = $Credential
                }

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -eq 'GET' } -MockWith {
                    return @{
                        StatusCode = 404
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the policy assignment with the id of the referenced object from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $Path -like '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/company-locations?*' -and
                    $properties.policyDefinitionId -eq '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId' -and
                    $properties.resourceSelectors[0].selectors[0].in[0] -eq 'Microsoft.Storage/storageAccounts' -and
                    (ConvertFrom-Json "$Payload").identity.type -eq 'SystemAssigned'
                }
            }

            It 'Should throw from the Set method when the referenced object does not exist' {
                $testParams.PolicyDefinition = 'Unknown definition'
                { (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*Could not find an Azure Policy object*'
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 0 -ParameterFilter { $Method -eq 'PUT' }
            }
        }

        Context -Name 'The AzurePolicyAssignment exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'company-locations'
                    ScopeId    = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the policy assignment from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' }
            }
        }

        Context -Name 'The AzurePolicyAssignment exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                  = 'company-locations'
                    ScopeId               = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName           = 'Company locations'
                    EnforcementMode       = 'DoNotEnforce'
                    IdentityType          = 'SystemAssigned'
                    Location              = 'westeurope'
                    Metadata              = '{"assignedBy":"Platform Team"}'
                    NonComplianceMessages = @(
                        @{
                            Message = 'Resources are only allowed in the locations of the company.'
                        }
                    )
                    NotScopes             = @('/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/global-services')
                    Parameters            = '{ "listOfAllowedLocations": { "value": ["westeurope"] } }'
                    PolicyDefinition      = 'Allowed locations'
                    ResourceSelectors     = @(
                        @{
                            Name      = 'Storage accounts'
                            Selectors = @(
                                @{
                                    Kind = 'resourceType'
                                    In   = @('Microsoft.Storage/storageAccounts')
                                }
                            )
                        }
                    )
                    Ensure                = 'Present'
                    Credential            = $Credential
                }
            }

            It 'Should return the display name of the referenced object from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Get().ToHashtable().PolicyDefinition | Should -Be 'Allowed locations'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return true from the Test method when the configuration contains the id of the referenced object' {
                $testParams.PolicyDefinition = '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId'
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The AzurePolicyAssignment exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                  = 'company-locations'
                    ScopeId               = '/subscriptions/00000000-0000-0000-0000-000000000000'
                    DisplayName           = 'Company locations'
                    EnforcementMode       = 'DoNotEnforce'
                    IdentityType          = 'None' # Updated property
                    Location              = 'westeurope'
                    Metadata              = '{"assignedBy":"Platform Team"}'
                    NonComplianceMessages = @(
                        @{
                            Message = 'Resources are only allowed in the locations of the company.'
                        }
                    )
                    NotScopes             = @('/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/global-services')
                    Parameters            = '{ "listOfAllowedLocations": { "value": ["westeurope"] } }'
                    PolicyDefinition      = 'Allowed locations'
                    ResourceSelectors     = @(
                        @{
                            Name      = 'Storage accounts'
                            Selectors = @(
                                @{
                                    Kind = 'resourceType'
                                    In   = @('Microsoft.Storage/storageAccounts')
                                }
                            )
                        }
                    )
                    Ensure                = 'Present'
                    Credential            = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should send the user assigned identity and the overrides from the Set method' {
                $params = $testParams.Clone()
                $params.IdentityType = 'UserAssigned'
                $params.IdentityId = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/identities/providers/Microsoft.ManagedIdentity/userAssignedIdentities/policy'
                $params.Overrides = @(@{ Kind = 'policyEffect'; Value = 'audit' })
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $params).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $body = ConvertFrom-Json "$Payload"
                    $Method -eq 'PUT' -and
                    $body.identity.type -eq 'UserAssigned' -and
                    $body.identity.userAssignedIdentities.PSObject.Properties.Name -eq $params.IdentityId -and
                    $body.properties.metadata.assignedBy -eq 'Platform Team' -and
                    $body.properties.parameters.listOfAllowedLocations.value -contains 'westeurope' -and
                    $Payload -like '*"overrides":[[]{*'
                }
            }

            It 'Should keep the values that are not part of the configuration from the Set method' {
                $testParams.Remove('PolicyDefinition')
                $testParams.Remove('IdentityType')
                $testParams.Description = 'Another description'
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyAssignment' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $properties.description -eq 'Another description' -and
                    $properties.policyDefinitionId -eq '/providers/Microsoft.Authorization/policyDefinitions/FakeBuiltInId' -and
                    (ConvertFrom-Json "$Payload").identity.type -eq 'SystemAssigned'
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
                    return ConvertFrom-Json $Script:policyObject -DateKind String
                }
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzurePolicyAssignment' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'ScopeId\s+= "/subscriptions/00000000-0000-0000-0000-000000000000"'
                $result | Should -Match 'PolicyDefinition\s+= "Allowed locations"'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
