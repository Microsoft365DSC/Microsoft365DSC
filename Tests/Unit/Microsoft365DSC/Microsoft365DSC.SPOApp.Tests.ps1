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
    -DscResource 'SPOApp' -GenericStubModule $GenericStubPath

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

            Mock -CommandName Get-PnPTenantAppCatalogUrl -MockWith {
                return 'https://contoso-admin.sharepoint.com'
            }

            Mock -CommandName Invoke-PnPSPRestMethod -MockWith {
                return @{
                    StoreAssetId = ''
                }
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name "When the app doesn't already exist in the catalog" -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity   = 'MyTestApp'
                    Path       = 'C:\Test\MyTestApp.sppkg'
                    Credential = $Credential
                    Ensure     = 'Present'
                }

                Mock -CommandName Get-PnPApp -MockWith {
                    return $null
                }

                Mock -CommandName Add-PnPApp -MockWith {
                }
            }

            It 'Should return absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should add the App in the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Set()
            }
        }

        Context -Name "When the app from the SharePoint Store doesn't already exist in the catalog" -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity     = 'MyStoreApp'
                    Path         = ''
                    StoreAssetId = 'WA200001111'
                    Credential   = $Credential
                    Ensure       = 'Present'
                }

                Mock -CommandName Get-PnPApp -MockWith {
                    return $null
                }

                Mock -CommandName Add-PnPApp -MockWith {
                }
            }

            It 'Should install the app from the SharePoint Store in the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-PnPSPRestMethod -Exactly 1 -ParameterFilter {
                    $Method -eq 'Post' -and $Url -like "https://contoso-admin.sharepoint.com/_api/web/tenantappcatalog/AddAndDeployStoreAppById(storeAssetId='WA200001111',*"
                }
                Should -Invoke -CommandName Add-PnPApp -Exactly 0
            }

            It 'Should throw in the Set method without StoreAssetId and Path' {
                $testParams.Remove('StoreAssetId')
                { (New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*Specify Path*'
            }
        }

        Context -Name 'The app already exists and it should' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity     = 'MyTestApp'
                    Path         = 'C:\Test\MyTestApp.sppkg'
                    StoreAssetId = 'WA200001111'
                    Credential   = $Credential
                    Ensure       = 'Present'
                }

                Mock -CommandName Invoke-PnPSPRestMethod -MockWith {
                    return @{
                        StoreAssetId = 'WA200001111'
                    }
                }

                Mock -CommandName Get-PnPApp -MockWith {
                    return @{
                        Title    = 'MyTestApp'
                        Deployed = $true
                    }
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The app already exists and it should not' -Fixture {
            BeforeAll {
                $testParams = @{
                    Identity   = 'MyTestApp'
                    Path       = 'C:\Test\MyTestApp.sppkg'
                    Credential = $Credential
                    Ensure     = 'Absent'
                }

                Mock -CommandName Get-PnPApp -MockWith {
                    return @{
                        Identity = 'MyTestApp'
                        Deployed = $true
                    }
                }

                Mock -CommandName Remove-PnPApp -MockWith {
                }
            }

            It 'Should remove the app from the set method' {
                (New-M365DSCResourceInstance -ResourceName 'SPOApp' -Property $testParams).Set()
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }

                Mock -CommandName Get-PnPTenantAppCatalogUrl -MockWith {
                    return 'https://contoso-admin.sharepoint.com'
                }

                Mock -Command Get-AllSPOPackages -MockWith {
                    return @(@{
                            Name  = 'TestPkg.sppkg'
                            Site  = 'https://contoso.sharepoint.com/sites/apps'
                            Title = 'Test Pkg'
                        },
                        @{
                            Name  = 'TestApp.app'
                            Site  = 'https://contoso.sharepoint.com/sites/apps'
                            Title = 'Test App'
                        },
                        @{
                            Name       = $null
                            Site       = 'https://contoso.sharepoint.com/sites/apps'
                            Title      = 'Store App'
                            IsStoreApp = $true
                        }
                    )
                }

                Mock -CommandName Get-PnPApp -MockWith {
                    param ($Identity)
                    $title = $Identity
                    if ($Identity -eq 'testpkg')
                    {
                        $title = 'Test Pkg'
                    }
                    elseif ($Identity -eq 'testapp')
                    {
                        $title = 'Test App'
                    }
                    return @{
                        Id       = $title.ToLower().Replace(' ', '-') + '-id'
                        Title    = $title
                        Deployed = $true
                    }
                }

                Mock -CommandName Invoke-PnPSPRestMethod -MockWith {
                    $storeAssetId = ''
                    if ($PesterBoundParameters.Url -like '*store-app-id*')
                    {
                        $storeAssetId = 'WA200001111'
                    }
                    return @{
                        StoreAssetId = $storeAssetId
                    }
                }

                Mock -CommandName Get-PnPFile -MockWith {
                    return @{
                    }
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SPOApp' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty

                $secretParams = @{
                    ApplicationId     = 'app-id'
                    TenantId          = 'contoso.onmicrosoft.com'
                    ApplicationSecret = $Credential
                }
                Invoke-M365DSCResourceMethod -ResourceName 'SPOApp' -MethodName 'Export' -Parameters $secretParams | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName Get-AllSPOPackages -Exactly 1 -ParameterFilter { $null -ne $ApplicationSecret -and $ApplicationId -eq 'app-id' }
            }

            It 'Should export apps installed from the SharePoint Store without downloading a package' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'SPOApp' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match 'Store App'
                $result | Should -Match 'Path\s*=\s*""'
                ([regex]::Matches($result, 'StoreAssetId\s*=\s*"WA200001111"')).Count | Should -Be 1
                Should -Invoke -CommandName Get-PnPFile -Times 2 -Exactly
            }

            It 'Shouldn''t return anything without an app catalog' {
                Mock -CommandName Get-PnPTenantAppCatalogUrl -MockWith { return $null }
                Invoke-M365DSCResourceMethod -ResourceName 'SPOApp' -MethodName 'Export' -Parameters $testParams | Should -BeNullOrEmpty
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
