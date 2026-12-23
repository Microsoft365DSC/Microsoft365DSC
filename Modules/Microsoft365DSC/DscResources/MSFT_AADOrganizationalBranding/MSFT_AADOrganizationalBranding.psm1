using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADOrganizationalBranding : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('An identifier that represents the locale specified using culture names. Culture names follow the RFC 1766 standard in the format ''languagecode2-country/regioncode2'', where ''languagecode2'' is a lowercase two-letter code derived from ISO 639-1 and ''country/regioncode2'' is an uppercase two-letter code derived from ISO 3166. For example, U.S. English is en-US. The id for the default /branding is always the String types 0 or default. Read-only. NOTE: Multiple branding for a single locale are currently not supported.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Color that appears in place of the background image in low-bandwidth connections. We recommend that you use the primary color of your banner logo or your organization color. Specify this in hexadecimal format, for example, white is #FFFFFF.')]
    [System.String] $BackgroundColor

    [DscProperty()]
    [System.ComponentModel.Description('A banner version of your company logo that appears on the sign-in page. The allowed types are PNG or JPEG not larger than 36 x 245 pixels. We recommend using a transparent image with no padding around the logo.')]
    [MSFT_MicrosoftGraphMimeContent] $BannerLogo

    [DscProperty()]
    [System.ComponentModel.Description('A custom URL for resetting account credentials. This URL must be in ASCII format or non-ASCII characters must be URL encoded, and not exceed 128 characters.')]
    [System.String] $CustomAccountResetCredentialsUrl

    [DscProperty()]
    [System.ComponentModel.Description('A string to replace the default ''Can''t access your account?'' self-service password reset (SSPR) hyperlink text on the sign-in page. This text must be in Unicode format and not exceed 256 characters.')]
    [System.String] $CustomCannotAccessYourAccountText

    [DscProperty()]
    [System.ComponentModel.Description('CSS styling that appears on the sign-in page. The allowed format is .css format only and not larger than 25KB.')]
    [System.String] $CustomCSS

    [DscProperty()]
    [System.ComponentModel.Description('A string to replace the default ''Forgot my password'' hyperlink text on the sign-in form. This text must be in Unicode format and not exceed 256 characters.')]
    [System.String] $CustomForgotMyPasswordText

    [DscProperty()]
    [System.ComponentModel.Description('A string to replace the default ''Privacy and Cookies'' hyperlink text in the footer. This text must be in Unicode format and not exceed 256 characters.')]
    [System.String] $CustomPrivacyAndCookiesText

    [DscProperty()]
    [System.ComponentModel.Description('A custom URL to replace the default URL of the ''Privacy and Cookies'' hyperlink in the footer. This URL must be in ASCII format or non-ASCII characters must be URL encoded, and not exceed 128 characters.')]
    [System.String] $CustomPrivacyAndCookiesUrl

    [DscProperty()]
    [System.ComponentModel.Description('A string to replace the default ''Terms of Use'' hyperlink text in the footer. This text must be in Unicode format and not exceed 256 characters.')]
    [System.String] $CustomTermsOfUseText

    [DscProperty()]
    [System.ComponentModel.Description('A custom URL to replace the default URL of the ''Terms of Use'' hyperlink in the footer. This URL must be in ASCII format or non-ASCII characters must be URL encoded, and not exceed 128 characters.')]
    [System.String] $CustomTermsOfUseUrl

    [DscProperty()]
    [System.ComponentModel.Description('A custom icon (favicon) to replace a default Microsoft product favicon on a Microsoft Entra tenant.')]
    [MSFT_MicrosoftGraphMimeContent] $Favicon

    [DscProperty()]
    [System.ComponentModel.Description('The RGB color to apply to customize the color of the header.')]
    [System.String] $HeaderBackgroundColor

    [DscProperty()]
    [System.ComponentModel.Description('A company logo that appears in the header of the sign-in page. The allowed types are PNG or JPEG not larger than 36 x 245 pixels. We recommend using a transparent image with no padding around the logo.')]
    [MSFT_MicrosoftGraphMimeContent] $HeaderLogo

    [DscProperty()]
    [System.ComponentModel.Description('Represents the layout configuration to be displayed on the login page for a tenant.')]
    [MSFT_MicrosoftGraphLoginPageLayoutConfiguration] $LoginPageLayoutConfiguration

    [DscProperty()]
    [System.ComponentModel.Description('Represents the various texts that can be hidden on the login page for a tenant.')]
    [MSFT_MicrosoftGraphLoginPageTextVisibilitySettings] $LoginPageTextVisibilitySettings

    [DscProperty()]
    [System.ComponentModel.Description('Text that appears at the bottom of the sign-in box. Use this to communicate additional information, such as the phone number to your help desk or a legal statement. This text must be in Unicode format and not exceed 1024 characters.')]
    [System.String] $SignInPageText

    [DscProperty()]
    [System.ComponentModel.Description('A square version of your company logo that appears in Windows 10 out-of-box experiences (OOBE) and when Windows Autopilot is enabled for deployment. Allowed types are PNG or JPEG not larger than 240 x 240 pixels and not more than 10 KB in size. We recommend using a transparent image with no padding around the logo.')]
    [MSFT_MicrosoftGraphMimeContent] $SquareLogo

    [DscProperty()]
    [System.ComponentModel.Description('A square dark version of your company logo that appears in Windows 10 out-of-box experiences (OOBE) and when Windows Autopilot is enabled for deployment. Allowed types are PNG or JPEG not larger than 240 x 240 pixels and not more than 10 KB in size. We recommend using a transparent image with no padding around the logo.')]
    [MSFT_MicrosoftGraphMimeContent] $SquareLogoDark

    [DscProperty()]
    [System.ComponentModel.Description('A string that shows as the hint in the username textbox on the sign-in screen. This text must be a Unicode, without links or code, and can''t exceed 64 characters.')]
    [System.String] $UsernameHintText

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the branding should exist.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials for the Microsoft Graph delegated permissions.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword')]
    [System.Management.Automation.PSCredential] $CertificatePassword

    [DscProperty()]
    [System.ComponentModel.Description('Path to certificate used in service principal usually a PFX file.')]
    [System.String] $CertificatePath

    [DscProperty()]
    [System.ComponentModel.Description('Managed ID being used for authentication.')]
    [System.Nullable[System.Boolean]] $ManagedIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [System.String] $Filter

    [AADOrganizationalBranding] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADOrganizationalBranding]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Entra ID Organizational Branding {$($this.Id)}"

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgOrganizationBrandingLocalization -OrganizationId $this.GetOrganizationId() `
                        -OrganizationalBrandingLocalizationId $this.Id `
                        -ErrorAction SilentlyContinue
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Entra ID Organizational Branding with Id {$($this.Id)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Entra ID Organizational Branding with Id {$($this.Id)}"

            $complexLoginPageLayoutConfiguration = [ordered]@{}
            $complexLoginPageLayoutConfiguration.Add('IsFooterShown', $getValue.LoginPageLayoutConfiguration.isFooterShown)
            $complexLoginPageLayoutConfiguration.Add('IsHeaderShown', $getValue.LoginPageLayoutConfiguration.isHeaderShown)
            $complexLoginPageLayoutConfiguration.Add('LayoutTemplateType', $getValue.LoginPageLayoutConfiguration.layoutTemplateType)
            if ($complexLoginPageLayoutConfiguration.values.Where({ $null -ne $_ }).Count -eq 0)
            {
                $complexLoginPageLayoutConfiguration = $null
            }

            $complexLoginPageTextVisibilitySettings = [ordered]@{}
            $complexLoginPageTextVisibilitySettings.Add('HideAccountResetCredentials', $getValue.LoginPageTextVisibilitySettings.hideAccountResetCredentials)
            $complexLoginPageTextVisibilitySettings.Add('HideCannotAccessYourAccount', $getValue.LoginPageTextVisibilitySettings.hideCannotAccessYourAccount)
            $complexLoginPageTextVisibilitySettings.Add('HideForgotMyPassword', $getValue.LoginPageTextVisibilitySettings.hideForgotMyPassword)
            $complexLoginPageTextVisibilitySettings.Add('HidePrivacyAndCookies', $getValue.LoginPageTextVisibilitySettings.hidePrivacyAndCookies)
            $complexLoginPageTextVisibilitySettings.Add('HideResetItNow', $getValue.LoginPageTextVisibilitySettings.hideResetItNow)
            $complexLoginPageTextVisibilitySettings.Add('HideTermsOfUse', $getValue.LoginPageTextVisibilitySettings.hideTermsOfUse)
            if ($complexLoginPageTextVisibilitySettings.values.Where({ $null -ne $_ }).Count -eq 0)
            {
                $complexLoginPageTextVisibilitySettings = $null
            }

            $complexLogos = @{}
            foreach ($name in @('bannerLogo', 'favicon', 'headerLogo', 'squareLogo', 'squareLogoDark'))
            {
                $complexLogos.$name = @{
                    Type  = $null
                    Value = $null
                }
                if (-not [System.String]::IsNullOrEmpty($getValue."$($name)RelativeUrl"))
                {
                    $content = $this.GetFile($name)
                    $complexLogos.$name.Type = $content.Headers.ContentType.MediaType
                    $complexLogos.$name.Value = [System.Convert]::ToBase64String($content.ReadAsByteArrayAsync().GetAwaiter().GetResult())
                }
            }

            $customCSSValue = $null
            if (-not [System.String]::IsNullOrEmpty($getValue.customCSSRelativeUrl))
            {
                $customCSSValue = $this.GetFile('customCSS').ReadAsStringAsync().GetAwaiter().GetResult()
            }

            $result = @{
                BackgroundColor                   = $getValue.BackgroundColor
                BannerLogo                        = $complexLogos.bannerLogo
                CustomAccountResetCredentialsUrl  = $getValue.CustomAccountResetCredentialsUrl
                CustomCannotAccessYourAccountText = $getValue.CustomCannotAccessYourAccountText
                CustomCSS                         = $customCSSValue
                CustomForgotMyPasswordText        = $getValue.CustomForgotMyPasswordText
                CustomPrivacyAndCookiesText       = $getValue.CustomPrivacyAndCookiesText
                CustomPrivacyAndCookiesUrl        = $getValue.CustomPrivacyAndCookiesUrl
                CustomTermsOfUseText              = $getValue.CustomTermsOfUseText
                CustomTermsOfUseUrl               = $getValue.CustomTermsOfUseUrl
                Favicon                           = $complexLogos.favicon
                HeaderBackgroundColor             = $getValue.HeaderBackgroundColor
                HeaderLogo                        = $complexLogos.headerLogo
                Id                                = $getValue.Id
                LoginPageLayoutConfiguration      = $complexLoginPageLayoutConfiguration
                LoginPageTextVisibilitySettings   = $complexLoginPageTextVisibilitySettings
                SignInPageText                    = $getValue.SignInPageText
                SquareLogo                        = $complexLogos.squareLogo
                SquareLogoDark                    = $complexLogos.squareLogoDark
                UsernameHintText                  = $getValue.UsernameHintText
                Ensure                            = 'Present'
            }

            return $this.AsResult($result)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of Entra ID Organizational Branding {$($this.Id)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null

            $files = @()
            foreach ($name in @('bannerLogo', 'favicon', 'headerLogo', 'squareLogo', 'squareLogoDark', 'customCSS'))
            {
                if ($null -eq $this.$name)
                {
                    continue
                }

                $boundParameters.Remove($name) | Out-Null
                $currentFile = $null
                if ($currentInstance.Ensure -eq 'Present')
                {
                    $currentFile = $currentInstance.$name
                }

                if ($name -eq 'customCSS')
                {
                    if ("$($this.CustomCSS)" -cne "$currentFile")
                    {
                        $files += @{
                            Name        = $name
                            Content     = [System.Text.Encoding]::UTF8.GetBytes($this.CustomCSS)
                            ContentType = 'text/css'
                        }
                    }
                }
                elseif ("$($this.$name.Value)" -cne "$($currentFile.Value)" -or (-not [System.String]::IsNullOrEmpty($this.$name.Value) -and $this.$name.Type -ne $currentFile.Type))
                {
                    $files += @{
                        Name        = $name
                        Content     = [System.Convert]::FromBase64String("$($this.$name.Value)")
                        ContentType = $this.$name.Type
                    }
                }
            }

            # Graph rejects an empty text and clears the property when it receives null.
            foreach ($key in @($boundParameters.Keys))
            {
                if ($boundParameters.$key -eq '')
                {
                    $boundParameters.$key = $null
                }
            }

            $organizationId = $this.GetOrganizationId()

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Entra ID Organizational Branding {$($this.Id)}"

                $boundParameters.Add('id', $this.Id)

                New-MgOrganizationBrandingLocalization -OrganizationId $organizationId -BodyParameter $boundParameters | Out-Null

                if ($files.Count -gt 0)
                {
                    $brandingId = $this.Id
                    $null = Wait-M365DSCCondition -Description "creation of the branding {$($this.Id)}" -ConsecutiveCount 3 -ScriptBlock {
                        $null -ne (Get-MgOrganizationBrandingLocalization -OrganizationId $organizationId -OrganizationalBrandingLocalizationId $brandingId -ErrorAction SilentlyContinue)
                    }
                }

                foreach ($file in $files)
                {
                    $this.SetFile($file.Name, $file.Content, $file.ContentType)
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Entra ID Organizational Branding {$($this.Id)}"

                foreach ($file in $files)
                {
                    $this.SetFile($file.Name, $file.Content, $file.ContentType)
                }

                if ($boundParameters.Count -gt 0)
                {
                    Update-MgOrganizationBrandingLocalization -OrganizationId $organizationId -OrganizationalBrandingLocalizationId $currentInstance.Id -BodyParameter $boundParameters | Out-Null
                }
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Entra ID Organizational Branding {$($this.Id)}"

                # Graph only removes a branding without images and custom CSS, and can return outdated values for several seconds.
                $maxAttempts = 10
                for ($attempt = 1; $attempt -le $maxAttempts; $attempt++)
                {
                    $branding = Get-MgOrganizationBrandingLocalization -OrganizationId $organizationId -OrganizationalBrandingLocalizationId $currentInstance.Id
                    foreach ($name in @('backgroundImage', 'bannerLogo', 'favicon', 'headerLogo', 'squareLogo', 'squareLogoDark', 'customCSS'))
                    {
                        if (-not [System.String]::IsNullOrEmpty($branding."$($name)RelativeUrl"))
                        {
                            $this.SetFile($name, [System.Byte[]]@(), $null)
                        }
                    }

                    try
                    {
                        Remove-MgOrganizationBrandingLocalization -OrganizationId $organizationId -OrganizationalBrandingLocalizationId $currentInstance.Id -ErrorAction Stop | Out-Null
                        break
                    }
                    catch
                    {
                        if ($attempt -eq $maxAttempts -or "$_" -notlike '*images or content customizations*')
                        {
                            throw
                        }

                        Start-Sleep -Seconds 5
                    }
                }
            }
        }
        catch
        {
            $this.LogError($_, 'Error updating data:')

            throw
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $exportedInstances = Get-MgOrganizationBrandingLocalization -OrganizationId $this.GetOrganizationId() `
                -All `
                -Filter $this.Filter `
                -ErrorAction Stop

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($exportedInstance in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($exportedInstance.Id)" -DeferWrite

                $Params = @{
                    Id = $exportedInstance.Id
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

                foreach ($name in @('BannerLogo', 'Favicon', 'HeaderLogo', 'SquareLogo', 'SquareLogoDark'))
                {
                    if ($null -ne $Results.$name)
                    {
                        $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                            -ComplexObject $Results.$name `
                            -CIMInstanceName 'MSFT_MicrosoftGraphMimeContent'
                        if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                        {
                            $Results.$name = $complexTypeStringResult
                        }
                        else
                        {
                            $Results.Remove($name) | Out-Null
                        }
                    }
                }

                if ($null -ne $Results.LoginPageLayoutConfiguration)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.LoginPageLayoutConfiguration `
                        -CIMInstanceName 'MSFT_MicrosoftGraphLoginPageLayoutConfiguration'
                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.LoginPageLayoutConfiguration = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('LoginPageLayoutConfiguration') | Out-Null
                    }
                }

                if ($null -ne $Results.LoginPageTextVisibilitySettings)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.LoginPageTextVisibilitySettings `
                        -CIMInstanceName 'MSFT_MicrosoftGraphLoginPageTextVisibilitySettings'
                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.LoginPageTextVisibilitySettings = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('LoginPageTextVisibilitySettings') | Out-Null
                    }
                }
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('BannerLogo', 'Favicon', 'HeaderLogo', 'LoginPageLayoutConfiguration', 'LoginPageTextVisibilitySettings', 'SquareLogo', 'SquareLogoDark')
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                $i++
            }

            return $dscContent.ToString()
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.String] GetOrganizationId()
    {
        if ($null -eq $this.ResourceCache['OrganizationId'])
        {
            $this.ResourceCache['OrganizationId'] = (Get-MgBetaOrganization).Id
        }

        return $this.ResourceCache['OrganizationId']
    }

    hidden [System.Net.Http.HttpContent] GetFile([System.String] $Name)
    {
        $uri = "/v1.0/organization/$($this.GetOrganizationId())/branding/localizations/$($this.Id)/$Name"
        return (Invoke-MgGraphRequest -Uri $uri -OutputType HttpResponseMessage -ErrorAction Stop).Content
    }

    hidden [void] SetFile([System.String] $Name, [System.Byte[]] $Content, [System.String] $ContentType)
    {
        if ([System.String]::IsNullOrEmpty($ContentType))
        {
            $ContentType = 'image/*'
        }

        Write-Verbose -Message "Updating file {$Name} of Entra ID Organizational Branding {$($this.Id)}"

        $brandingParameters = @{
            OrganizationId                       = $this.GetOrganizationId()
            OrganizationalBrandingLocalizationId = $this.Id
            ErrorAction                          = 'SilentlyContinue'
        }
        $urlProperty = "$($Name)RelativeUrl"
        $previousUrl = (Get-MgOrganizationBrandingLocalization @brandingParameters).$urlProperty

        $uri = "/v1.0/organization/$($brandingParameters.OrganizationId)/branding/localizations/$($this.Id)/$Name"
        Invoke-M365DSCCommand -ScriptBlock {
            Invoke-M365DSCGraphRequest -Uri $uri -Method PUT -Body $Content -ContentType $ContentType -ErrorAction Stop
        } -RetryOnNotFoundError -MaxRetries 5 | Out-Null

        # Graph loses an upload when the next change starts before the upload is visible.
        $isVisible = Wait-M365DSCCondition -Description "update of the file {$Name}" -MaxAttempts 12 -ConsecutiveCount 3 -ScriptBlock {
            $currentUrl = (Get-MgOrganizationBrandingLocalization @brandingParameters).$urlProperty
            ($Content.Length -eq 0 -and [System.String]::IsNullOrEmpty($currentUrl)) -or
            ($Content.Length -gt 0 -and -not [System.String]::IsNullOrEmpty($currentUrl) -and $currentUrl -ne $previousUrl)
        }
        if (-not $isVisible)
        {
            throw "The update of the file {$Name} did not become visible in the branding {$($this.Id)}."
        }
    }
}

class MSFT_MicrosoftGraphMimeContent
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates the content mime type.')]
    [System.String] $Type

    [DscProperty()]
    [System.ComponentModel.Description('The Base64 encoded string content.')]
    [System.String] $Value
}

class MSFT_MicrosoftGraphLoginPageLayoutConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Option to show the footer on the sign-in page.')]
    [System.Nullable[System.Boolean]] $IsFooterShown

    [DscProperty()]
    [System.ComponentModel.Description('Option to show the header on the sign-in page.')]
    [System.Nullable[System.Boolean]] $IsHeaderShown

    [DscProperty()]
    [System.ComponentModel.Description('Represents the layout template to be displayed on the login page for a tenant. The possible values are: default - Represents the default Microsoft layout with a centered lightbox. verticalSplit - Represents a layout with a background on the left side and a full-height lightbox to the right.')]
    [ValidateSet('default', 'verticalSplit')]
    [System.String] $LayoutTemplateType
}

class MSFT_MicrosoftGraphLoginPageTextVisibilitySettings
{
    [DscProperty()]
    [System.ComponentModel.Description('Option to hide the self-service password reset (SSPR) hyperlinks such as ''Can''t access your account?'', ''Forgot my password'' and ''Reset it now'' on the sign-in form.')]
    [System.Nullable[System.Boolean]] $HideAccountResetCredentials

    [DscProperty()]
    [System.ComponentModel.Description('Option to hide the self-service password reset (SSPR) ''Can''t access your account?'' hyperlink on the sign-in form.')]
    [System.Nullable[System.Boolean]] $HideCannotAccessYourAccount

    [DscProperty()]
    [System.ComponentModel.Description('Option to hide the self-service password reset (SSPR) ''Forgot my password'' hyperlink on the sign-in form.')]
    [System.Nullable[System.Boolean]] $HideForgotMyPassword

    [DscProperty()]
    [System.ComponentModel.Description('Option to hide the ''Privacy & Cookies'' hyperlink in the footer.')]
    [System.Nullable[System.Boolean]] $HidePrivacyAndCookies

    [DscProperty()]
    [System.ComponentModel.Description('Option to hide the self-service password reset (SSPR) ''reset it now'' hyperlink on the sign-in form.')]
    [System.Nullable[System.Boolean]] $HideResetItNow

    [DscProperty()]
    [System.ComponentModel.Description('Option to hide the ''Terms of Use'' hyperlink in the footer.')]
    [System.Nullable[System.Boolean]] $HideTermsOfUse
}
