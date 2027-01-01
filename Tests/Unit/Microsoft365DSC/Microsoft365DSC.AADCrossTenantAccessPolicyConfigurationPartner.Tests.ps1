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
    -DscResource "AADCrossTenantAccessPolicyConfigurationPartner" -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaPolicyCrossTenantAccessPolicyPartner -MockWith {
            }
            Mock -CommandName Update-MgBetaPolicyCrossTenantAccessPolicyPartner -MockWith {
            }
            Mock -CommandName Remove-MgBetaPolicyCrossTenantAccessPolicyPartner -MockWith {
            }
            Mock -CommandName Get-MgBetaPolicyCrossTenantAccessPolicyPartner -MockWith {
                return @{
                    TenantId                           = "12345-12345-12345-12345-12345"
                    appServiceConnectInbound           = @{
                        applications = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'Office365'
                                    targetType = 'application'
                                }
                            )
                        }
                    }
                    blockServiceProviderOutboundAccess = $true
                    m365CollaborationInbound           = @{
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
                    m365CollaborationOutbound          = @{
                        usersAndGroups = @{
                            accessType = 'allowed'
                            targets    = @(
                                @{
                                    target     = 'AllUsers'
                                    targetType = 'user'
                                }
                            )
                        }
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
                                    target     = 'AllUsers'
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
                                    target     = '67890-67890-67890-67890-67890'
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
                    IdentitySynchronization            = @{
                        groupSyncInbound            = @{
                            isSyncAllowed = $true
                        }
                        userSyncInbound             = @{
                            isSyncAllowed = $true
                        }
                        roleEnabledGroupSyncInbound = @{
                            isSyncAllowed = $true
                        }
                    }
                    TenantRestrictions                 = @{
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
                                    target     = 'AllUsers'
                                    targetType = 'user'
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
                return '67890-67890-67890-67890-67890'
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
                    Id          = '67890-67890-67890-67890-67890'
                }
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return "Credentials"
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }
        # Test contexts
        Context -Name "The instance should exist and it doesn't" -Fixture {
            BeforeAll {
                $testParams = @{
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
                            Targets    = @(
                                ([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'John.Smith@contoso.com'
                                    TargetType = 'user'
                                })
                                ([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'My Test Group'
                                    TargetType = 'group'
                                })
                            )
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
                    TenantRestrictions                 = ([MSFT_AADCrossTenantAccessPolicyTenantRestrictions] @{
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    AppServiceConnectInbound           = ([MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'Office365'
                                    TargetType = 'application'
                                }))
                        })
                    })
                    BlockServiceProviderOutboundAccess = $true;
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    IdentitySynchronization            = ([MSFT_AADCrossTenantIdentitySyncPolicyPartnerInbound] @{
                        GroupSyncInbound = ([MSFT_AADCrossTenantGroupSyncInbound] @{
                            IsSyncAllowed = $false
                        })
                        UserSyncInbound  = ([MSFT_AADCrossTenantUserSyncInbound] @{
                            IsSyncAllowed = $true
                        })
                    })
                    M365Capabilities                   = @(([MSFT_M365CapabilityBase] @{
                            Name          = 'crossTenantCalendarAvailabilityBasic'
                            InboundAccess = ([MSFT_M365CapabilityInboundAccess] @{
                                IsAllowed      = $true
                                ResourceScopes = ([MSFT_M365CapabilityResourceScopes] @{
                                    Included = @(([MSFT_M365CapabilityResourceScope] @{
                                            ResourceIdentifier = 'All'
                                            ResourceType       = 'user'
                                        }))
                                    Excluded = @(([MSFT_M365CapabilityResourceScope] @{
                                            ResourceIdentifier = 'ad4fc698-74dc-4f62-9e71-ba9b591e8e74'
                                            ResourceType       = 'group'
                                        }))
                                })
                            })
                        }))
                    Credential                         = $Credential;
                    Ensure                             = "Present";
                    PartnerTenantId                    = "12345-12345-12345-12345-12345";
                }

                Mock -CommandName Get-MgBetaPolicyCrossTenantAccessPolicyPartner -MockWith {
                    return $null
                }

                Mock -CommandName New-MgBetaPolicyCrossTenantAccessPolicyPartner -MockWith {
                    return @{
                        TenantId = '12345-12345-12345-12345-12345'
                    }
                }

                Mock -CommandName Set-MgBetaPolicyCrossTenantAccessPolicyPartnerIdentitySynchronization -MockWith {
                    throw 'Request_MultipleObjectsWithSameKeyValue: A conflicting object with one or more of the specified property values is present in the directory.'
                }

                $script:identitySyncPatchCalls = 0
                Mock -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Method -eq 'PATCH' -and $Uri -like '*/identitySynchronization' } -MockWith {
                    $script:identitySyncPatchCalls++
                    if ($script:identitySyncPatchCalls -eq 1)
                    {
                        throw 'Directory_ObjectNotFound: Unable to read the company information from the directory.'
                    }
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgBetaPolicyCrossTenantAccessPolicyPartner -Exactly 1
                Should -Invoke -ModuleName M365DSCUtil -CommandName Get-M365DSCGroupIdByDisplayName -Exactly 1 -ParameterFilter { $GroupDisplayName -eq 'My Test Group' }
                Should -Invoke -CommandName Set-MgBetaPolicyCrossTenantAccessPolicyPartnerIdentitySynchronization -Exactly 2
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -ParameterFilter { $Method -eq 'PATCH' -and $Uri -like '*/identitySynchronization' } -Exactly 2
                Should -Invoke -ModuleName M365DSCUtil -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'POST' -and $Uri -like '*/partners/12345-12345-12345-12345-12345/m365Capabilities' -and
                    $Body.'@odata.type' -eq '#microsoft.graph.crossTenantCalendarAvailabilityBasic' -and
                    $Body.inboundAccess.resourceScopes.included[0].resourceId -eq 'All' -and
                    $Body.inboundAccess.resourceScopes.excluded[0].resourceId -eq 'ad4fc698-74dc-4f62-9e71-ba9b591e8e74'
                }
            }
        }
        Context -Name "The policy is already in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    TenantRestrictions                 = ([MSFT_AADCrossTenantAccessPolicyTenantRestrictions] @{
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    AppServiceConnectInbound           = ([MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'Office365'
                                    TargetType = 'application'
                                }))
                        })
                    })
                    BlockServiceProviderOutboundAccess = $true;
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    IdentitySynchronization            = ([MSFT_AADCrossTenantIdentitySyncPolicyPartnerInbound] @{
                        GroupSyncInbound            = ([MSFT_AADCrossTenantGroupSyncInbound] @{
                            IsSyncAllowed = $true
                        })
                        UserSyncInbound             = ([MSFT_AADCrossTenantUserSyncInbound] @{
                            IsSyncAllowed = $true
                        })
                        RoleEnabledGroupSyncInbound = ([MSFT_AADCrossTenantRoleEnabledGroupSyncInbound] @{
                            IsSyncAllowed = $true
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
                    PartnerTenantId                    = "12345-12345-12345-12345-12345";
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name "The policy is NOT in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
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
                                    Target     = 'My Drift Group' # Drift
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
                    TenantRestrictions                 = ([MSFT_AADCrossTenantAccessPolicyTenantRestrictions] @{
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    AppServiceConnectInbound           = ([MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'Office365'
                                    TargetType = 'application'
                                }))
                        })
                    })
                    BlockServiceProviderOutboundAccess = $false;
                    M365CollaborationInbound           = ([MSFT_AADCrossTenantAccessPolicyM365CollaborationInboundSetting] @{
                        Users = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    M365CollaborationOutbound          = ([MSFT_AADCrossTenantAccessPolicyM365CollaborationOutboundSetting] @{
                        UsersAndGroups = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'blocked'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    IdentitySynchronization            = ([MSFT_AADCrossTenantIdentitySyncPolicyPartnerInbound] @{
                        GroupSyncInbound            = ([MSFT_AADCrossTenantGroupSyncInbound] @{
                            IsSyncAllowed = $true
                        })
                        UserSyncInbound             = ([MSFT_AADCrossTenantUserSyncInbound] @{
                            IsSyncAllowed = $true
                        })
                        RoleEnabledGroupSyncInbound = ([MSFT_AADCrossTenantRoleEnabledGroupSyncInbound] @{
                            IsSyncAllowed = $false # Drift
                        })
                    })
                    M365Capabilities                   = @(([MSFT_M365CapabilityBase] @{
                            Name          = 'crossTenantMailTipsLimited'
                            InboundAccess = ([MSFT_M365CapabilityInboundAccess] @{
                                IsAllowed      = $true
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
                    PartnerTenantId                    = "12345-12345-12345-12345-12345";
                }

                Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Test() | Should -Be $false
            }
            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Set()
                Should -Invoke -CommandName Update-MgBetaPolicyCrossTenantAccessPolicyPartner -Exactly 1
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'PATCH' -and $Uri -like '*/identitySynchronization' -and $Body.roleEnabledGroupSyncInbound.isSyncAllowed -eq $false
                }
                Should -Invoke -ModuleName M365DSCUtil -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'PATCH' -and $Uri -like '*/m365Capabilities/crossTenantMailTipsLimited' -and $Body.inboundAccess.isAllowed -eq $true -and
                    $Body.inboundAccess.resourceScopes.excluded[0].resourceId -eq '67890-67890-67890-67890-67890'
                }
            }
        }

        Context -Name "The instance exists but it SHOULD NOT" -Fixture {
            BeforeAll {
                $testParams = @{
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    TenantRestrictions                 = ([MSFT_AADCrossTenantAccessPolicyTenantRestrictions] @{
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    AppServiceConnectInbound           = ([MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] @{
                        Applications = ([MSFT_AADCrossTenantAccessPolicyTargetConfiguration] @{
                            AccessType = 'allowed'
                            Targets    = @(([MSFT_AADCrossTenantAccessPolicyTarget] @{
                                    Target     = 'Office365'
                                    TargetType = 'application'
                                }))
                        })
                    })
                    BlockServiceProviderOutboundAccess = $true;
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
                                    Target     = 'AllUsers'
                                    TargetType = 'user'
                                }))
                        })
                    })
                    Credential                         = $Credential;
                    Ensure                             = "Absent";
                    PartnerTenantId                    = "12345-12345-12345-12345-12345";
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Test() | Should -Be $false
            }
            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-MgBetaPolicyCrossTenantAccessPolicyPartner -Exactly 1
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADCrossTenantAccessPolicyConfigurationPartner' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                $result | Should -Match 'crossTenantMailTipsLimited'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
