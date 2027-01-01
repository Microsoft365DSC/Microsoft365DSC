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
    -DscResource 'AADUser' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Get-MgUser -MockWith {
            }

            Mock -CommandName Update-MgUser -MockWith {
            }

            Mock -CommandName Get-MgBetaRoleManagementDirectoryRoleAssignment -MockWith {
                return @()
            }

            Mock -CommandName Get-MgUserMemberOfAsGroup -MockWith {
            }

            Mock -CommandName New-MgGroupMemberByRef -MockWith {
            }

            Mock -CommandName Remove-MgGroupMemberDirectoryObjectByRef -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                return @()
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false

            # Base user returned by Get-MgUser. Contexts clone this and modify only the
            # values relevant to the scenario they exercise.
            function Get-BaseMgUser
            {
                return @{
                    Id                            = '12345-12345-12345-12345-12345'
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    PasswordPolicies              = 'NONE'
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    }
                    Ensure                        = 'Present'
                }
            }
        }

        # Test contexts
        Context -Name "When the user doesn't already exist" -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    LicenseAssignment             = @('ENTERPRISE_PREMIUM')
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    Credential                    = $Credential
                }

                Mock -CommandName New-MgUser -MockWith {
                    return @{
                        UserPrincipalName = 'JohnSmith@contoso.onmicrosoft.com'
                    }
                }

                Mock -CommandName Get-MgBetaSubscribedSku -MockWith {
                    return @{
                        SkuPartNumber = 'ENTERPRISE_PREMIUM'
                        SkuID         = '12345-12345-12345-12345-12345'
                    }
                }
            }

            It 'Should return absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the new User in the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Set()
                Should -Invoke -CommandName New-MgUser -Exactly 1 -ParameterFilter {
                    $BodyParameter.passwordProfile.password -is [System.String] -and $BodyParameter.passwordProfile.password.Length -eq 30
                }
            }
        }

        Context -Name 'When the user already exists' -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    LicenseAssignment             = @('ENTERPRISE_PREMIUM')
                    Password                      = $Credential
                    Ensure                        = 'Present'
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    EmployeeOrgData               = ([MSFT_AADUserEmployeeOrgData] @{
                        CostCenter = 'CC-4100'
                        Division   = 'Corporate Services'
                    })
                    AuthorizationInfo             = ([MSFT_AADUserAuthorizationInfo] @{
                        CertificateUserIds = [System.String[]]@('X509:<PN>JohnSmith@contoso.onmicrosoft.com')
                    })
                    Manager                       = 'Manager@contoso.onmicrosoft.com'
                    Sponsors                      = @('Sponsor@contoso.onmicrosoft.com', 'Finance Team')
                    AdministrativeUnits           = @('Unit One', 'unit-2')
                    Credential                    = $Credential
                }

                Mock -CommandName Get-MgUser -MockWith {
                    return @{
                        UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                        DisplayName                   = 'John Smith'
                        GivenName                     = 'John'
                        Surname                       = 'Smith'
                        UsageLocation                 = 'US'
                        PasswordPolicies              = 'NONE'
                        CompanyName                   = 'Contoso'
                        AgeGroup                      = 'Adult'
                        EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                        EmployeeId                    = 'E1234567'
                        EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                        EmployeeType                  = 'Employee'
                        OnPremisesExtensionAttributes = @{
                            ExtensionAttribute1 = 'Head Office'
                            ExtensionAttribute2 = 'Cost Center 4100'
                        }
                        EmployeeOrgData               = @{
                            costCenter = 'CC-4100'
                            division   = 'Corporate Services'
                        }
                        AuthorizationInfo             = @{
                            certificateUserIds = @('X509:<PN>JohnSmith@contoso.onmicrosoft.com')
                        }
                        Ensure                        = 'Present'
                    }
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        @{
                            id = "License"
                            body = @{
                                value = @{
                                    SkuPartNumber = 'ENTERPRISE_PREMIUM'
                                }
                            }
                        }
                        @{
                            id   = 'Manager'
                            body = @{
                                userPrincipalName = 'Manager@contoso.onmicrosoft.com'
                            }
                        }
                        @{
                            id   = 'AdministrativeUnits'
                            body = @{
                                value = @(
                                    @{
                                        id          = 'unit-1'
                                        displayName = 'Unit One'
                                    }
                                    @{
                                        id          = 'unit-2'
                                        displayName = 'Unit Two'
                                    }
                                    @{
                                        id             = 'unit-3'
                                        displayName    = 'Dynamic Unit'
                                        membershipType = 'Dynamic'
                                    }
                                )
                            }
                        }
                        @{
                            id   = 'Sponsors'
                            body = @{
                                value = @(
                                    @{
                                        userPrincipalName = 'Sponsor@contoso.onmicrosoft.com'
                                    }
                                    @{
                                        displayName = 'Finance Team'
                                    }
                                )
                            }
                        }
                    )
                }

                Mock -CommandName Get-MgBetaSubscribedSku -MockWith {
                    return @{
                        SkuPartNumber = 'ENTERPRISE_PREMIUM'
                        SkuID         = '12345-12345-12345-12345-12345'
                    }
                }
            }

            It 'Should return present from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Manager | Should -Be 'Manager@contoso.onmicrosoft.com'
                $result.Sponsors | Should -Be @('Sponsor@contoso.onmicrosoft.com', 'Finance Team')
                $result.EmployeeOrgData.CostCenter | Should -Be 'CC-4100'
                $result.AuthorizationInfo.CertificateUserIds | Should -Be @('X509:<PN>JohnSmith@contoso.onmicrosoft.com')
                Should -Invoke -CommandName Get-MgBetaRoleManagementDirectoryRoleAssignment -Exactly 1 -ParameterFilter { $Filter -like 'principalId eq *' }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $True
            }
        }

        Context -Name 'When the user already exists but has a different license assigned' -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    LicenseAssignment             = @()
                    Password                      = $Credential
                    Ensure                        = 'Present'
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    Credential                    = $Credential
                }

                Mock -CommandName Get-MgUser -MockWith {
                    return @{
                        UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                        DisplayName                   = 'John Smith'
                        GivenName                     = 'John'
                        Surname                       = 'Smith'
                        UsageLocation                 = 'US'
                        PasswordPolicies              = 'NONE'
                        CompanyName                   = 'Contoso'
                        AgeGroup                      = 'Adult'
                        EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                        EmployeeId                    = 'E1234567'
                        EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                        EmployeeType                  = 'Employee'
                        OnPremisesExtensionAttributes = @{
                            ExtensionAttribute1 = 'Head Office'
                            ExtensionAttribute2 = 'Cost Center 4100'
                        }
                        Ensure                        = 'Present'
                    }
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        @{
                            id = "License"
                            body = @{
                                value = @{
                                    SkuPartNumber = 'ENTERPRISE_PREMIUM'
                                }
                            }
                        }
                    )
                }

                Mock -CommandName Get-MgBetaSubscribedSku -MockWith {
                    return @{
                        SkuPartNumber = 'ENTERPRISE_PREMIUM'
                        SkuID         = '12345-12345-12345-12345-12345'
                    }
                }

                Mock -CommandName Set-MgUserLicense -MockWith {
                }
            }

            It 'Should return present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should remove the License Assignment in the Set Method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Set()
                Should -Invoke -CommandName Set-MgUserLicense -Exactly 1 -ParameterFilter {
                    $AddLicenses.Count -eq 0 -and $RemoveLicenses.Count -eq 1 -and $RemoveLicenses[0] -eq '12345-12345-12345-12345-12345'
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $false
            }
        }

        Context -Name 'When the user already exists but is not a member of a specified group' -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    MemberOf                      = 'TestGroup'
                    Password                      = $Credential
                    Ensure                        = 'Present'
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    Credential                    = $Credential
                }

                Mock -CommandName Get-MgUser -MockWith {
                    return @{
                        UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                        DisplayName                   = 'John Smith'
                        GivenName                     = 'John'
                        Surname                       = 'Smith'
                        UsageLocation                 = 'US'
                        PasswordPolicies              = 'NONE'
                        CompanyName                   = 'Contoso'
                        AgeGroup                      = 'Adult'
                        EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                        EmployeeId                    = 'E1234567'
                        EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                        EmployeeType                  = 'Employee'
                        OnPremisesExtensionAttributes = @{
                            ExtensionAttribute1 = 'Head Office'
                            ExtensionAttribute2 = 'Cost Center 4100'
                        }
                    }
                }

                Mock -CommandName Get-MgGroup -MockWith {
                    return @{
                        DisplayName       = 'TestGroup'
                        Id                = '12345-12345-12345-12345-98765'
                        MailNickName      = 'TestGroup'
                        Description       = '<...>'
                        GroupTypes        = @()
                    }
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        @{
                            id = "MemberOf"
                            body = @{
                                value = @()
                            }
                        }
                    )
                }
            }

            It 'Should return present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should add the user to the group in the Set Method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgGroupMemberByRef' -Exactly 1
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $false
            }
        }

        Context -Name 'When the user already exists and is a member of a group and the property is not specified' -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    #MemberOf             = @('TestGroup')
                    Password                      = $Credential
                    Ensure                        = 'Present'
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    Credential                    = $Credential
                }

                Mock -CommandName Get-MgUser -MockWith {
                    return @{
                        UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                        DisplayName                   = 'John Smith'
                        GivenName                     = 'John'
                        Surname                       = 'Smith'
                        UsageLocation                 = 'US'
                        PasswordPolicies              = 'NONE'
                        CompanyName                   = 'Contoso'
                        AgeGroup                      = 'Adult'
                        EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                        EmployeeId                    = 'E1234567'
                        EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                        EmployeeType                  = 'Employee'
                        OnPremisesExtensionAttributes = @{
                            ExtensionAttribute1 = 'Head Office'
                            ExtensionAttribute2 = 'Cost Center 4100'
                        }
                    }
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        @{
                            id = "MemberOf"
                            body = @{
                                value = @(
                                    [pscustomobject]@{
                                        DisplayName       = 'TestGroup'
                                        Id                = '12345-12345-12345-12345-12345'
                                        MailNickName      = 'TestGroup'
                                        Description       = '<...>'
                                        GroupTypes        = @()
                                    },
                                    [pscustomobject]@{
                                        DisplayName       = 'DynamicGroup'
                                        Id                = '12345-12345-12345-12345-54321'
                                        MailNickName      = 'DynGroup'
                                        Description       = '<...>'
                                        GroupTypes        = @('DynamicMembership')
                                    }
                                )
                            }
                        }

                    )
                }
            }

            It 'Should return present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should NOT remove the user from the group in the Set Method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgGroupMemberDirectoryObjectByRef' -Exactly 0
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'When the user already exists, is a member of a different group than specified' -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    MemberOf                      = 'TestGroup'
                    AdministrativeUnits           = 'Unit One'
                    Password                      = $Credential
                    Ensure                        = 'Present'
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    Credential                    = $Credential
                }

                Mock -CommandName Get-MgUser -MockWith {
                    return @{
                        UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                        DisplayName                   = 'John Smith'
                        GivenName                     = 'John'
                        Surname                       = 'Smith'
                        UsageLocation                 = 'US'
                        PasswordPolicies              = 'NONE'
                        CompanyName                   = 'Contoso'
                        AgeGroup                      = 'Adult'
                        EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                        EmployeeId                    = 'E1234567'
                        EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                        EmployeeType                  = 'Employee'
                        OnPremisesExtensionAttributes = @{
                            ExtensionAttribute1 = 'Head Office'
                            ExtensionAttribute2 = 'Cost Center 4100'
                        }
                    }
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        @{
                            id = "MemberOf"
                            body = @{
                                value = @(
                                    [pscustomobject]@{
                                        DisplayName       = 'DifferentGroup'
                                        Id                = '12345-12345-12345-12345-12345'
                                        MailNickName      = 'DiffGroup'
                                        Description       = '<...>'
                                        GroupTypes        = @()
                                    }
                                )
                            }
                        }
                    )
                }

                Mock -CommandName Get-MgGroup -ParameterFilter { $Filter -eq "DisplayName eq 'TestGroup'" } -MockWith {
                    return @{
                        DisplayName       = 'TestGroup'
                        Id                = '12345-12345-12345-12345-98765'
                        MailNickName      = 'TestGroup'
                        Description       = '<...>'
                        GroupTypes        = @()
                    }
                }

                Mock -CommandName Get-MgGroup -ParameterFilter { $Filter -eq "DisplayName eq 'DifferentGroup'" } -MockWith {
                    return @{
                        DisplayName       = 'DifferentGroup'
                        Id                = '12345-12345-12345-12345-12345'
                        MailNickName      = 'DiffGroup'
                        Description       = '<...>'
                        GroupTypes        = @()
                    }
                }

                Mock -CommandName Get-M365DSCUserIdByPrincipalName -MockWith {
                    return '12345-12345-12345-12345-12345'
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgDirectoryAdministrativeUnit -MockWith {
                    return @{
                        Id          = 'unit-1'
                        DisplayName = 'Unit One'
                    }
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName Invoke-M365DSCGraphRequest -MockWith {
                    return @{
                        value = @(
                            @{
                                '@odata.type' = '#microsoft.graph.administrativeUnit'
                                id            = 'unit-2'
                                displayName   = 'Unit Two'
                            }
                        )
                    }
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName New-MgDirectoryAdministrativeUnitMemberByRef -MockWith {
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName Remove-MgDirectoryAdministrativeUnitMemberDirectoryObjectByRef -MockWith {
                }
            }

            It 'Should return present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should remove the user from existing group-membership and add the user to the group in the testParams' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgGroupMemberDirectoryObjectByRef' -Exactly 1
                Should -Invoke -CommandName 'New-MgGroupMemberByRef' -Exactly 1
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName New-MgDirectoryAdministrativeUnitMemberByRef -Exactly 1
                Should -Invoke -ModuleName M365DSCPrincipalUtil -CommandName Remove-MgDirectoryAdministrativeUnitMemberDirectoryObjectByRef -Exactly 1
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $false
            }
        }

        Context -Name 'When the user already exists but has different custom security attributes' -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    Password                      = $Credential
                    Ensure                        = 'Present'
                    Credential                    = $Credential
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    CustomSecurityAttributes      = @(
                        ([MSFT_AADUserAttributeSet] @{
                            AttributeSetName = 'Engineering'
                            AttributeValues  = @(
                                ([MSFT_AADUserAttributeValue] @{
                                    AttributeName    = 'Project'
                                    StringArrayValue = [string[]]@('Baker', 'Cascade')
                                })
                                ([MSFT_AADUserAttributeValue] @{
                                    AttributeName = 'Datacenter'
                                    StringValue   = 'Portland'
                                })
                            )
                        })
                    )
                    EmployeeOrgData               = ([MSFT_AADUserEmployeeOrgData] @{
                        CostCenter = 'CC-4100'
                        Division   = 'Corporate Services'
                    })
                    AuthorizationInfo             = ([MSFT_AADUserAuthorizationInfo] @{
                        CertificateUserIds = [System.String[]]@('X509:<PN>JohnSmith@contoso.onmicrosoft.com')
                    })
                    Manager                       = 'NewManager@contoso.onmicrosoft.com'
                    Sponsors                      = @('NewSponsor@contoso.onmicrosoft.com', 'Finance Team')
                }

                Mock -CommandName Get-MgUser -MockWith {
                    # Datacenter differs from the desired 'Portland' value, so the user drifts.
                    $user = Get-BaseMgUser
                    $user.customSecurityAttributes = @{
                        Engineering = @{
                            '@odata.type'           = '#Microsoft.DirectoryServices.CustomSecurityAttributeValue'
                            'Project'               = @('Baker', 'Cascade')
                            'Project@odata.type'    = '#Collection(String)'
                            'Datacenter'            = 'Seattle'
                            'Datacenter@odata.type' = '#String'
                        }
                    }
                    $user.EmployeeOrgData = @{
                        costCenter = 'CC-1000'
                        division   = 'Corporate Services'
                    }
                    $user.AuthorizationInfo = @{
                        certificateUserIds = @()
                    }
                    return $user
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        @{
                            id   = 'Manager'
                            body = @{
                                userPrincipalName = 'OldManager@contoso.onmicrosoft.com'
                            }
                        }
                        @{
                            id   = 'Sponsors'
                            body = @{
                                value = @(
                                    @{
                                        userPrincipalName = 'OldSponsor@contoso.onmicrosoft.com'
                                        displayName       = 'Old Sponsor'
                                    }
                                    @{
                                        displayName = 'Finance Team'
                                    }
                                )
                            }
                        }
                    )
                }

                Mock -ModuleName M365DSCPrincipalUtil -CommandName Get-MgUser -MockWith {
                    return @{
                        Id = '12345-12345-12345-12345-12345'
                    }
                }

                Mock -CommandName Get-MgGroup -MockWith {
                    return @{
                        Id = '67890-67890-67890-67890-67890'
                    }
                }

                Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                }

                Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
                    return @{
                        ResourceUrl = 'https://graph.microsoft.com/'
                    }
                }

            }

            It 'Should return present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return the current custom security attributes from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()
                $result.CustomSecurityAttributes.AttributeSetName | Should -Be 'Engineering'
                $result.Manager | Should -Be 'OldManager@contoso.onmicrosoft.com'
                $result.Sponsors | Should -Be @('OldSponsor@contoso.onmicrosoft.com', 'Finance Team')
                $result.EmployeeOrgData.CostCenter | Should -Be 'CC-1000'
                $result.AuthorizationInfo.CertificateUserIds.Count | Should -Be 0
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the attributes in a single request in the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgUser' -Exactly 1 -ParameterFilter {
                    $BodyParameter.customSecurityAttributes.Engineering.Datacenter -eq 'Portland' -and
                    $BodyParameter.customSecurityAttributes.Engineering.Project.Count -eq 2 -and
                    $BodyParameter.employeeOrgData.costCenter -eq 'CC-4100' -and
                    $BodyParameter.authorizationInfo.certificateUserIds -contains 'X509:<PN>JohnSmith@contoso.onmicrosoft.com'
                }
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'PUT' -and $Uri -like '*/manager/$ref'
                }
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'POST' -and $Uri -like '*/sponsors/$ref'
                }
                Should -Invoke -CommandName Invoke-M365DSCGraphRequest -Exactly 1 -ParameterFilter {
                    $Method -eq 'DELETE' -and $Uri -like '*/sponsors/*/$ref'
                }
            }
        }

        Context -Name 'When the user already exists and has matching custom security attributes' -Fixture {
            BeforeAll {
                $testParams = @{
                    UserPrincipalName             = 'JohnSmith@contoso.onmicrosoft.com'
                    DisplayName                   = 'John Smith'
                    GivenName                     = 'John'
                    Surname                       = 'Smith'
                    UsageLocation                 = 'US'
                    Password                      = $Credential
                    Ensure                        = 'Present'
                    Credential                    = $Credential
                    CompanyName                   = 'Contoso'
                    AgeGroup                      = 'Adult'
                    EmployeeHireDate              = '2026-01-01T00:00:00.0000000Z'
                    EmployeeId                    = 'E1234567'
                    EmployeeLeaveDateTime         = '2027-06-30T00:00:00.0000000Z'
                    EmployeeType                  = 'Employee'
                    OnPremisesExtensionAttributes = ([MSFT_AADUserOnPremisesExtensionAttributes] @{
                        ExtensionAttribute1 = 'Head Office'
                        ExtensionAttribute2 = 'Cost Center 4100'
                    })
                    CustomSecurityAttributes      = @(
                        ([MSFT_AADUserAttributeSet] @{
                            AttributeSetName = 'Engineering'
                            AttributeValues  = @(
                                ([MSFT_AADUserAttributeValue] @{
                                    AttributeName = 'Datacenter'
                                    StringValue   = 'Seattle'
                                })
                            )
                        })
                    )
                }

                Mock -CommandName Get-MgUser -MockWith {
                    # Matches the desired state exactly, so no drift is reported.
                    $user = Get-BaseMgUser
                    $user.customSecurityAttributes = @{
                        Engineering = @{
                            '@odata.type'           = '#Microsoft.DirectoryServices.CustomSecurityAttributeValue'
                            'Datacenter'            = 'Seattle'
                            'Datacenter@odata.type' = '#String'
                        }
                    }
                    return $user
                }
            }

            It 'Should return present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADUser' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                Mock -CommandName Get-MgUser -MockWith {
                    return @{
                        Id                = '23456789-1234-1234-1234-123456789012'
                        UserPrincipalName = 'john.smith_fabrikam.com#EXT#@contoso.onmicrosoft.com'
                        DisplayName       = 'John Smith'
                        GivenName         = 'John'
                        Surname           = 'Smith'
                        UsageLocation     = 'US'
                        PasswordPolicies  = 'NONE'
                        Ensure            = 'Present'
                        CompanyName       = 'Contoso'
                        AgeGroup          = 'Adult'
                        EmployeeHireDate  = '2026-01-01T00:00:00.0000000Z'
                        EmployeeId        = 'E1234567'
                        EmployeeLeaveDateTime = '2027-06-30T00:00:00.0000000Z'
                        EmployeeType      = 'Employee'
                        OnPremisesExtensionAttributes = @{
                            ExtensionAttribute1 = 'Head Office'
                            ExtensionAttribute2 = 'Cost Center 4100'
                        }
                        customSecurityAttributes = @{
                            Engineering = @{
                                '@odata.type'           = '#Microsoft.DirectoryServices.CustomSecurityAttributeValue'
                                'Datacenter'            = 'Seattle'
                                'Datacenter@odata.type' = '#String'
                            }
                        }
                    }
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    return @(
                        $Requests | ForEach-Object -Process {
                            $navigationName = ([System.String]$_.id).Substring(([System.String]$_.id).LastIndexOf('|') + 1)
                            if ($navigationName -eq 'License')
                            {
                                @{
                                    id     = $_.id
                                    status = if ($_.url -like '*#*') { 404 } else { 200 }
                                    body   = @{
                                        value = @{
                                            SkuPartNumber = 'ENTERPRISE_PREMIUM'
                                        }
                                    }
                                }
                            }
                            else
                            {
                                @{
                                    id     = $_.id
                                    status = 200
                                    body   = @{
                                        value = @()
                                    }
                                }
                            }
                        }
                    )
                }

                Mock -CommandName Get-MgBetaSubscribedSku -MockWith {
                    return @{
                        SkuPartNumber = 'ENTERPRISE_PREMIUM'
                        SkuID         = '12345-12345-12345-12345-12345'
                    }
                }

                Mock -CommandName Get-MgDirectoryAdministrativeUnit -MockWith {
                    return @{
                        Id          = 'unit-1'
                        DisplayName = 'Unit One'
                    }
                }

                Mock -CommandName Get-MgDirectoryAdministrativeUnitMember -MockWith {
                    return @{
                        Id = '23456789-1234-1234-1234-123456789012'
                    }
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADUser' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }

            It 'Should prefetch the navigation properties in a single batch instead of one per user' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADUser' -MethodName 'Export' -Parameters $testParams
                Should -Invoke -CommandName Invoke-M365DSCGraphBatchRequest -Exactly 1
                $result | Should -Match 'ENTERPRISE_PREMIUM'
                $result | Should -Match 'AdministrativeUnits .*Unit One'
            }

            It 'Should export the user when the administrative units cannot be read' {
                Mock -CommandName Get-MgDirectoryAdministrativeUnit -MockWith {
                    throw 'Insufficient privileges to complete the operation.'
                }
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADUser' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'ENTERPRISE_PREMIUM'
                $result | Should -Not -Match 'AdministrativeUnits'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
