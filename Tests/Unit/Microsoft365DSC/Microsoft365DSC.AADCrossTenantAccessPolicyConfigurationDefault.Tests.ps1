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
    -DscResource "AADCrossTenantAccessPolicyConfigurationDefault" -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -ModuleName M365DSCUtil -CommandName Invoke-M365DSCGraphRequest -MockWith {
                return @{
                    value = @(
                        @{
                            '@odata.type'        = '#microsoft.graph.crossTenantMailTipsLimited'
                            name                 = 'crossTenantMailTipsLimited'
                            lastModifiedDateTime = '2026-01-15T09:57:58.6364196Z'
                            inboundAccess        = @{
                                isAllowed      = $false
                                resourceScopes = @{
                                    included = @(@{ resourceId = 'All'; resourceType = 'user' })
                                    excluded = @(@{ resourceId = 'ad4fc698-74dc-4f62-9e71-ba9b591e8e74'; resourceType = 'group' })
                                }
                            }
                        }
                    )
                }
            }

            Mock -ModuleName M365DSCUtil -CommandName Get-M365DSCGroupDisplayNameById -MockWith {
                return 'My Test Group'
            }

            Mock -CommandName Update-MgBetaPolicyCrossTenantAccessPolicyDefault -MockWith {
            }

            Mock -CommandName Get-MgBetaPolicyCrossTenantAccessPolicyDefault -MockWith {
                return @{
                    AppServiceConnectInbound           = @{
                        applications = @{
                            accessType = 'blocked'
                            targets    = @(
                                @{
                                    target     = 'AllApplications'
                                    targetType = 'application'
                                }
                            )
                        }
                    }
                    AutomaticUserConsentSettings       = @{
                        inboundAllowed  = $true
                        outboundAllowed = $true
                    }
                    B2BCollaborationInbound            = @{
                        applications = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'Office365'
                                    targetType = 'application'
                                }
                            )
                        }
                        usersAndGroups = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'John.Smith@contoso.com'
                                    targetType = 'user'
                                }
                            )
                        }
                    }
                    B2BCollaborationOutbound           = @{
                        Applications = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'AllApplications'
                                    targetType = 'application'
                                }
                            )
                        }
                        usersAndGroups = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'My Test Group'
                                    targetType = 'group'
                                }
                            )
                        }
                    }
                    B2BDirectConnectInbound            = @{
                        applications = @{
                            accessType = 'blocked'
                            targets    = @(
                                @{
                                    target     = 'AllApplications'
                                    targetType = 'application'
                                }
                            )
                        }
                        usersAndGroups = @{
                            accessType = 'blocked'
                            targets    = @(
                                @{
                                    target     = 'John.Smith@contoso.com'
                                    targetType = 'user'
                                }
                            )
                        }
                    }
                    BlockServiceProviderOutboundAccess = $false
                    M365CollaborationInbound           = @{
                        users = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'AllUsers'
                                    targetType = 'user'
                                }
                            )
                        }
                    }
                    M365CollaborationOutbound          = @{
                        usersAndGroups = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'My Test Group'
                                    targetType = 'group'
                                }
                            )
                        }
                    }
                }
            }

            Mock -ModuleName M365DSCUtil -CommandName Get-M365DSCUserIdByPrincipalName -MockWith {
                return '12345-12345-12345-12345-12345'
            }
            Mock -ModuleName M365DSCUtil -CommandName Get-M365DSCGroupIdByDisplayName -MockWith {
                return '12345-12345-12345-12345-12345'
            }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgUser -MockWith {
                return @{
                    UserPrincipalName = 'John.Smith@contoso.com'
                    Id                = "12345-12345-12345-12345-12345"
                }
            }
            Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgGroup -MockWith {
                return @{
                    DisplayName = 'My Test Group'
                    Id          = "12345-12345-12345-12345-12345"
                }
            }

            Mock -CommandName Update-MgBetaPolicyCrossTenantAccessPolicyDefault -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return "Credentials"
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstance =$null
            $Script:ExportMode = $false
        }
        # Test contexts
        Context -Name "The policy is already in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    AutomaticUserConsentSettings       = ([MSFT_AADCrossTenantAccessPolicyAutomaticUserConsentSettings] @{
                        InboundAllowed  = $true
                        OutboundAllowed = $true
                    })
                    B2BCollaborationOutbound           = ([MSFT_AADCrossTenantAccessPolicyB2BSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllApplications'
                                    TargetType = 'application'
                                }))
                        })
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'My Test Group'
                                    TargetType = 'group'
                                }))
                        })
                    })
                    B2BDirectConnectInbound            = ([MSFT_AADCrossTenantAccessPolicyB2BSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllApplications'
                                    TargetType = 'application'
                                }))
                        })
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'John.Smith@contoso.com'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    B2BCollaborationInbound            = ([MSFT_AADCrossTenantAccessPolicyB2BSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'Office365'
                                    TargetType = 'application'
                                }))
                        })
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'John.Smith@contoso.com'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    AppServiceConnectInbound           = ([MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllApplications'
                                    TargetType = 'application'
                                }))
                        })
                    })
                    BlockServiceProviderOutboundAccess = $false
                    M365CollaborationInbound           = ([MSFT_AADCrossTenantAccessPolicyM365CollaborationInboundSetting] @{
                        Users = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    M365CollaborationOutbound          = ([MSFT_AADCrossTenantAccessPolicyM365CollaborationOutboundSetting] @{
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'My Test Group'
                                    TargetType = 'group'
                                }))
                        })
                    })
                    M365Capabilities                   = @(([MSFT_M365CapabilityBase] @{
                            Name          = 'crossTenantMailTipsLimited'
                            InboundAccess = ([MSFT_M365CapabilityInboundAccess] @{
                                IsAllowed      = $false
                                ResourceScopes = ([MSFT_M365CapabilityResourceScopes] @{
                                    Included = @(([MSFT_M365CapabilityResourceScope] @{
                                            ResourceIdentifier = 'All'
                                            ResourceType       = 'user'
                                        }))
                                    Excluded = @(([MSFT_M365CapabilityResourceScope] @{
                                            ResourceIdentifier = 'My Test Group'
                                            ResourceType       = 'group'
                                        }))
                                })
                            })
                        }))
                    Credential                         = $Credential;
                    Ensure                             = "Present";
                    IsSingleInstance                   = "Yes";
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationDefault' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationDefault' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name "The policy is NOT in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    AutomaticUserConsentSettings       = ([MSFT_AADCrossTenantAccessPolicyAutomaticUserConsentSettings] @{
                        InboundAllowed  = $true
                        OutboundAllowed = $true
                    })
                    B2BCollaborationOutbound           = ([MSFT_AADCrossTenantAccessPolicyB2BSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'DriftApp' #Drift
                                    TargetType = 'application'
                                }))
                        })
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'My Test Group'
                                    TargetType = 'group'
                                }))
                        })
                    })
                    B2BDirectConnectInbound            = ([MSFT_AADCrossTenantAccessPolicyB2BSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllApplications'
                                    TargetType = 'application'
                                }))
                        })
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'John.Smith@contoso.com'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    B2BCollaborationInbound            = ([MSFT_AADCrossTenantAccessPolicyB2BSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'Office365'
                                    TargetType = 'application'
                                }))
                        })
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    AppServiceConnectInbound           = ([MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'Office365' #Drift
                                    TargetType = 'application'
                                }))
                        })
                    })
                    BlockServiceProviderOutboundAccess = $true #Drift
                    M365CollaborationInbound           = ([MSFT_AADCrossTenantAccessPolicyM365CollaborationInboundSetting] @{
                        Users = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked' #Drift
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    M365CollaborationOutbound          = ([MSFT_AADCrossTenantAccessPolicyM365CollaborationOutboundSetting] @{
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked' #Drift
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'My Test Group'
                                    TargetType = 'group'
                                }))
                        })
                    })
                    M365Capabilities                   = @(([MSFT_M365CapabilityBase] @{
                            Name          = 'crossTenantMailTipsLimited'
                            InboundAccess = ([MSFT_M365CapabilityInboundAccess] @{
                                IsAllowed = $true
                            })
                        }))
                    Credential                         = $Credential;
                    Ensure                             = "Present";
                    IsSingleInstance                   = "Yes";
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationDefault' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationDefault' -Property $testParams).Test() | Should -Be $false
            }
            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationDefault' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaPolicyCrossTenantAccessPolicyDefault -Exactly 1
                Should -Invoke -ModuleName M365DSCUtil -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'PATCH' -and $Uri -like '*/default/m365Capabilities/crossTenantMailTipsLimited'
                }
            }

            It 'Should throw if a capability is missing in the list' {
                $testParams.M365Capabilities = @()
                { (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationDefault' -Property $testParams).Set() } | Should -Throw "*can't be removed from the default configuration*"
                Should -Invoke -CommandName Update-MgBetaPolicyCrossTenantAccessPolicyDefault -Exactly 0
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

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADCrossTenantAccessPolicyConfigurationDefault' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                $result | Should -Match 'crossTenantMailTipsLimited'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
