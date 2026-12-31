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
    -DscResource 'O365BrowserSiteList' -GenericStubModule $GenericStubPath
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

            Mock -CommandName New-MgBetaAdminEdgeInternetExplorerModeSiteList -MockWith {
                return @{
                    Id = 'list-1'
                }
            }

            Mock -CommandName Update-MgBetaAdminEdgeInternetExplorerModeSiteList -MockWith {
            }

            Mock -CommandName Remove-MgBetaAdminEdgeInternetExplorerModeSiteList -MockWith {
            }

            Mock -CommandName Publish-MgBetaAdminEdgeInternetExplorerModeSiteList -MockWith {
            }

            Mock -CommandName New-MgBetaAdminEdgeInternetExplorerModeSiteListSite -MockWith {
            }

            Mock -CommandName Update-MgBetaAdminEdgeInternetExplorerModeSiteListSite -MockWith {
            }

            Mock -CommandName Remove-MgBetaAdminEdgeInternetExplorerModeSiteListSite -MockWith {
            }

            Mock -CommandName New-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -MockWith {
            }

            Mock -CommandName Update-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -MockWith {
            }

            Mock -CommandName Remove-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -MockWith {
            }

            Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteList -MockWith {
                return @{
                    Id          = 'list-1'
                    DisplayName = 'FakeStringValue'
                    Description = 'FakeStringValue'
                    Status      = 'published'
                    Revision    = '3.1'
                }
            }

            Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteListSite -MockWith {
                return @(
                    @{
                        webUrl            = 'intranet.contoso.com'
                        allowRedirect     = $true
                        comment           = 'Intranet'
                        compatibilityMode = 'internetExplorer11'
                        mergeType         = 'noMerge'
                        targetEnvironment = 'internetExplorerMode'
                        id                = 'site-1'
                        status            = 'published'
                    }
                )
            }

            Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -MockWith {
                return @(
                    @{
                        displayName       = 'SessionCookie'
                        hostOrDomain      = '.contoso.com'
                        path              = '/'
                        hostOnly          = $false
                        comment           = 'Sign-in'
                        sourceEnvironment = 'both'
                        id                = 'cookie-1'
                        status            = 'published'
                    }
                )
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -ModuleName '_Shared' -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "O365BrowserSiteList 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName   = 'FakeStringValue'
                    Description   = 'FakeStringValue'
                    Status        = 'published'
                    Sites         = @(
                        @{
                            WebUrl            = 'intranet.contoso.com'
                            AllowRedirect     = $true
                            Comment           = 'Intranet'
                            CompatibilityMode = 'internetExplorer11'
                            MergeType         = 'noMerge'
                            TargetEnvironment = 'internetExplorerMode'
                        }
                    )
                    SharedCookies = @(
                        @{
                            DisplayName       = 'SessionCookie'
                            HostOrDomain      = 'contoso.com'
                            Path              = '/'
                            HostOnly          = $false
                            Comment           = 'Sign-in'
                            SourceEnvironment = 'both'
                        }
                    )
                    Ensure        = 'Present'
                    Credential    = $Credential
                }

                Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteList -MockWith {
                    return $null
                }

                Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteList -ParameterFilter { $BrowserSiteListId -eq 'list-1' } -MockWith {
                    return @{
                        Id     = 'list-1'
                        Status = 'draft'
                    }
                }

                Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteListSite -MockWith {
                }

                Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -MockWith {
                }
            }

            It 'Should return Absent from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Get().Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create and publish the site list from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgBetaAdminEdgeInternetExplorerModeSiteList' -Exactly 1
                Should -Invoke -CommandName 'New-MgBetaAdminEdgeInternetExplorerModeSiteListSite' -Exactly 1 -ParameterFilter {
                    $BrowserSiteListId -eq 'list-1' -and $BodyParameter.webUrl -eq 'intranet.contoso.com'
                }
                Should -Invoke -CommandName 'New-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie' -Exactly 1
                Should -Invoke -CommandName 'Publish-MgBetaAdminEdgeInternetExplorerModeSiteList' -Exactly 1 -ParameterFilter {
                    $BodyParameter.revision -eq '1.0'
                }
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'FakeStringValue'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Get().Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgBetaAdminEdgeInternetExplorerModeSiteList' -Exactly 1
                Should -Invoke -CommandName 'Publish-MgBetaAdminEdgeInternetExplorerModeSiteList' -Exactly 0
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName   = 'FakeStringValue'
                    Description   = 'FakeStringValue'
                    Status        = 'published'
                    Sites         = @(
                        @{
                            WebUrl            = 'intranet.contoso.com'
                            AllowRedirect     = $true
                            Comment           = 'Intranet'
                            CompatibilityMode = 'internetExplorer11'
                            MergeType         = 'noMerge'
                            TargetEnvironment = 'internetExplorerMode'
                        }
                    )
                    SharedCookies = @(
                        @{
                            DisplayName       = 'SessionCookie'
                            HostOrDomain      = 'contoso.com'
                            Path              = '/'
                            HostOnly          = $false
                            Comment           = 'Sign-in'
                            SourceEnvironment = 'both'
                        }
                    )
                    Ensure        = 'Present'
                    Credential    = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.Status | Should -Be 'published'
                $result.Sites[0].WebUrl | Should -Be 'intranet.contoso.com'
                $result.SharedCookies[0].HostOrDomain | Should -Be 'contoso.com'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Test() | Should -Be $true
            }

            It 'Should not update a site or shared cookie with only the mandatory properties' {
                $testParams.Sites = @(@{ WebUrl = 'intranet.contoso.com' })
                $testParams.SharedCookies = @(@{ DisplayName = 'SessionCookie'; HostOrDomain = 'contoso.com'; Path = '/' })
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaAdminEdgeInternetExplorerModeSiteListSite' -Exactly 0
                Should -Invoke -CommandName 'Update-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie' -Exactly 0
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName   = 'FakeStringValue'
                    Description   = 'FakeStringValueDrift' # Updated property
                    Status        = 'published'
                    Sites         = @(
                        @{
                            WebUrl            = 'intranet.contoso.com'
                            AllowRedirect     = $true
                            Comment           = 'Intranet'
                            CompatibilityMode = 'internetExplorer8' # Updated property
                            MergeType         = 'noMerge'
                            TargetEnvironment = 'internetExplorerMode'
                        }
                    )
                    SharedCookies = @(
                        @{
                            DisplayName       = 'SessionCookie'
                            HostOrDomain      = 'contoso.com'
                            Path              = '/app' # Updated property
                            HostOnly          = $false
                            Comment           = 'Sign-in'
                            SourceEnvironment = 'both'
                        }
                    )
                    Ensure        = 'Present'
                    Credential    = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the site list and publish the next revision from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaAdminEdgeInternetExplorerModeSiteList' -Exactly 1
                Should -Invoke -CommandName 'Update-MgBetaAdminEdgeInternetExplorerModeSiteListSite' -Exactly 1 -ParameterFilter {
                    $BrowserSiteId -eq 'site-1' -and $BodyParameter.compatibilityMode -eq 'internetExplorer8'
                }
                Should -Invoke -CommandName 'New-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie' -Exactly 1
                Should -Invoke -CommandName 'Remove-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie' -Exactly 1 -ParameterFilter { $BrowserSharedCookieId -eq 'cookie-1' }
                Should -Invoke -CommandName 'Publish-MgBetaAdminEdgeInternetExplorerModeSiteList' -Exactly 1 -ParameterFilter {
                    $BodyParameter.revision -eq '4.0'
                }
            }

            It 'Should keep the changes pending when Status is not specified' {
                $testParams.Remove('Status')
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaAdminEdgeInternetExplorerModeSiteListSite' -Exactly 1
                Should -Invoke -CommandName 'Publish-MgBetaAdminEdgeInternetExplorerModeSiteList' -Exactly 0
            }
        }

        Context -Name 'A removed site is not published yet' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName   = 'FakeStringValue'
                    Description   = 'FakeStringValue'
                    Status        = 'published'
                    Sites         = @(
                        @{
                            WebUrl            = 'intranet.contoso.com'
                            AllowRedirect     = $true
                            Comment           = 'Intranet'
                            CompatibilityMode = 'internetExplorer11'
                            MergeType         = 'noMerge'
                            TargetEnvironment = 'internetExplorerMode'
                        }
                    )
                    SharedCookies = @(
                        @{
                            DisplayName       = 'SessionCookie'
                            HostOrDomain      = 'contoso.com'
                            Path              = '/'
                            HostOnly          = $false
                            Comment           = 'Sign-in'
                            SourceEnvironment = 'both'
                        }
                    )
                    Ensure        = 'Present'
                    Credential    = $Credential
                }

                Mock -CommandName Get-MgBetaAdminEdgeInternetExplorerModeSiteListSite -MockWith {
                    return @(
                        @{
                            id     = 'site-1'
                            webUrl = 'intranet.contoso.com'
                            status = 'pendingDelete'
                        }
                    )
                }
            }

            It 'Should return neither the site nor the status from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Get()
                $result.Sites | Should -BeNullOrEmpty
                $result.Status | Should -BeNullOrEmpty
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should restore the site from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'O365BrowserSiteList' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaAdminEdgeInternetExplorerModeSiteListSite' -Exactly 1 -ParameterFilter { $BrowserSiteId -eq 'site-1' }
                Should -Invoke -CommandName 'New-MgBetaAdminEdgeInternetExplorerModeSiteListSite' -Exactly 0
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'O365BrowserSiteList' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgBetaAdminEdgeInternetExplorerModeSiteList'
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
