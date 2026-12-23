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
    -DscResource "TeamsMessagingConfiguration" -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            }

            Mock -CommandName Reset-MSCloudLoginConnectionProfileContext -MockWith {
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName Set-CsTeamsMessagingConfiguration -MockWith {
            }

            Mock -CommandName Get-CsTeamsMessagingConfiguration -MockWith {
                return @{
                    EnableVideoMessageCaptions        = $true
                    EnableInOrganizationChatControl   = $true
                    CustomEmojis                      = $true
                    Storyline                         = "Enabled"
                    ContentBasedPhishingCheck         = "Disabled"
                    MessagingNotes                    = "Enabled"
                    ReportIncorrectSecurityDetections = "Disabled"
                    FileTypeBlockList                 = @('exe', 'js')
                    FileTypeCheck                     = "Disabled"
                    FileTypeCustomizationSetting      = "CustomBlockList"
                    Identity                          = "Global"
                    UrlReputationCheck                = "Disabled"
                    Communities                       = "Enabled"
                }
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return "Credentials"
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstance = $null
            $Script:ExportMode = $false
        }

        Context -Name "The TeamsMessagingConfiguration Exists and Values are already in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    EnableVideoMessageCaptions        = $true
                    EnableInOrganizationChatControl   = $true
                    CustomEmojis                      = $true
                    Storyline                         = "Enabled"
                    ContentBasedPhishingCheck         = "Disabled"
                    MessagingNotes                    = "Enabled"
                    ReportIncorrectSecurityDetections = "Disabled"
                    FileTypeBlockList                 = @('exe', 'js')
                    FileTypeCheck                     = "Disabled"
                    FileTypeCustomizationSetting      = "CustomBlockList"
                    UrlReputationCheck                = "Disabled"
                    Communities                       = "Enabled"
                    IsSingleInstance = 'Yes'
                    Credential = $Credential;
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsMessagingConfiguration' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name "The TeamsMessagingConfiguration exists and values are NOT in the desired state" -Fixture {
            BeforeAll {
                $testParams = @{
                    EnableVideoMessageCaptions        = $false # Drift
                    EnableInOrganizationChatControl   = $true
                    CustomEmojis                      = $true
                    Storyline                         = "Enabled"
                    ContentBasedPhishingCheck         = "Disabled"
                    MessagingNotes                    = "Enabled"
                    ReportIncorrectSecurityDetections = "Disabled"
                    FileTypeBlockList                 = @('exe', 'js')
                    FileTypeCheck                     = "Disabled"
                    FileTypeCustomizationSetting      = "CustomBlockList"
                    UrlReputationCheck                = "Disabled"
                    Communities                       = "Enabled"
                    IsSingleInstance = 'Yes'
                    Credential = $Credential;
                }
            }

            It 'Should return Values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsMessagingConfiguration' -Property $testParams).Get().ToHashtable()).IsSingleInstance | Should -Be 'Yes'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsMessagingConfiguration' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsMessagingConfiguration' -Property $testParams).Set()
                Should -Invoke -CommandName Set-CsTeamsMessagingConfiguration -Exactly 1
            }
        }

        Context -Name "The TeamsMessagingConfiguration uses the Microsoft recommended block list and FileTypeBlockList is ignored" -Fixture {
            BeforeAll {
                Mock -CommandName Get-CsTeamsMessagingConfiguration -MockWith {
                    return @{
                        FileTypeBlockList            = @('ace', 'ani', 'apk')
                        FileTypeCheck                = "Enabled"
                        FileTypeCustomizationSetting = "MicrosoftRecommendedBlockList"
                        Identity                     = "Global"
                    }
                }

                $testParams = @{
                    FileTypeBlockList            = @('exe', 'js')
                    FileTypeCheck                = "Enabled"
                    FileTypeCustomizationSetting = "MicrosoftRecommendedBlockList"
                    IsSingleInstance             = 'Yes'
                    Credential                   = $Credential
                }
            }

            It 'Should not return the Microsoft recommended block list from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'TeamsMessagingConfiguration' -Property $testParams).Get().ToHashtable()).FileTypeBlockList | Should -BeNullOrEmpty
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'TeamsMessagingConfiguration' -Property $testParams).Test() | Should -Be $true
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'TeamsMessagingConfiguration' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
