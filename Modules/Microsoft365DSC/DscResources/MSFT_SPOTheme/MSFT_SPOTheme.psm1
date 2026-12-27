using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SPOTheme : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the theme, which appears in the theme picker UI and is also used by administrators and developers to refer to the theme in PowerShell cmdlets or calls to the SharePoint REST API.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('This value should be false for light themes and true for dark themes; it controls whether SharePoint uses dark or light theme colors to render text on colored backgrounds.')]
    [System.Nullable[System.Boolean]] $IsInverted

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the color scheme which composes your theme.')]
    [MSFT_SPOThemePaletteProperty[]] $Palette

    [DscProperty()]
    [System.ComponentModel.Description('Only accepted value is ''Present''.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Azure Active Directory tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Azure Active Directory application''s authentication certificate to use for authentication.')]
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

    [SPOTheme] Get()
    {
        $nullReturn = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SPOTheme]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the SharePoint Online Theme with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('PNP')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                Write-Verbose -Message "Getting theme $($this.Name)"
                $theme = Get-PnPTenantTheme -ErrorAction SilentlyContinue | Where-Object -FilterScript { $_.Name -eq $this.Name }
            }
            else
            {
                $theme = $this.ExportedInstance
            }

            if ($null -eq $theme)
            {
                Write-Verbose -Message "Could not find the SharePoint Online Theme with Name {$($this.Name)}"
                return $this.AsResult($nullReturn)
            }
            $convertedPalette = @()
            foreach ($entry in ([System.Collections.Hashtable]$theme.Palette).GetEnumerator())
            {
                $convertedPalette += [ordered]@{
                    Property = $entry.Key
                    Value    = $entry.Value
                }
            }

            Write-Verbose -Message "Found the SharePoint Online Theme with Name {$($this.Name)}"
            $result = @{
                Name       = $theme.Name
                IsInverted = $theme.IsInverted
                Palette    = $convertedPalette
                Ensure     = 'Present'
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
        $existingTheme = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the SharePoint Online Theme with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentPalette = $this.Get().ToHashtable()
        if ($this.Ensure -eq 'Present')
        {
            Write-Verbose -Message 'Converting Received Palette Values into Hashtable'
            $convertedPalettes = Convert-M365DSCDRGComplexTypeToHashtable -ComplexObject $this.Palette
            $hashPalette = @{}
            foreach ($convertedPalette in $convertedPalettes)
            {
                $hashPalette.Add($convertedPalette.Property, $convertedPalette.Value)
            }
            $AddParameters = @{
                Identity   = $this.Name
                IsInverted = $this.IsInverted
                Palette    = $hashPalette
            }

            try
            {
                $existingTheme = Get-PnPTenantTheme -Name $this.Name -ErrorAction SilentlyContinue
            }
            catch
            {
                Write-Verbose -Message "Theme $($this.Name) does not yet exist."
            }

            if ($null -eq $existingTheme)
            {
                Write-Verbose -Message "Theme {$($this.Name)} doesn't already exist. Creating it."
                Add-PnPTenantTheme @AddParameters
            }
            else
            {
                Write-Verbose -Message "Theme {$($this.Name)} already exists. Updating it"
                Add-PnPTenantTheme @AddParameters -Overwrite
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentPalette.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the SharePoint Online Theme with Name {$($this.Name)}"
            try
            {
                Remove-PnPTenantTheme -Identity $this.Name
            }
            catch
            {
                $Message = "The SPOTheme $($this.Name) does not exist and for that cannot be removed."
                $this.LogError($_, $Message)
                throw
            }
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'PNP'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-PnPTenantTheme -ErrorAction Stop
    }
}

class MSFT_SPOThemePaletteProperty
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the property.')]
    [System.String] $Property

    [DscProperty()]
    [System.ComponentModel.Description('Color value in Hexadecimal.')]
    [System.String] $Value
}
