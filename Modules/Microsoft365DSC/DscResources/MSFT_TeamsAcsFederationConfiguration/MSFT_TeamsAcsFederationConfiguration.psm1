using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsAcsFederationConfiguration : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The list of the ACS resources for which federation is enabled, when EnableAcsUsers is set to true. The ACS resources are listed using their immutable resource id.')]
    [System.String[]] $AllowedAcsResources

    [DscProperty()]
    [System.ComponentModel.Description('Set to True to enable federation between Teams and ACS. When set to False, all other parameters are ignored.')]
    [System.Nullable[System.Boolean]] $EnableAcsUsers

    [DscProperty()]
    [System.ComponentModel.Description('Controls the display of the limited call features banner for Azure Communication Services users in Teams meetings or calls. Set to True to hide the banner for allowed ACS users.')]
    [System.Nullable[System.Boolean]] $HideBannerForAllowedAcsUsers

    [DscProperty()]
    [System.ComponentModel.Description('Controls the user label that is displayed for Azure Communication Services users when they join Teams meetings or calls. Possible values are: Unverified, External')]
    [ValidateSet('Unverified', 'External')]
    [System.String] $LabelForAllowedAcsUsers

    [DscProperty()]
    [System.ComponentModel.Description('Controls whether ACS Federation is required for meetings.')]
    [System.Nullable[System.Boolean]] $RequireAcsFederationForMeeting

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Teams Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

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

    [TeamsAcsFederationConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsAcsFederationConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Teams ACS Federation Configuration'

        try
        {
            $null = $this.Connect('MicrosoftTeams')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $config = Get-CsTeamsAcsFederationConfiguration -ErrorAction Stop

            Write-Verbose -Message 'Found the Teams ACS Federation Configuration'
            $result = @{
                IsSingleInstance               = 'Yes'
                AllowedAcsResources            = [System.String[]] $config.AllowedAcsResources
                EnableAcsUsers                 = $config.EnableAcsUsers
                HideBannerForAllowedAcsUsers   = $config.HideBannerForAllowedAcsUsers
                LabelForAllowedAcsUsers        = $config.LabelForAllowedAcsUsers
                RequireAcsFederationForMeeting = $config.RequireAcsFederationForMeeting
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

        Write-Verbose -Message 'Setting configuration of the Teams ACS Federation Configuration'

        $null = $this.Connect('MicrosoftTeams')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $setParameters.Remove('IsSingleInstance') | Out-Null

        Set-CsTeamsAcsFederationConfiguration @setParameters -Identity 'Global' | Out-Null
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

        $ConnectionMode = $this.Connect('MicrosoftTeams')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $dscContent = [System.Text.StringBuilder]::new()
            $params = @{
                IsSingleInstance = 'Yes'
            }
            $Results = $this.GetForExport($params)
            if ($Results -is [System.Collections.Hashtable] -and $Results.Count -gt 1)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite
            }

            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
