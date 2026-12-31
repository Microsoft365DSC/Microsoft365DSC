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
                $referencedObject = '{"id":"/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/FakeAssignmentId","properties":{"displayName":"Company locations"}}'
                $content = '{"value":[]}'
                if ($Path -like '*/FakeAssignmentId[?]*')
                {
                    $content = $referencedObject
                }
                elseif ($Path -like '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments[?]*')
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
                id         = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/migration/providers/Microsoft.Authorization/policyExemptions/company-locations-migration'
                name       = 'company-locations-migration'
                properties = @{
                    displayName        = 'Migration project'
                    description        = 'Allows other locations until the migration is completed.'
                    exemptionCategory  = 'Waiver'
                    expiresOn          = '2030-06-30T22:00:00Z'
                    metadata           = @{
                        requestedBy = 'Platform Team'
                    }
                    policyAssignmentId = '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/FakeAssignmentId'
                    resourceSelectors  = @(
                        @{
                            name      = 'Northern Europe'
                            selectors = @(
                                @{
                                    kind = 'resourceLocation'
                                    in   = @('northeurope')
                                }
                            )
                        }
                    )
                }
            }
        }

        # Test contexts
        Context -Name 'The AzurePolicyExemption should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name              = 'company-locations-migration'
                    ScopeId           = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/migration'
                    DisplayName       = 'Migration project'
                    Description       = 'Allows other locations until the migration is completed.'
                    ExemptionCategory = 'Waiver'
                    ExpiresOn         = '2030-06-30T22:00:00Z'
                    Metadata          = '{"requestedBy":"Platform Team"}'
                    PolicyAssignment  = 'Company locations'
                    ResourceSelectors = @(
                        @{
                            Name      = 'Northern Europe'
                            Selectors = @(
                                @{
                                    Kind = 'resourceLocation'
                                    In   = @('northeurope')
                                }
                            )
                        }
                    )
                    Ensure            = 'Present'
                    Credential        = $Credential
                }

                Mock -CommandName Invoke-AzRestMethod -ParameterFilter { $Method -eq 'GET' } -MockWith {
                    return @{
                        StatusCode = 404
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the policy exemption with the id of the referenced object from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $Path -like '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/migration/providers/Microsoft.Authorization/policyExemptions/company-locations-migration?*' -and
                    $properties.policyAssignmentId -eq '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/FakeAssignmentId' -and
                    $Payload -like '*"expiresOn":"2030-06-30T22:00:00Z"*' -and
                    $properties.resourceSelectors[0].selectors[0].in[0] -eq 'northeurope'
                }
            }

            It 'Should throw from the Set method when the referenced object does not exist' {
                $testParams.PolicyAssignment = 'Unknown definition'
                { (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*Could not find an Azure Policy object*'
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 0 -ParameterFilter { $Method -eq 'PUT' }
            }
        }

        Context -Name 'The AzurePolicyExemption exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'company-locations-migration'
                    ScopeId    = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/migration'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Get().ToHashtable().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the policy exemption from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter { $Method -eq 'DELETE' }
            }
        }

        Context -Name 'The AzurePolicyExemption exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name              = 'company-locations-migration'
                    ScopeId           = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/migration'
                    DisplayName       = 'Migration project'
                    Description       = 'Allows other locations until the migration is completed.'
                    ExemptionCategory = 'Waiver'
                    ExpiresOn         = '2030-06-30T22:00:00Z'
                    Metadata          = '{"requestedBy":"Platform Team"}'
                    PolicyAssignment  = 'Company locations'
                    ResourceSelectors = @(
                        @{
                            Name      = 'Northern Europe'
                            Selectors = @(
                                @{
                                    Kind = 'resourceLocation'
                                    In   = @('northeurope')
                                }
                            )
                        }
                    )
                    Ensure            = 'Present'
                    Credential        = $Credential
                }
            }

            It 'Should return the display name of the referenced object from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Get().ToHashtable().PolicyAssignment | Should -Be 'Company locations'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return true from the Test method when the configuration contains the id of the referenced object' {
                $testParams.PolicyAssignment = '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/FakeAssignmentId'
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The AzurePolicyExemption exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name              = 'company-locations-migration'
                    ScopeId           = '/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/migration'
                    DisplayName       = 'Migration project'
                    Description       = 'Allows other locations until the migration is completed.'
                    ExemptionCategory = 'Mitigated' # Updated property
                    ExpiresOn         = '2030-06-30T22:00:00Z'
                    Metadata          = '{"requestedBy":"Platform Team"}'
                    PolicyAssignment  = 'Company locations'
                    ResourceSelectors = @(
                        @{
                            Name      = 'Northern Europe'
                            Selectors = @(
                                @{
                                    Kind = 'resourceLocation'
                                    In   = @('northeurope')
                                }
                            )
                        }
                    )
                    Ensure            = 'Present'
                    Credential        = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should keep the values that are not part of the configuration from the Set method' {
                $testParams.Remove('PolicyAssignment')
                $testParams.Remove('ResourceSelectors')
                $testParams.Description = 'Another description'
                (New-M365DSCResourceInstance -ResourceName 'AzurePolicyExemption' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                    $properties = (ConvertFrom-Json "$Payload").properties
                    $Method -eq 'PUT' -and
                    $properties.description -eq 'Another description' -and
                    $properties.policyAssignmentId -eq '/subscriptions/00000000-0000-0000-0000-000000000000/providers/Microsoft.Authorization/policyAssignments/FakeAssignmentId' -and
                    $properties.resourceSelectors[0].name -eq 'Northern Europe'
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AzurePolicyExemption' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'ScopeId\s+= "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/migration"'
                $result | Should -Match 'PolicyAssignment\s+= "Company locations"'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
