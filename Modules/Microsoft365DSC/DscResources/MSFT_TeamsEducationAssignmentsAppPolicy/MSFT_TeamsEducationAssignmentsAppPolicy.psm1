using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsEducationAssignmentsAppPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Block-based coding activities to introduce computer science concepts. Possible values are: Enabled, Disabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $MakeCodeEnabledType

    [DscProperty()]
    [System.ComponentModel.Description('Send digest emails to parents/guardians. Possible values are: Enabled, Disabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $ParentDigestEnabledType

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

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

    [TeamsEducationAssignmentsAppPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsEducationAssignmentsAppPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Teams Education Assignments App Policy'

        try
        {
            $null = $this.Connect('MicrosoftTeams')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $config = Get-CsTeamsEducationAssignmentsAppPolicy -ErrorAction Stop

            Write-Verbose -Message 'Found the Teams Education Assignments App Policy'
            $result = @{
                IsSingleInstance        = 'Yes'
                MakeCodeEnabledType     = $config.MakeCodeEnabledType
                ParentDigestEnabledType = $config.ParentDigestEnabledType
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

        Write-Verbose -Message 'Setting configuration of the Teams Education Assignments App Policy'

        $null = $this.Connect('MicrosoftTeams')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $setParameters.Remove('IsSingleInstance') | Out-Null

        Set-CsTeamsEducationAssignmentsAppPolicy @setParameters -Identity 'Global' | Out-Null
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftTeams'
    }
}
