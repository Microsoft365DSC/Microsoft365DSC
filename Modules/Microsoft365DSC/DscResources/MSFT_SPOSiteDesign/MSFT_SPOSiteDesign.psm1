using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SPOSiteDesign : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The title of the site design.')]
    [System.String] $Title

    [DscProperty()]
    [System.ComponentModel.Description('The names of the site design scripts.')]
    [System.String[]] $SiteScriptNames

    [DscProperty()]
    [System.ComponentModel.Description('Web template to which the site design is applied to when invoked.')]
    [ValidateSet('CommunicationSite', 'TeamSite', 'GrouplessTeamSite')]
    [System.String] $WebTemplate

    [DscProperty()]
    [System.ComponentModel.Description('Description of site design.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Is site design applied by default to web templates.')]
    [System.Nullable[System.Boolean]] $IsDefault

    [DscProperty()]
    [System.ComponentModel.Description('Site design alternate preview image text.')]
    [System.String] $PreviewImageAltText

    [DscProperty()]
    [System.ComponentModel.Description('Site design preview image url.')]
    [System.String] $PreviewImageUrl

    [DscProperty()]
    [System.ComponentModel.Description('Site design version number.')]
    [System.Nullable[System.UInt32]] $Version

    [DscProperty()]
    [System.ComponentModel.Description('Used to add or remove site design.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Entra ID tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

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

    [SPOSiteDesign] Get()
    {
        $nullReturn = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SPOSiteDesign]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the SharePoint Online Site Design with Title {$($this.Title)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Title -ne $this.Title)
            {
                $null = $this.Connect('PNP')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                Write-Verbose -Message "Getting Site Design for $($this.Title)"
                $siteDesign = Invoke-M365DSCCommand -ScriptBlock { Get-PnPSiteDesign -Identity $this.Title -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $siteDesign = $this.ExportedInstance
            }

            if ($null -eq $siteDesign)
            {
                Write-Verbose -Message "Could not find the SharePoint Online Site Design with Title {$($this.Title)}"
                return $this.AsResult($nullReturn)
            }

            $scriptTitles = @()
            $siteScripts = Get-PnPSiteScript -ErrorAction Stop
            foreach ($scriptId in $siteDesign.SiteScriptIds)
            {
                $siteScript = $siteScripts | Where-Object -Property Id -EQ -Value $scriptId

                if ($null -ne $siteScript)
                {
                    $scriptTitles += $siteScript.Title
                }
            }
            ## Todo need to see if we can get this somehow from PNP module instead of hard coded in script
            ## https://github.com/SharePoint/PnP-PowerShell/blob/master/Commands/Enums/SiteWebTemplate.cs
            $webtemp = $null
            if ($siteDesign.WebTemplate -eq '64')
            {
                $webtemp = 'TeamSite'
            }
            elseif ($siteDesign.WebTemplate -eq '1')
            {
                $webtemp = 'GrouplessTeamSite'
            }
            else
            {
                $webtemp = 'CommunicationSite'
            }

            Write-Verbose -Message "Found the SharePoint Online Site Design with Title {$($this.Title)}"
            $result = @{
                Title               = $siteDesign.Title
                SiteScriptNames     = $scriptTitles
                WebTemplate         = $webtemp
                IsDefault           = $siteDesign.IsDefault
                Description         = $siteDesign.Description
                PreviewImageAltText = $siteDesign.PreviewImageAltText
                PreviewImageUrl     = $siteDesign.PreviewImageUrl
                Version             = $siteDesign.Version
                Ensure              = 'Present'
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

        Write-Verbose -Message "Setting configuration of the SharePoint Online Site Design with Title {$($this.Title)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $curSiteDesign = $this.Get().ToHashtable()

        # Get list of site script names
        $scriptIds = @()
        foreach ($siteScriptName in $this.SiteScriptNames)
        {
            $siteScript = Get-PnPSiteScript | Where-Object -FilterScript { $_.Title -eq $siteScriptName }
            $scriptIds += $siteScript.Id
        }

        $CurrentParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $CurrentParameters.Remove('SiteScriptNames') | Out-Null
        $CurrentParameters.Add('SiteScriptIds', $scriptIds)

        if ($curSiteDesign.Ensure -eq 'Absent' -and 'Present' -eq $this.Ensure )
        {
            $CurrentParameters.Remove('Version')
            Write-Verbose -Message "Adding new site design $($this.Title)"
            Add-PnPSiteDesign @CurrentParameters
        }
        elseif (($curSiteDesign.Ensure -eq 'Present' -and 'Present' -eq $this.Ensure))
        {
            $siteDesign = Invoke-M365DSCCommand -ScriptBlock { Get-PnPSiteDesign -Identity $this.Title -ErrorAction Stop } -SuppressNotFoundError
            if ($null -ne $siteDesign)
            {
                Write-Verbose -Message "Updating current site design $($this.Title)"
                Set-PnPSiteDesign -Identity $siteDesign.Id @CurrentParameters
            }
        }
        elseif (($this.Ensure -eq 'Absent' -and $curSiteDesign.Ensure -eq 'Present'))
        {
            $siteDesign = Invoke-M365DSCCommand -ScriptBlock { Get-PnPSiteDesign -Identity $this.Title -ErrorAction Stop } -SuppressNotFoundError
            if ($null -ne $siteDesign)
            {
                Write-Verbose -Message "Removing site design $($this.Title)"
                Remove-PnPSiteDesign -Identity $siteDesign.Id -Force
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
        return Get-PnPSiteDesign -ErrorAction Stop
    }
}
