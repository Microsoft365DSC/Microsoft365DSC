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
    -DscResource 'EXOPlace' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Set-Place -MockWith {
            }

            Mock -CommandName New-Mailbox -MockWith {
                return @{
                    PrimarySmtpAddress = 'MyRoom@contoso.com'
                }
            }

            Mock -CommandName Remove-Mailbox -MockWith {
            }

            Mock -CommandName Get-Place -MockWith {
                return @{
                    AudioDeviceName        = "MyAudioDevice";
                    Capacity               = 10;
                    City                   = "";
                    DisplayDeviceName      = "DisplayDeviceName";
                    Identity               = "MyRoom@$contoso.com";
                    IsWheelChairAccessible = $True;
                    MTREnabled             = $False;
                    Phone                  = "555-555-5555";
                    Tags                   = @("Tag1", "Tag2");
                    VideoDeviceName        = "VideoDevice";
                }
            }

            Mock -CommandName Write-Warning -MockWith {
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'Instance is already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AudioDeviceName        = "MyAudioDevice";
                    Capacity               = 10;
                    City                   = "";
                    Credential             = $Credential;
                    DisplayDeviceName      = "DisplayDeviceName";
                    Ensure                 = "Present";
                    Identity               = "MyRoom@$contoso.com";
                    IsWheelChairAccessible = $True;
                    MTREnabled             = $False;
                    ParentType             = "Floor";
                    Phone                  = "555-555-5555";
                    Tags                   = @("Tag1", "Tag2");
                    VideoDeviceName        = "VideoDevice";
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Test() | Should -Be $true

                Mock -CommandName Get-Place -ParameterFilter { $Identity -like 'Building_*' } -MockWith {
                    return $null
                }
                Mock -CommandName Get-Place -ParameterFilter { $ResultSize -eq 'Unlimited' } -MockWith {
                    return @{
                        DisplayName = 'Building 1'
                        Identity    = 'Building_1'
                    }
                }
                foreach ($building in @(@{ Identity = 'Building_1' }, @{ Identity = 'Building_2'; DisplayName = 'Building 1' }))
                {
                    (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property ($building + @{ Ensure = 'Present'; Credential = $Credential })).Test() | Should -Be $true
                }
            }

            It 'Should not update anything in the Set Method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
        }

        Context -Name 'Instance is NOT already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    AudioDeviceName        = "MyAudioDevice";
                    Capacity               = 15; # Drift
                    City                   = "";
                    Credential             = $Credential;
                    DisplayDeviceName      = "DisplayDeviceName";
                    Ensure                 = "Present";
                    Identity               = "MyRoom@$contoso.com";
                    IsWheelChairAccessible = $True;
                    MTREnabled             = $False;
                    ParentId               = "13897665-1010-4a41-bd9a-5a410019725a";
                    ParentType             = "Floor";
                    Phone                  = "555-555-5555";
                    Tags                   = @("Tag1", "Tag2");
                    VideoDeviceName        = "VideoDevice";
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should not update anything in the Set Method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Set()
                Should -Invoke -CommandName Set-Place -Exactly 1
                Should -Invoke -CommandName New-Mailbox -Exactly 0
                Should -Invoke -CommandName Write-Warning -Exactly 1 -ParameterFilter { $Message -like '*is deprecated*' }
            }
        }

        Context -Name 'Instance does not exist but should' -Fixture {
            BeforeAll {
                $testParams = @{
                    AudioDeviceName        = "MyAudioDevice";
                    Capacity               = 10;
                    City                   = "";
                    Credential             = $Credential;
                    DisplayDeviceName      = "DisplayDeviceName";
                    DisplayName            = "Conference Room 1";
                    Ensure                 = "Present";
                    Identity               = "MyRoom@contoso.com";
                    IsWheelChairAccessible = $True;
                    MTREnabled             = $False;
                    Phone                  = "555-555-5555";
                    Tags                   = @("Tag1", "Tag2");
                    VideoDeviceName        = "VideoDevice";
                }

                Mock -CommandName Get-Place -MockWith {
                    return $null
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should create the room mailbox and apply place properties from the Set method' {
                Mock -CommandName Start-Sleep -ModuleName 'M365DSCErrorHandler' -MockWith {
                }
                $Script:setPlaceCalls = 0
                Mock -CommandName Set-Place -MockWith {
                    $Script:setPlaceCalls++
                    if ($Script:setPlaceCalls -eq 1)
                    {
                        throw 'PlaceNotFoundInDirectory'
                    }
                }

                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Set()
                Should -Invoke -CommandName New-Mailbox -Exactly 1 -ParameterFilter {
                    $Room -eq $true -and $Name -eq 'Conference Room 1' -and $PrimarySmtpAddress -eq 'MyRoom@contoso.com'
                }
                Should -Invoke -CommandName Set-Place -Exactly 2 -ParameterFilter {
                    $Identity -eq 'MyRoom@contoso.com'
                }
            }
        }

        Context -Name 'Instance exists but should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    Credential = $Credential;
                    Ensure     = "Absent";
                    Identity   = "MyRoom@$contoso.com";
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the room mailbox from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-Mailbox -Exactly 1 -ParameterFilter {
                    $Identity -eq "MyRoom@$contoso.com" -and $Confirm -eq $false
                }
                Should -Invoke -CommandName Set-Place -Exactly 0
            }
        }

        Context -Name 'Instance matched by DisplayName fallback should be removed using resolved Identity' -Fixture {
            BeforeAll {
                $testParams = @{
                    Credential  = $Credential;
                    DisplayName = "Conference Room 1";
                    Ensure      = "Absent";
                    Identity    = "old-tenant-room@old.contoso.com";
                }

                Mock -CommandName Get-Place -ParameterFilter { $Identity -eq "old-tenant-room@old.contoso.com" } -MockWith {
                    return $null
                }

                Mock -CommandName Get-Place -ParameterFilter { $ResultSize -eq 'Unlimited' } -MockWith {
                    return @(
                        @{
                            DisplayName = "Conference Room 1";
                            Identity    = "new-tenant-room@new.contoso.com";
                        }
                    )
                }

                Mock -CommandName Get-Place -ParameterFilter { $Identity -eq "new-tenant-room@new.contoso.com" } -MockWith {
                    return @{
                        DisplayName = "Conference Room 1";
                        Identity    = "new-tenant-room@new.contoso.com";
                    }
                }
            }

            It 'Should remove the room mailbox using the resolved Identity from Get()' {
                (New-M365DSCResourceInstance -ResourceName 'EXOPlace' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-Mailbox -Exactly 1 -ParameterFilter {
                    $Identity -eq "new-tenant-room@new.contoso.com" -and $Confirm -eq $false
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
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'EXOPlace' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
