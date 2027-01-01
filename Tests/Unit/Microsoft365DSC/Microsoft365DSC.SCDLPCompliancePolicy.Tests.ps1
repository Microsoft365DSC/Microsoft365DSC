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
    -DscResource 'SCDLPCompliancePolicy' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Import-PSSession -MockWith {
            }

            Mock -CommandName New-PSSession -MockWith {
            }

            Mock -CommandName Remove-DLPCompliancePolicy -MockWith {
            }

            Mock -CommandName Set-DLPCompliancePolicy -MockWith {
            }

            Mock -CommandName New-DLPCompliancePolicy -MockWith {
                return @{

                }
            }

            Mock -CommandName Get-MgDirectoryAdministrativeUnit -ModuleName M365DSCPrincipalUtil -MockWith {
                return @{
                    Id          = '11111111-1111-1111-1111-111111111111'
                    DisplayName = 'New York Office'
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name "Policy doesn't already exist" -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure             = 'Present'
                    Credential         = $Credential
                    Priority           = 1
                    SharePointLocation = 'https://contoso.sharepoint.com/sites/demo'
                    Name               = 'TestPolicy'
                    DisplayName        = 'Test Policy'
                }

                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return $null
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'

                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                        Mode = 'PendingDeletion'
                    }
                }
                ((New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Set()
            }
        }

        Context -Name 'Policy already exists' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                             = 'Present'
                    Credential                         = $Credential
                    Priority                           = 1
                    Mode                               = 'Enable'
                    SharePointLocation                 = @('https://contoso.sharepoint.com/sites/demo')
                    PolicyRBACScopes                   = @('New York Office')
                    EndpointDlpAdaptiveScopes          = @('Finance Users')
                    EndpointDlpAdaptiveScopesException = @('Contractors')
                    ExchangeAdaptiveScopes             = @('Finance Users')
                    ExchangeAdaptiveScopesException    = @('Contractors')
                    OneDriveAdaptiveScopes             = @('Finance Users')
                    OneDriveAdaptiveScopesException    = @('Contractors')
                    SharePointAdaptiveScopes           = @('Finance Sites')
                    SharePointAdaptiveScopesException  = @('Archived Sites')
                    TeamsAdaptiveScopes                = @('Finance Users')
                    TeamsAdaptiveScopesException       = @('Contractors')
                    Name                               = 'TestPolicy'
                    DisplayName                        = 'Test Policy'
                }

                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        PolicyRBACScopes                   = [System.Collections.ArrayList]@('11111111-1111-1111-1111-111111111111')
                        Name                               = 'TestPolicy'
                        DisplayName                        = 'Test Policy'
                        Priority                           = 1
                        Mode                               = 'Enable'
                        EndpointDlpAdaptiveScopes          = @(@{ Name = 'Finance Users' })
                        EndpointDlpAdaptiveScopesException = @(@{ Name = 'Contractors' })
                        ExchangeAdaptiveScopes             = @(@{ Name = 'Finance Users' })
                        ExchangeAdaptiveScopesException    = @(@{ Name = 'Contractors' })
                        OneDriveAdaptiveScopes             = @(@{ Name = 'Finance Users' })
                        OneDriveAdaptiveScopesException    = @(@{ Name = 'Contractors' })
                        SharePointAdaptiveScopes           = @(@{ Name = 'Finance Sites' })
                        SharePointAdaptiveScopesException  = @(@{ Name = 'Archived Sites' })
                        TeamsAdaptiveScopes                = @(@{ Name = 'Finance Users' })
                        TeamsAdaptiveScopesException       = @(@{ Name = 'Contractors' })
                        SharePointLocation                 = @(
                            @{
                                Name = 'https://contoso.sharepoint.com/sites/demo'
                            }
                        )
                    }
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should recreate from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Set()
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return the name of the administrative unit from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Get()
                $result.PolicyRBACScopes | Should -Be @('New York Office')
            }

            It 'Should pass the id of the administrative unit from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Set-DLPCompliancePolicy -Exactly 1 -ParameterFilter {
                    $PolicyRBACScopes -contains '11111111-1111-1111-1111-111111111111'
                }
            }
        }

        Context -Name 'Policy should not exist' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure             = 'Absent'
                    Credential         = $Credential
                    SharePointLocation = 'https://contoso.sharepoint.com/sites/demo'
                    Name               = 'TestPolicy'
                }

                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        Name = 'TestPolicy'
                    }
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should delete from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Set()
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
        }

        Context -Name 'Policy Exists but Needs to Update Settings' -Fixture {
            BeforeAll {
                $testParams = @{
                    Ensure                      = 'Present'
                    Credential                  = $Credential
                    SharePointLocation          = @('https://contoso.sharepoint.com/sites/demo', 'https://northwind.com')
                    SharePointLocationException = @('https://contoso.sharepoint.com/sites/ex', 'https://northwind.com/ex')
                    OneDriveLocation            = @('https://contoso.sharepoint.com/sites/demo', 'https://northwind.com')
                    ExchangeLocation            = @('https://owa.contoso.com')
                    OneDriveLocationException   = @('https://tailspin.com/sites/', 'https://tailspin.com/od')
                    TeamsLocation               = @('john.smith@contoso.com', 'jane.doe@contoso.com')
                    TeamsLocationException      = @('https://contoso.sharepoint.com/sites/ex', 'https://northwind.com/ex')
                    Name                        = 'TestPolicy'
                    OneDriveSharedByMemberOf    = @("Contoso's Group")
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -MockWith {
                    return @{
                        Id = '19ee4a27-a2cb-4f70-8eb1-1dfc572d6ffc'
                    }
                }

                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        Name                        = 'TestPolicy'
                        ExchangeLocation            = @('https://owa.tailspin.com')
                        SharePointLocation          = @(
                            @{
                                Name = 'https://contoso.sharepoint.com/sites/demo'
                            },
                            @{
                                Name = 'https://tailspin.com'
                            }
                        )
                        SharePointLocationException = @(@{ Name = 'https://contoso.sharepoint.com/od' }, @{ Name = 'https://northwind.com/ex' })
                        OneDriveLocation            = @(
                            @{
                                Name = 'https://contoso.sharepoint.com/sites/demo'
                            },
                            @{
                                Name = 'https://tailspin.com'
                            }
                        )
                        OneDriveLocationException   = @(@{ Name = 'https://tailspin.com/sites/' }, @{ Name = 'https://tailspin.com' })
                        TeamsLocation               = @(
                            @{
                                Name = 'john.smith@contoso.com'
                            },
                            @{
                                Name = 'bob.houle@contoso.com'
                            }
                        )
                        TeamsLocationException      = @(@{ Name = 'https://tailspin.com/sites/' }, @{ Name = 'https://tailspin.com' })
                    }
                }
            }

            It 'Should update location from the Set method' {
                $instance = New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams
                $instance.Get().SharePointLocationException | Should -Be @('https://contoso.sharepoint.com/od', 'https://northwind.com/ex')
                $instance.Set()
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -Exactly 1 -ParameterFilter { $Filter -eq "displayName eq 'Contoso''s Group'" }
            }
        }

        Context -Name 'Policy for Microsoft 365 Copilot' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name              = 'CopilotPolicy'
                    EnforcementPlanes = @('CopilotExperiences')
                    Locations         = @(
                        [MSFT_SCDLPPolicyLocation] @{
                            Workload   = 'Applications'
                            Location   = 'Copilot.M365'
                            Inclusions = @(
                                [MSFT_SCDLPPolicyLocationMember] @{ Type = 'Group'; Identity = 'Contoso Group' }
                            )
                            Exclusions = @(
                                [MSFT_SCDLPPolicyLocationMember] @{ Type = 'IndividualResource'; Identity = 'john.smith@contoso.com' }
                            )
                        }
                    )
                    Ensure            = 'Present'
                    Credential        = $Credential
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -MockWith {
                    return @{
                        Id = '19ee4a27-a2cb-4f70-8eb1-1dfc572d6ffc'
                    }
                }
            }

            It 'Should create the policy with all members' {
                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return $null
                }
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Set()
                Should -Invoke -CommandName New-DLPCompliancePolicy -Exactly 1 -ParameterFilter {
                    $location = $Locations | ConvertFrom-Json
                    $location.Inclusions.Identity -eq '19ee4a27-a2cb-4f70-8eb1-1dfc572d6ffc' -and $location.Exclusions.Identity -eq 'john.smith@contoso.com' -and $ErrorAction -eq 'Stop'
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -MockWith {
                }
                { (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*None of the groups in Inclusions*'
            }

            It 'Should return true from the Test method when the members match' {
                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        Name              = 'CopilotPolicy'
                        EnforcementPlanes = @('CopilotExperiences')
                        Locations         = '[{"Workload":"Applications","Location":"470f2276-e011-4e9d-a6ec-20768be3a4b0","Inclusions":[{"Type":"Group","Identity":"19ee4a27-a2cb-4f70-8eb1-1dfc572d6ffc","DisplayName":"Contoso Group","Name":"group@contoso.com"}],"Exclusions":[{"Type":"IndividualResource","Identity":"8866f85b-ad8c-472a-abcb-4d90ce655daa","DisplayName":"John Smith","Name":"john.smith@contoso.com"}]}]'
                    }
                }
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should return false from the Test method when only the exclusions are missing' {
                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        Name              = 'CopilotPolicy'
                        EnforcementPlanes = @('CopilotExperiences')
                        Locations         = '[{"Workload":"Applications","Location":"Copilot.M365","Inclusions":[{"Type":"Group","Identity":"19ee4a27-a2cb-4f70-8eb1-1dfc572d6ffc","DisplayName":"Contoso Group","Name":"group@contoso.com"}]}]'
                    }
                }
                (New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should add and remove members of an existing policy' {
                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        Name              = 'CopilotPolicy'
                        EnforcementPlanes = @('CopilotExperiences')
                        Locations         = '[{"Workload":"Applications","Location":"Copilot.M365","Inclusions":[{"Type":"IndividualResource","Identity":"8866f85b-ad8c-472a-abcb-4d90ce655daa","DisplayName":"Jane Doe","Name":"jane.doe@contoso.com"}]},{"Workload":"Applications","Location":"5d014bc3-279d-4cf9-ad38-c903c300b13d","LocationSource":"Entra","LocationType":"Individual","Inclusions":[{"Type":"Tenant","Identity":"All","DisplayName":"All","Name":"All"}]}]'
                    }
                }
                $instance = New-M365DSCResourceInstance -ResourceName 'SCDLPCompliancePolicy' -Property $testParams
                $instance.Get().Locations[1].LocationSource | Should -Be 'Entra'
                $instance.Test() | Should -Be $false
                $instance.Set()
                Should -Invoke -CommandName Set-DLPCompliancePolicy -Exactly 1 -ParameterFilter {
                    $location = $Locations | ConvertFrom-Json
                    $location.AddInclusions.Type -eq 'Group' -and
                    $location[0].RemoveInclusions.Identity -eq 'jane.doe@contoso.com' -and
                    $location[1].Location -eq '5d014bc3-279d-4cf9-ad38-c903c300b13d' -and
                    $location[1].RemoveInclusions.Identity -eq 'All' -and
                    $location.AddExclusions.Identity -eq 'john.smith@contoso.com' -and
                    $null -eq $location[0].RemoveExclusions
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

                Mock -CommandName Get-DLPCompliancePolicy -MockWith {
                    return @{
                        Name                        = 'TestPolicy'
                        ExchangeLocation            = @('https://owa.tailspin.com')
                        SharePointLocation          = @(
                            @{
                                Name = 'https://contoso.sharepoint.com/sites/demo'
                            },
                            @{
                                Name = 'https://tailspin.com'
                            }
                        )
                        SharePointLocationException = @(@{ Name = 'https://contoso.sharepoint.com/od' }, @{ Name = 'https://northwind.com/ex' })
                        OneDriveLocation            = @(
                            @{
                                Name = 'https://contoso.sharepoint.com/sites/demo'
                            },
                            @{
                                Name = 'https://tailspin.com'
                            }
                        )
                        OneDriveLocationException   = @(@{ Name = 'https://tailspin.com/sites/' }, @{ Name = 'https://tailspin.com' })
                        TeamsLocation               = @(
                            @{
                                Name = 'john.smith@contoso.com'
                            },
                            @{
                                Name = 'bob.houle@contoso.com'
                            }
                        )
                        TeamsLocationException      = @(@{ Name = 'https://tailspin.com/sites/' }, @{ Name = 'https://tailspin.com' })
                    }
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SCDLPCompliancePolicy' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
