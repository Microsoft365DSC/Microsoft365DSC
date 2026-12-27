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
    -DscResource 'O365AgentSettings' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Update-MgBetaCopilotAdminPolicySetting -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                $valueObjects = @{
                    'microsoft.agent.allowedagenttypes' = @{
                        '@odata.type'                              = '#microsoft.graph.copilotPolicySettingAllowedAgentTypesValueObject'
                        areISVAppsAllowed                          = $true
                        areMicrosoftAppsAllowed                    = $true
                        areMicrosoftCertifiedThirdPartyAppsAllowed = $true
                        areTenantScopedAppsAllowed                 = $true
                    }
                    'microsoft.agent.sharing'           = @{
                        '@odata.type'                     = '#microsoft.graph.copilotPolicySettingAgentSharingValueObject'
                        agentSharingLimit                 = @{
                            default  = '50'
                            maxValue = '99'
                            minValue = '1'
                        }
                        isSharingWithGroupsEnabled        = $true
                        isUserSharingLimitEnabled         = $false
                        organizationWideSharingAssignment = @{
                            members                = @(
                                @{
                                    directoryObjectId   = '11111111-1111-1111-1111-111111111111'
                                    directoryObjectType = 'group'
                                }
                            )
                            userAssignmentCategory = 'specificUsers'
                        }
                    }
                    'microsoft.agent.useraccess'        = @{
                        '@odata.type'          = '#microsoft.graph.copilotPolicySettingAgentUserAccessValueObject'
                        members                = @()
                        userAssignmentCategory = 'everyone'
                    }
                }
                foreach ($request in $Requests)
                {
                    @{
                        id     = $request.id
                        status = 200
                        body   = @{
                            valueObject = $valueObjects[$request.url.Split('/')[-1]]
                        }
                    }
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
                return "O365AgentSettings 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The settings are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance  = 'Yes'
                    AllowedAgentTypes = @{
                        AreISVAppsAllowed                          = $true
                        AreMicrosoftAppsAllowed                    = $true
                        AreMicrosoftCertifiedThirdPartyAppsAllowed = $true
                        AreTenantScopedAppsAllowed                 = $true
                    }
                    Sharing           = @{
                        AgentSharingLimit                 = @{
                            Default = '50'
                        }
                        IsSharingWithGroupsEnabled        = $true
                        IsUserSharingLimitEnabled         = $false
                        OrganizationWideSharingAssignment = @{
                            Members                = @(
                                @{
                                    DirectoryObjectId   = '11111111-1111-1111-1111-111111111111'
                                    DirectoryObjectType = 'group'
                                }
                            )
                            UserAssignmentCategory = 'specificUsers'
                        }
                    }
                    UserAccess        = @{
                        UserAssignmentCategory = 'everyone'
                    }
                    Credential        = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'O365AgentSettings' -Property $testParams).Get().ToHashtable()
                $result.IsSingleInstance | Should -Be 'Yes'
                $result.AllowedAgentTypes.AreISVAppsAllowed | Should -Be $true
                $result.Sharing.AgentSharingLimit.Default | Should -Be '50'
                $result.Sharing.OrganizationWideSharingAssignment.Members[0].DirectoryObjectType | Should -Be 'group'
                $result.UserAccess.UserAssignmentCategory | Should -Be 'everyone'
                Should -Invoke -CommandName 'Invoke-M365DSCGraphBatchRequest' -Exactly 1
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365AgentSettings' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The settings are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance  = 'Yes'
                    AllowedAgentTypes = @{
                        AreISVAppsAllowed                          = $false # Updated property
                        AreMicrosoftAppsAllowed                    = $true
                        AreMicrosoftCertifiedThirdPartyAppsAllowed = $true
                        AreTenantScopedAppsAllowed                 = $true
                    }
                    Sharing           = @{
                        AgentSharingLimit                 = @{
                            Default = '40' # Updated property
                        }
                        IsSharingWithGroupsEnabled        = $true
                        IsUserSharingLimitEnabled         = $false
                        OrganizationWideSharingAssignment = @{
                            Members                = @(
                                @{
                                    DirectoryObjectId   = '11111111-1111-1111-1111-111111111111'
                                    DirectoryObjectType = 'group'
                                }
                            )
                            UserAssignmentCategory = 'specificUsers'
                        }
                    }
                    Credential        = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365AgentSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the configured settings from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'O365AgentSettings' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaCopilotAdminPolicySetting' -Exactly 2
                Should -Invoke -CommandName 'Update-MgBetaCopilotAdminPolicySetting' -Exactly 1 -ParameterFilter {
                    $CopilotPolicySettingId -ceq 'microsoft.agent.allowedagenttypes' -and
                    $BodyParameter.valueObject.'@odata.type' -eq '#microsoft.graph.copilotPolicySettingAllowedAgentTypesValueObject' -and
                    $BodyParameter.valueObject.areISVAppsAllowed -eq $false
                }
                Should -Invoke -CommandName 'Update-MgBetaCopilotAdminPolicySetting' -Exactly 1 -ParameterFilter {
                    $CopilotPolicySettingId -ceq 'microsoft.agent.sharing' -and
                    $BodyParameter.Count -eq 1 -and
                    $BodyParameter.valueObject.'@odata.type' -eq '#microsoft.graph.copilotPolicySettingAgentSharingValueObject' -and
                    $BodyParameter.valueObject.agentSharingLimit.default -eq '40' -and
                    $BodyParameter.valueObject.agentSharingLimit.minValue -eq '1' -and
                    $BodyParameter.valueObject.agentSharingLimit.maxValue -eq '99' -and
                    $BodyParameter.valueObject.organizationWideSharingAssignment.members[0].directoryObjectId -eq '11111111-1111-1111-1111-111111111111'
                }
            }
        }

        Context -Name 'The service rejects a read request' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance = 'Yes'
                    Credential       = $Credential
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    foreach ($request in $Requests)
                    {
                        @{
                            id     = $request.id
                            status = 403
                            body   = @{
                                error = @{
                                    message = 'The service message.'
                                }
                            }
                        }
                    }
                }
            }

            It 'Should throw from the Get method' {
                { (New-M365DSCResourceInstance -ResourceName 'O365AgentSettings' -Property $testParams).Get() } | Should -Throw -ExpectedMessage "*'AllowedAgentTypes' failed with status '403'. The service message.*"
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'O365AgentSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -Exactly 1 -ParameterFilter {
                    $Results.AllowedAgentTypes -match 'AreISVAppsAllowed\s+= \$true' -and
                    $Results.Sharing -match 'Default = "50"' -and
                    $Results.Sharing -match 'DirectoryObjectId = "11111111-1111-1111-1111-111111111111"' -and
                    $Results.UserAccess -match 'UserAssignmentCategory = "everyone"'
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
