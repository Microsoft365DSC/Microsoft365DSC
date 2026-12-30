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

            Mock -CommandName Set-InsiderRiskEntityList -MockWith {
            }

            Mock -CommandName New-InsiderRiskEntityList -MockWith {
            }

            Mock -CommandName Remove-InsiderRiskEntityList -MockWith {
            }

            Mock -CommandName Get-DlpSensitiveInformationType -MockWith {
                return @{
                    Id   = '50842eb7-edc8-4019-85dd-5a5c1f2bb085'
                    Name = 'Credit Card Number'
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }
        # Test contexts
        Context -Name "The instance should exist but it DOES NOT" -Fixture {
            BeforeAll {
                $testParams = @{
                    Description = "Test Description";
                    DisplayName = "TestFileTypeList";
                    Ensure      = "Present";
                    FileTypes   = @(".exe",".cmd",".bat");
                    ListType    = "CustomFileTypeLists";
                    Name        = "TestName";
                    Credential  = $Credential;
                }

                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    return $null
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create a new instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Set()
                Should -Invoke -CommandName New-InsiderRiskEntityList -Exactly 1
            }
        }

        Context -Name "The instance exists but it SHOULD NOT" -Fixture {
            BeforeAll {
                $testParams = @{
                    Description = "Test Description";
                    DisplayName = "TestFileTypeList";
                    Ensure      = "Absent";
                    FileTypes   = @(".exe",".cmd",".bat");
                    ListType    = "CustomFileTypeLists";
                    Name        = "TestName";
                    Credential  = $Credential;
                }

                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    return @{
                        ListType   = 'CustomFileTypeLists'
                        Name        = 'TestName';
                        DisplayName = "TestFileTypeList";
                        Description = "Test Description";
                        Entities = @(
                            '{"Ext":".exe"}',
                            '{"Ext":".cmd"}',
                            '{"Ext":".bat"}'
                        )
                    }
                }
            }
            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }
            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-InsiderRiskEntityList -Exactly 1
            }
        }

        Context -Name "The instance exists and values are already in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    Description = "Test Description";
                    DisplayName = "TestFileTypeList";
                    Ensure      = "Present";
                    FileTypes   = @(".exe",".cmd",".bat");
                    ListType    = "CustomFileTypeLists";
                    Name        = "TestName";
                    Credential  = $Credential;
                }

                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    return @{
                        ListType   = 'CustomFileTypeLists'
                        Name        = 'TestName';
                        DisplayName = "TestFileTypeList";
                        Description = "Test Description";
                        Entities = @(
                            '{"Ext":".exe"}',
                            '{"Ext":".cmd"}',
                            '{"Ext":".bat"}'
                        )
                    }
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name "The instance exists and values are NOT in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    Description = "Test Description";
                    DisplayName = "TestFileTypeList";
                    Ensure      = "Present";
                    FileTypes   = @(".exe",".cmd",".bat");
                    ListType    = "CustomFileTypeLists";
                    Name        = "TestName";
                    Credential  = $Credential;
                }

                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    return @{
                        ListType   = 'CustomFileTypeLists'
                        Name        = 'TestName';
                        DisplayName = "TestFileTypeList";
                        Description = "Test Description";
                        Entities = @(
                            '{"Ext":".exe"}',
                            '{"Ext":".txt"}', #drift
                            '{"Ext":".bat"}'
                        )
                    }
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams).Set()
                Should -Invoke -CommandName Set-InsiderRiskEntityList -Exactly 1

                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    return @{
                        ListType = 'SensitiveTypeLists'
                        Name     = $Identity
                        Entities = @('{"Guid":"11111111-1111-1111-1111-111111111111"}')
                    }
                }
                $testParams.Remove('FileTypes')
                $testParams.Name = 'IrmDsbldSysExSensitiveTypes'
                $testParams.ListType = 'SensitiveTypeLists'
                $testParams.SensitiveInformationTypes = @('Credit Card Number')
                $instance = New-M365DSCResourceInstance -ResourceName 'SCInsiderRiskEntityList' -Property $testParams
                $instance.Get().SensitiveInformationTypes | Should -Be 'Credit Card Number'
                $instance.Set()
                Should -Invoke -CommandName Set-InsiderRiskEntityList -Exactly 1 -ParameterFilter {
                    $AddEntities -eq '{"Guid":"50842eb7-edc8-4019-85dd-5a5c1f2bb085"}' -and $RemoveEntities -eq '{"Guid":"11111111-1111-1111-1111-111111111111"}'
                }
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential  = $Credential;
                }

                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    return @{
                        ListType   = 'CustomFileTypeLists'
                        Name        = 'TestName';
                        DisplayName = "TestFileTypeList";
                        Description = "Test Description";
                        Entities = @(
                            '{"Ext":".exe"}',
                            '{"Ext":".cmd"}',
                            '{"Ext":".bat"}'
                        )
                    }
                }
            }
            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SCInsiderRiskEntityList' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }

            It 'Should only read lists with entities again in the Export method' {
                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    if ($Type -eq 'CustomFileTypeLists')
                    {
                        return @{
                            ListType      = 'CustomFileTypeLists'
                            Name          = 'EmptyList'
                            EntitiesCount = 0
                        }
                    }
                    if ($Type -eq 'GlobalExclusionSGMapping')
                    {
                        return @{
                            ListType      = 'GlobalExclusionSGMapping'
                            Name          = 'IrmXSGFiletypes'
                            EntitiesCount = 1
                        }
                    }
                    if ($Identity -eq 'IrmXSGFiletypes')
                    {
                        return @{
                            ListType      = 'GlobalExclusionSGMapping'
                            Name          = 'IrmXSGFiletypes'
                            EntitiesCount = 1
                            Entities      = @('{"GroupId":"EmptyList"}')
                        }
                    }
                }

                $result = Invoke-M365DSCResourceMethod -ResourceName 'SCInsiderRiskEntityList' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'ExcludedFileTypeGroups\s+= @\("EmptyList"\)'
                Should -Invoke -CommandName Get-InsiderRiskEntityList -Exactly 1 -ParameterFilter { $null -ne $Identity }
            }

            It 'Should export the other lists when one list cannot be read' {
                Mock -CommandName Get-InsiderRiskEntityList -MockWith {
                    if ($Type -eq 'CustomFileTypeLists')
                    {
                        return @(
                            @{
                                ListType      = 'CustomFileTypeLists'
                                Name          = 'FailingList'
                                EntitiesCount = 1
                            }
                            @{
                                ListType      = 'CustomFileTypeLists'
                                Name          = 'EmptyList'
                                EntitiesCount = 0
                            }
                        )
                    }
                    if ($Identity -eq 'FailingList')
                    {
                        throw 'A server side error has occurred.'
                    }
                }

                $Global:M365DSCExportInstanceErrors = [System.Collections.ArrayList]::new()
                try
                {
                    $result = Invoke-M365DSCResourceMethod -ResourceName 'SCInsiderRiskEntityList' -MethodName 'Export' -Parameters $testParams
                    $result | Should -Match 'EmptyList'
                    $result | Should -Not -Match 'FailingList'
                    $Global:M365DSCExportInstanceErrors.InstanceName | Should -Be 'FailingList'
                }
                finally
                {
                    $Global:M365DSCExportInstanceErrors = $null
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
