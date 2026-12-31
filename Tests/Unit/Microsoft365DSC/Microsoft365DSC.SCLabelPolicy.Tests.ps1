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
    -DscResource 'SCLabelPolicy' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Import-PSSession -MockWith {
            }

            Mock -CommandName New-PSSession -MockWith {
            }

            Mock -CommandName Remove-LabelPolicy -MockWith {
            }

            Mock -CommandName New-LabelPolicy -MockWith {
                return @{

                }
            }

            Mock -CommandName Set-LabelPolicy -MockWith {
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
        Context -Name "Label Policy doesn't already exist" -Fixture {
            BeforeAll {
                $testParams = @{
                    Name             = 'TestLabelPolicy'
                    Comment          = 'This is a test label policy'
                    Labels           = @('Personal', 'General')
                    AdvancedSettings = @(
                        ([MSFT_SCLabelSetting] @{
                            Key   = 'LabelStatus'
                            Value = 'Enabled'
                        }),
                        ([MSFT_SCLabelSetting] @{
                            Key   = 'DefaultLabelStatus'
                            Value = 'None'
                        })
                    )
                    Credential       = $Credential
                    Ensure           = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return $null
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
            }
        }

        Context -Name 'Label policy already exists' -Fixture {
            BeforeAll {
                $testParams = @{
                    PolicyRBACScopes = @('New York Office')
                    Name             = 'TestLabelPolicy'
                    Comment          = 'This is a test label policy'
                    Labels           = @('Personal', 'General')
                    Credential       = $Credential
                    Ensure           = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        PolicyRBACScopes = [System.Collections.ArrayList]@('11111111-1111-1111-1111-111111111111')
                        Name             = 'TestLabelPolicy'
                        Comment          = 'This is a test label policy'
                        Labels           = @('Personal', 'General')
                        Credential       = $Credential
                        Ensure           = 'Present'
                    }
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should update from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return the name of the administrative unit from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Get()
                $result.PolicyRBACScopes | Should -Be @('New York Office')
            }

            It 'Should pass the id of the administrative unit from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Set-LabelPolicy -Exactly 1 -ParameterFilter {
                    $PolicyRBACScopes -contains '11111111-1111-1111-1111-111111111111'
                }
            }
        }

        Context -Name 'Label policy should not exist' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'TestLabelPolicy'
                    Comment    = 'This is a test label policy'
                    Labels     = @('Personal', 'General')
                    Credential = $Credential
                    Ensure     = 'Absent'
                }
            }

            It 'Should return false from the Test method' {

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name = 'TestLabelPolicy'
                    }
                }
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should delete from the Set method' {
                Mock -CommandName Get-LabelPolicy -MockWith {
                    $null
                }
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
            }

            It 'Should return Absent from the Get method' {
                Mock -CommandName Get-LabelPolicy -MockWith {
                    $null
                }
                ((New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }
        }

        Context -Name 'Label policy locations match desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                         = 'TestLabelPolicy'
                    Comment                      = 'This is a test label policy'
                    Labels                       = @('Personal', 'General')
                    ExchangeLocation             = @('user1@contoso.com')
                    ExchangeLocationException    = @('except1@contoso.com')
                    ModernGroupLocation          = @('group1@contoso.com')
                    ModernGroupLocationException = @('exceptgroup1@contoso.com')
                    Credential                   = $Credential
                    Ensure                       = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name                         = 'TestLabelPolicy'
                        Comment                      = 'This is a test label policy'
                        Labels                       = @('Personal', 'GeneralGroup', 'General')
                        ExchangeLocation             = @(@{ Name = 'user1@contoso.com' }, @{ Name = 'All' })
                        ExchangeLocationException    = @(@{ Name = 'except1@contoso.com' })
                        ModernGroupLocation          = @(@{ Name = 'group1@contoso.com' })
                        ModernGroupLocationException = @(@{ Name = 'exceptgroup1@contoso.com' })
                        PolicyRBACScopes             = @('11111111-1111-1111-1111-111111111111')
                        Ensure                       = 'Present'
                    }
                }

                Mock -CommandName Get-Label -MockWith {
                    return @(
                        @{ Name = 'GeneralGroup'; IsLabelGroup = $true }
                        @{ Name = 'General'; IsLabelGroup = $false }
                    )
                }
            }

            It 'Should return true from the Test method when all four location properties match current state' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'Label policy ExchangeLocation drift detected' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name             = 'TestLabelPolicy'
                    Comment          = 'This is a test label policy'
                    Labels           = @('Personal', 'General')
                    ExchangeLocation = @('new-user@contoso.com')
                    Credential       = $Credential
                    Ensure           = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name             = 'TestLabelPolicy'
                        Comment          = 'This is a test label policy'
                        Labels           = @('Personal', 'General')
                        ExchangeLocation = @(@{ Name = 'old-user@contoso.com' })
                        Ensure           = 'Present'
                    }
                }
            }

            It 'Should return false from the Test method when ExchangeLocation drifts' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call Set-LabelPolicy with synthesized AddExchangeLocation and RemoveExchangeLocation' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Set-LabelPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $AddExchangeLocation -contains 'new-user@contoso.com' -and `
                    $RemoveExchangeLocation -contains 'old-user@contoso.com'
                }
            }
        }

        Context -Name 'Label policy ExchangeLocationException drift detected' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                      = 'TestLabelPolicy'
                    Comment                   = 'This is a test label policy'
                    Labels                    = @('Personal', 'General')
                    ExchangeLocationException = @('new-except@contoso.com')
                    Credential                = $Credential
                    Ensure                    = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name                      = 'TestLabelPolicy'
                        Comment                   = 'This is a test label policy'
                        Labels                    = @('Personal', 'General')
                        ExchangeLocationException = @(@{ Name = 'old-except@contoso.com' })
                        Ensure                    = 'Present'
                    }
                }
            }

            It 'Should return false from the Test method when ExchangeLocationException drifts' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call Set-LabelPolicy with synthesized AddExchangeLocationException and RemoveExchangeLocationException' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Set-LabelPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $AddExchangeLocationException -contains 'new-except@contoso.com' -and `
                    $RemoveExchangeLocationException -contains 'old-except@contoso.com'
                }
            }
        }

        Context -Name 'Label policy ModernGroupLocation drift detected' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                = 'TestLabelPolicy'
                    Comment             = 'This is a test label policy'
                    Labels              = @('Personal', 'General')
                    ModernGroupLocation = @('newgroup@contoso.com')
                    Credential          = $Credential
                    Ensure              = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name                = 'TestLabelPolicy'
                        Comment             = 'This is a test label policy'
                        Labels              = @('Personal', 'General')
                        ModernGroupLocation = @(@{ Name = 'oldgroup@contoso.com' })
                        Ensure              = 'Present'
                    }
                }
            }

            It 'Should return false from the Test method when ModernGroupLocation drifts' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call Set-LabelPolicy with synthesized AddModernGroupLocation and RemoveModernGroupLocation' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Set-LabelPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $AddModernGroupLocation -contains 'newgroup@contoso.com' -and `
                    $RemoveModernGroupLocation -contains 'oldgroup@contoso.com'
                }
            }
        }

        Context -Name 'Label policy ModernGroupLocationException drift detected' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                         = 'TestLabelPolicy'
                    Comment                      = 'This is a test label policy'
                    Labels                       = @('Personal', 'General')
                    ModernGroupLocationException = @('newexceptgroup@contoso.com')
                    Credential                   = $Credential
                    Ensure                       = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name                         = 'TestLabelPolicy'
                        Comment                      = 'This is a test label policy'
                        Labels                       = @('Personal', 'General')
                        ModernGroupLocationException = @(@{ Name = 'oldexceptgroup@contoso.com' })
                        Ensure                       = 'Present'
                    }
                }
            }

            It 'Should return false from the Test method when ModernGroupLocationException drifts' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call Set-LabelPolicy with synthesized AddModernGroupLocationException and RemoveModernGroupLocationException' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Set-LabelPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $AddModernGroupLocationException -contains 'newexceptgroup@contoso.com' -and `
                    $RemoveModernGroupLocationException -contains 'oldexceptgroup@contoso.com'
                }
            }
        }

        Context -Name 'Label policy AddExchangeLocation only - entry already present' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                = 'TestLabelPolicy'
                    Comment             = 'This is a test label policy'
                    Labels              = @('Personal', 'General')
                    AddExchangeLocation = @('user1@contoso.com')
                    Credential          = $Credential
                    Ensure              = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name             = 'TestLabelPolicy'
                        Comment          = 'This is a test label policy'
                        Labels           = @('Personal', 'General')
                        ExchangeLocation = @(@{ Name = 'user1@contoso.com' })
                        Ensure           = 'Present'
                    }
                }
            }

            It 'Should return true when AddExchangeLocation entry is already present in current state' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'Label policy RemoveExchangeLocation only - entry still present' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name                   = 'TestLabelPolicy'
                    Comment                = 'This is a test label policy'
                    Labels                 = @('Personal', 'General')
                    RemoveExchangeLocation = @('user1@contoso.com')
                    Credential             = $Credential
                    Ensure                 = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name             = 'TestLabelPolicy'
                        Comment          = 'This is a test label policy'
                        Labels           = @('Personal', 'General')
                        ExchangeLocation = @(@{ Name = 'user1@contoso.com' })
                        Ensure           = 'Present'
                    }
                }
            }

            It 'Should return false when RemoveExchangeLocation entry still exists in current state' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -Be $false
            }
        }

        Context -Name 'AdvancedSettings defaultlabel resolution uses bulk Get-Label cache' -Fixture {
            BeforeAll {
                $testParams = @{
                    Name       = 'TestLabelPolicy'
                    Credential = $Credential
                    Ensure     = 'Present'
                }

                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name     = 'TestLabelPolicy'
                        Settings = @(
                            '[defaultlabel,00000000-0000-0000-0000-000000000001]',
                            '[siodefaultlabelid,00000000-0000-0000-0000-000000000002]'
                        )
                    }
                }

                Mock -CommandName Get-Label -MockWith {
                    return @(
                        [pscustomobject]@{ ImmutableId = [Guid]'00000000-0000-0000-0000-000000000001'; DisplayName = 'Confidential' },
                        [pscustomobject]@{ ImmutableId = [Guid]'00000000-0000-0000-0000-000000000002'; DisplayName = 'Public' }
                    )
                }
            }

            It 'Should call Get-Label exactly once with no -Identity argument when resolving multiple defaultlabel settings' {
                $null = (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Get().ToHashtable()
                Should -Invoke -CommandName Get-Label -Exactly 1 -Scope It -ParameterFilter {
                    $null -eq $Identity
                }
            }
        }

        Context -Name 'Default labels with a shared display name' -Fixture {
            BeforeAll {
                Mock -CommandName Get-Label -MockWith {
                    return $Script:labels
                }
                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name     = 'TestLabelPolicy'
                        Settings = @("[defaultlabelid,$($Script:defaultLabelId)]")
                    }
                }
            }

            BeforeEach {
                $Script:labels = @(
                    [pscustomobject]@{ ImmutableId = [Guid]'00000000-0000-0000-0000-000000000001'; Name = 'ConfidentialEmployees'; DisplayName = 'All Employees' }
                    [pscustomobject]@{ ImmutableId = [Guid]'00000000-0000-0000-0000-000000000002'; Name = 'HighlyConfidentialEmployees'; DisplayName = 'All Employees' }
                    [pscustomobject]@{ ImmutableId = [Guid]'00000000-0000-0000-0000-000000000003'; Name = 'GeneralLabel'; DisplayName = 'General' }
                    [pscustomobject]@{ ImmutableId = [Guid]'00000000-0000-0000-0000-000000000004'; Name = 'GeneralGroup'; DisplayName = 'General'; IsLabelGroup = $true }
                )
                $Script:defaultLabelId = '00000000-0000-0000-0000-000000000001'
                $testParams = @{
                    Name             = 'TestLabelPolicy'
                    AdvancedSettings = @([MSFT_SCLabelSetting]@{ Key = 'defaultlabelid'; Value = 'ConfidentialEmployees' })
                    Credential       = $Credential
                    Ensure           = 'Present'
                }
            }

            It 'Should export the display name if it is unique, otherwise the name' {
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                Invoke-M365DSCResourceMethod -ResourceName 'SCLabelPolicy' -MethodName 'Export' -Parameters @{ Credential = $Credential } |
                    Should -Match '"ConfidentialEmployees"'

                $Script:defaultLabelId = '00000000-0000-0000-0000-000000000003'
                Invoke-M365DSCResourceMethod -ResourceName 'SCLabelPolicy' -MethodName 'Export' -Parameters @{ Credential = $Credential } |
                    Should -Match '"General"'

                $Script:labels[0].Name = 'General'
                Invoke-M365DSCResourceMethod -ResourceName 'SCLabelPolicy' -MethodName 'Export' -Parameters @{ Credential = $Credential } |
                    Should -Match '"GeneralLabel"'
            }

            It 'Should detect a change between two labels with the same display name' {
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -BeTrue
                $Script:defaultLabelId = '00000000-0000-0000-0000-000000000002'
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -BeFalse
            }

            It 'Should not report a drift if the other label with the same display name is removed' {
                $Script:labels = @($Script:labels[0])
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -BeTrue
            }

            It 'Should not report a drift for the shared display name of the current label' {
                $testParams.AdvancedSettings[0].Value = 'All Employees'
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Test() | Should -BeTrue
            }

            It 'Should apply the label with the name or display name <Value>' -ForEach @(
                @{ Value = 'HighlyConfidentialEmployees'; LabelId = '00000000-0000-0000-0000-000000000002' }
                @{ Value = 'General'; LabelId = '00000000-0000-0000-0000-000000000003' }
                @{ Value = 'None'; LabelId = 'None' }
            ) {
                $testParams.AdvancedSettings[0].Value = $Value
                (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set()
                Should -Invoke -CommandName Set-LabelPolicy -Exactly 1 -Scope It -ParameterFilter {
                    $AdvancedSettings.defaultlabelid -eq $LabelId
                }
            }

            It 'Should not update the policy for the value <Value>' -ForEach @(
                @{ Value = 'All Employees'; Message = 'Found 2 labels*' }
                @{ Value = '00000000-0000-0000-0000-000000000001'; Message = "Label*doesn't exist*" }
            ) {
                $testParams.AdvancedSettings[0].Value = $Value
                { (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property $testParams).Set() } | Should -Throw $Message
                Should -Invoke -CommandName Set-LabelPolicy -Exactly 0 -Scope It
            }
        }

        Context -Name 'AdvancedSettings comparison' -Fixture {
            BeforeAll {
                $compareRules = (New-M365DSCResourceInstance -ResourceName 'SCLabelPolicy' -Property @{
                        Name       = 'TestLabelPolicy'
                        Credential = $Credential
                    }).GetCompareParameters().CompareRules
            }

            It 'Should compare array valued advanced settings as sets' {
                $desired = @(@{ Key = 'attachmentaction'; Value = @('a', 'b') })
                (& $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules -DesiredValues @{ AdvancedSettings = $desired } -CurrentValues @{ AdvancedSettings = @(@{ Key = 'AttachmentAction'; Value = @('b', 'a') }) }).ValuesToCheck.ContainsKey('AdvancedSettings') | Should -BeFalse
                (& $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules -DesiredValues @{ AdvancedSettings = $desired } -CurrentValues @{ AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = @('a') }) }).ValuesToCheck.AdvancedSettings.Drift | Should -Be 'desired'
                (& $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules -DesiredValues @{ AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = [System.String[]] @('a') }) } -CurrentValues @{ AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = 'a' }) }).ValuesToCheck.ContainsKey('AdvancedSettings') | Should -BeFalse
                (& $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules -DesiredValues @{ AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = 'a' }) } -CurrentValues @{ AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = @('a', 'b') }) }).ValuesToCheck.AdvancedSettings.Drift | Should -Be 'desired'
            }

            It 'Should ignore desired settings the current side does not have' {
                (& $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules -DesiredValues @{ AdvancedSettings = @(@{ Key = 'missing'; Value = 'x' }) } -CurrentValues @{ AdvancedSettings = @() }).ValuesToCheck.ContainsKey('AdvancedSettings') | Should -BeFalse
                (& $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules -DesiredValues @{ AdvancedSettings = @(@{ Key = 'missing'; Value = 'x' }) } -CurrentValues @{ }).ValuesToCheck.ContainsKey('AdvancedSettings') | Should -BeFalse
            }

            It 'Should report drift in a compare only when array valued advanced settings differ' {
                Compare-M365DSCResourceState -ResourceName 'SCLabelPolicy' -DesiredValues @{ Name = 'TestLabelPolicy'; AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = @('a', 'b') }) } `
                    -CurrentValues @{ Name = 'TestLabelPolicy'; AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = @('a') }) } `
                    -CompareRules $compareRules | Should -BeFalse
                Compare-M365DSCResourceState -ResourceName 'SCLabelPolicy' -DesiredValues @{ Name = 'TestLabelPolicy'; AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = @('a', 'b') }) } `
                    -CurrentValues @{ Name = 'TestLabelPolicy'; AdvancedSettings = @(@{ Key = 'attachmentaction'; Value = @('b', 'a') }) } `
                    -CompareRules $compareRules | Should -BeTrue
            }

            It 'Should compare locations with the added and removed ones applied to the current ones' {
                $result = & $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules `
                    -DesiredValues @{ AddExchangeLocation = @('c'); RemoveExchangeLocation = @('a') } `
                    -CurrentValues @{ ExchangeLocation = @('a', 'b', '') }
                $result.Desired.ExchangeLocation | Should -Be @('b', 'c')
                $result.Current.ExchangeLocation | Should -Be @('a', 'b')

                $result = & $Global:DscHelper.InvokeCompareRules -CompareRules $compareRules `
                    -DesiredValues @{ Labels = @('a') } -CurrentValues @{ Labels = @('a', 'b') }
                $result.Desired.Labels | Should -Be @('a')
                $result.Current.Labels | Should -Be @('a', 'b')
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }
                Mock -CommandName Get-LabelPolicy -MockWith {
                    return @{
                        Name     = 'TestPolicy'
                        Settings = '{"Key": "LabelStatus",
                                            "Value": "Enabled"}'
                    }
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SCLabelPolicy' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
