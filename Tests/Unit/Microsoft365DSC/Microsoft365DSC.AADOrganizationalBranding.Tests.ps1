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
    -DscResource 'AADOrganizationalBranding' -GenericStubModule $GenericStubPath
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

            Mock -CommandName Get-MgBetaOrganization -MockWith {
                return @{
                    Id = '11111111-1111-1111-1111-111111111111'
                }
            }

            Mock -CommandName New-MgOrganizationBrandingLocalization -MockWith {
            }

            Mock -CommandName Update-MgOrganizationBrandingLocalization -MockWith {
            }

            Mock -CommandName Remove-MgOrganizationBrandingLocalization -MockWith {
            }

            Mock -CommandName Invoke-MgGraphRequest -MockWith {
                $response = [System.Net.Http.HttpResponseMessage]::new()
                if ($Uri -like '*/customCSS')
                {
                    $response.Content = [System.Net.Http.StringContent]::new('.ext-sign-in-box { }', [System.Text.Encoding]::UTF8, 'text/css')
                }
                else
                {
                    $response.Content = [System.Net.Http.ByteArrayContent]::new([System.Byte[]]@(1, 2, 3))
                    $response.Content.Headers.ContentType = 'image/png'
                }
                return $response
            }

            Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                $Script:uploadedFiles[$Uri.Split('/')[-1]] = $Body.Length
            }

            Mock -ModuleName M365DSCUtil -CommandName Start-Sleep -MockWith {
            }

            Mock -CommandName Start-Sleep -MockWith {
            }

            Mock -CommandName Get-MgOrganizationBrandingLocalization -MockWith {
                $relativeUrls = @{
                    bannerLogo = 'current/bannerlogo?ts=1'
                    customCSS  = 'current/customcss?ts=1'
                }
                foreach ($name in $Script:uploadedFiles.Keys)
                {
                    $relativeUrls[$name] = $null
                    if ($Script:uploadedFiles[$name] -gt 0)
                    {
                        $relativeUrls[$name] = "current/$name`?ts=2"
                    }
                }

                return @{
                    BackgroundColor                   = 'FakeStringValue'
                    BannerLogoRelativeUrl             = $relativeUrls.bannerLogo
                    CustomAccountResetCredentialsUrl  = 'FakeStringValue'
                    CustomCannotAccessYourAccountText = 'FakeStringValue'
                    CustomCSSRelativeUrl              = $relativeUrls.customCSS
                    CustomForgotMyPasswordText        = 'FakeStringValue'
                    CustomPrivacyAndCookiesText       = 'FakeStringValue'
                    CustomPrivacyAndCookiesUrl        = 'FakeStringValue'
                    CustomTermsOfUseText              = 'FakeStringValue'
                    CustomTermsOfUseUrl               = 'FakeStringValue'
                    HeaderBackgroundColor             = 'FakeStringValue'
                    HeaderLogoRelativeUrl             = $relativeUrls.headerLogo
                    Id                                = 'FakeStringValue'
                    LoginPageLayoutConfiguration      = @{
                        isFooterShown      = $true
                        isHeaderShown      = $true
                        layoutTemplateType = 'default'
                    }
                    LoginPageTextVisibilitySettings   = @{
                        hideAccountResetCredentials = $true
                        hideCannotAccessYourAccount = $true
                        hideForgotMyPassword        = $true
                        hidePrivacyAndCookies       = $true
                        hideResetItNow              = $true
                        hideTermsOfUse              = $true
                    }
                    SignInPageText                    = 'FakeStringValue'
                    UsernameHintText                  = 'FakeStringValue'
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
                return "AADOrganizationalBranding 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        BeforeEach {
            $Script:uploadedFiles = @{}
        }

        # Test contexts
        Context -Name 'The instance should exist but it DOES NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    BackgroundColor                   = 'FakeStringValue'
                    BannerLogo                        = @{
                        Type  = 'image/png'
                        Value = 'AQID'
                    }
                    CustomAccountResetCredentialsUrl  = 'FakeStringValue'
                    CustomCannotAccessYourAccountText = 'FakeStringValue'
                    CustomCSS                         = '.ext-sign-in-box { }'
                    CustomForgotMyPasswordText        = 'FakeStringValue'
                    CustomPrivacyAndCookiesText       = 'FakeStringValue'
                    CustomPrivacyAndCookiesUrl        = 'FakeStringValue'
                    CustomTermsOfUseText              = 'FakeStringValue'
                    CustomTermsOfUseUrl               = 'FakeStringValue'
                    HeaderBackgroundColor             = 'FakeStringValue'
                    Id                                = 'FakeStringValue'
                    LoginPageLayoutConfiguration      = @{
                        IsFooterShown      = $true
                        IsHeaderShown      = $true
                        LayoutTemplateType = 'default'
                    }
                    LoginPageTextVisibilitySettings   = @{
                        HideAccountResetCredentials = $true
                        HideCannotAccessYourAccount = $true
                        HideForgotMyPassword        = $true
                        HidePrivacyAndCookies       = $true
                        HideResetItNow              = $true
                        HideTermsOfUse              = $true
                    }
                    SignInPageText                    = 'FakeStringValue'
                    UsernameHintText                  = 'FakeStringValue'
                    Ensure                            = 'Present'
                    Credential                        = $Credential
                }

                Mock -CommandName Get-MgOrganizationBrandingLocalization -MockWith {
                    if ($Script:uploadedFiles.Count -eq 0)
                    {
                        return $null
                    }

                    return @{
                        Id                    = 'FakeStringValue'
                        BannerLogoRelativeUrl = "new/bannerlogo?size=$($Script:uploadedFiles.bannerLogo)"
                        CustomCSSRelativeUrl  = "new/customcss?size=$($Script:uploadedFiles.customCSS)"
                    }
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
                Should -Invoke -CommandName 'Get-MgOrganizationBrandingLocalization'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should create the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Set()
                Should -Invoke -CommandName 'New-MgOrganizationBrandingLocalization' -Exactly 1 -ParameterFilter {
                    $OrganizationId -eq '11111111-1111-1111-1111-111111111111' -and $BodyParameter.id -eq 'FakeStringValue' -and
                    -not $BodyParameter.ContainsKey('bannerLogo') -and -not $BodyParameter.ContainsKey('customCSS')
                }
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1 -ParameterFilter {
                    $Uri -like '*/FakeStringValue/bannerLogo' -and $Method -eq 'PUT' -and $ContentType -eq 'image/png' -and $Body.Length -eq 3
                }
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1 -ParameterFilter {
                    $Uri -like '*/FakeStringValue/customCSS' -and $ContentType -eq 'text/css'
                }
                Should -Invoke -CommandName 'Get-MgBetaOrganization' -Exactly 1
            }
        }

        Context -Name 'The instance exists but it SHOULD NOT' -Fixture {
            BeforeAll {
                $testParams = @{
                    Id         = 'FakeStringValue'
                    Ensure     = 'Absent'
                    Credential = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgOrganizationBrandingLocalization'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should remove the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Set()
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 2 -ParameterFilter { $Body.Length -eq 0 }
                Should -Invoke -CommandName 'Remove-MgOrganizationBrandingLocalization' -Exactly 1
            }

            It 'Should retry the removal while Graph still finds images' {
                $Script:removalAttempts = 0
                Mock -CommandName Remove-MgOrganizationBrandingLocalization -MockWith {
                    $Script:removalAttempts++
                    if ($Script:removalAttempts -lt 3)
                    {
                        throw 'Cannot delete branding for locale as images or content customizations are configured.'
                    }
                }
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Set()
                Should -Invoke -CommandName 'Remove-MgOrganizationBrandingLocalization' -Exactly 3
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    BackgroundColor                   = 'FakeStringValue'
                    BannerLogo                        = @{
                        Type  = 'image/png'
                        Value = 'AQID'
                    }
                    CustomAccountResetCredentialsUrl  = 'FakeStringValue'
                    CustomCannotAccessYourAccountText = 'FakeStringValue'
                    CustomCSS                         = '.ext-sign-in-box { }'
                    CustomForgotMyPasswordText        = 'FakeStringValue'
                    CustomPrivacyAndCookiesText       = 'FakeStringValue'
                    CustomPrivacyAndCookiesUrl        = 'FakeStringValue'
                    CustomTermsOfUseText              = 'FakeStringValue'
                    CustomTermsOfUseUrl               = 'FakeStringValue'
                    HeaderBackgroundColor             = 'FakeStringValue'
                    Id                                = 'FakeStringValue'
                    LoginPageLayoutConfiguration      = @{
                        IsFooterShown      = $true
                        IsHeaderShown      = $true
                        LayoutTemplateType = 'default'
                    }
                    LoginPageTextVisibilitySettings   = @{
                        HideAccountResetCredentials = $true
                        HideCannotAccessYourAccount = $true
                        HideForgotMyPassword        = $true
                        HidePrivacyAndCookies       = $true
                        HideResetItNow              = $true
                        HideTermsOfUse              = $true
                    }
                    SignInPageText                    = 'FakeStringValue'
                    UsernameHintText                  = 'FakeStringValue'
                    Ensure                            = 'Present'
                    Credential                        = $Credential
                }
            }

            It 'Should return the expected values from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.BackgroundColor | Should -Be 'FakeStringValue'
                $result.BannerLogo.Type | Should -Be 'image/png'
                $result.BannerLogo.Value | Should -Be 'AQID'
                $result.CustomCSS | Should -Be '.ext-sign-in-box { }'
                $result.HeaderLogo.Value | Should -BeNullOrEmpty
                $result.CustomAccountResetCredentialsUrl | Should -Be 'FakeStringValue'
                $result.CustomCannotAccessYourAccountText | Should -Be 'FakeStringValue'
                $result.CustomForgotMyPasswordText | Should -Be 'FakeStringValue'
                $result.CustomPrivacyAndCookiesText | Should -Be 'FakeStringValue'
                $result.CustomPrivacyAndCookiesUrl | Should -Be 'FakeStringValue'
                $result.CustomTermsOfUseText | Should -Be 'FakeStringValue'
                $result.CustomTermsOfUseUrl | Should -Be 'FakeStringValue'
                $result.HeaderBackgroundColor | Should -Be 'FakeStringValue'
                $result.Id | Should -Be 'FakeStringValue'
                $result.SignInPageText | Should -Be 'FakeStringValue'
                $result.UsernameHintText | Should -Be 'FakeStringValue'
                Should -Invoke -CommandName 'Get-MgOrganizationBrandingLocalization'
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    BackgroundColor                   = 'FakeStringValueDrift' # Updated property
                    BannerLogo                        = @{
                        Type  = 'image/png'
                        Value = 'BAUGBw==' # Updated property
                    }
                    CustomAccountResetCredentialsUrl  = 'FakeStringValue'
                    CustomCannotAccessYourAccountText = 'FakeStringValue'
                    CustomCSS                         = '.ext-sign-in-box { }'
                    CustomForgotMyPasswordText        = 'FakeStringValue'
                    CustomPrivacyAndCookiesText       = 'FakeStringValue'
                    CustomPrivacyAndCookiesUrl        = 'FakeStringValue'
                    CustomTermsOfUseText              = 'FakeStringValue'
                    CustomTermsOfUseUrl               = 'FakeStringValue'
                    HeaderBackgroundColor             = 'FakeStringValue'
                    Id                                = 'FakeStringValue'
                    LoginPageLayoutConfiguration      = @{
                        IsFooterShown      = $true
                        IsHeaderShown      = $true
                        LayoutTemplateType = 'default'
                    }
                    LoginPageTextVisibilitySettings   = @{
                        HideAccountResetCredentials = $true
                        HideCannotAccessYourAccount = $true
                        HideForgotMyPassword        = $true
                        HidePrivacyAndCookies       = $true
                        HideResetItNow              = $true
                        HideTermsOfUse              = $true
                    }
                    SignInPageText                    = 'FakeStringValue'
                    UsernameHintText                  = 'FakeStringValue'
                    Ensure                            = 'Present'
                    Credential                        = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
                Should -Invoke -CommandName 'Get-MgOrganizationBrandingLocalization'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update the instance from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgOrganizationBrandingLocalization' -Exactly 1
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1 -ParameterFilter { $Uri -like '*/bannerLogo' -and $Body.Length -eq 4 }
            }

            It 'Should send null for an empty text' {
                $testParams.SignInPageText = ''
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgOrganizationBrandingLocalization' -Exactly 1 -ParameterFilter {
                    $BodyParameter.ContainsKey('signInPageText') -and $null -eq $BodyParameter.signInPageText
                }
            }
        }

        Context -Name 'An image is removed with an empty value' -Fixture {
            BeforeAll {
                $testParams = @{
                    Id         = 'FakeStringValue'
                    BannerLogo = @{
                        Value = ''
                    }
                    Ensure     = 'Present'
                    Credential = $Credential
                }
            }

            It 'Should return false from the Test method while the image exists' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should upload an empty file and return true from the Test method afterwards' {
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Set()
                Should -Invoke -CommandName 'Invoke-M365DSCGraphRequest' -Exactly 1 -ParameterFilter { $Uri -like '*/bannerLogo' -and $Body.Length -eq 0 }
                Should -Invoke -CommandName 'Update-MgOrganizationBrandingLocalization' -Exactly 0
                (New-M365DSCResourceInstance -ResourceName 'AADOrganizationalBranding' -Property $testParams).Test() | Should -Be $true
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
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADOrganizationalBranding' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-MgOrganizationBrandingLocalization'
                Should -Invoke -CommandName 'Get-MgBetaOrganization' -Exactly 1
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
