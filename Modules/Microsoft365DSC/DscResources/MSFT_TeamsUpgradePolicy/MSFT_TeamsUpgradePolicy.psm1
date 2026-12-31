using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsUpgradePolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Identity of the Teams Upgrade Policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('DEPRECATED. Use the TeamsUserPolicyAssignment resource instead.')]
    [System.String[]] $Users

    #TODO: Remove during the next breaking change
    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether to move existing Skype for Business meetings organized by the user to Teams. This parameter can only be true if the mode of the specified policy instance is either TeamsOnly or SfBWithTeamsCollabAndMeetings, and if the policy instance is being granted to a specific user. It not possible to trigger meeting migration when granting TeamsUpgradePolicy to the entire tenant. Deprecated, this property has no effect.')]
    [System.Nullable[System.Boolean]] $MigrateMeetingsToTeams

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

    [TeamsUpgradePolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsUpgradePolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Upgrade Policy with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity.Replace('Tag:', '') -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                Write-Verbose -Message 'Checking the Teams Upgrade Policies'

                $policy = Invoke-M365DSCCommand -ScriptBlock { Get-CsTeamsUpgradePolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError

                if ($null -eq $policy)
                {
                    throw  "No Teams Upgrade Policy with Identity {$($this.Identity)} was found"
                }
            }
            else
            {
                $policy = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Teams Upgrade Policy with Identity {$($this.Identity)}"
            $result = @{
                Identity               = $this.Identity
                #DEPRECATED
                #Users                  = $usersList
                MigrateMeetingsToTeams = $this.MigrateMeetingsToTeams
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

        $this.WarnResourceDeprecated("'TeamsUserPolicyAssignment'", '')

        Write-Verbose -Message "Setting configuration of the Teams Upgrade Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')
        Write-Verbose -Message "Updating Teams Upgrade Policy {$($this.Identity)}"

        $null = $this.Connect('MicrosoftTeams')

        #TODO: Remove during the next breaking change
        if ($null -ne $this.MigrateMeetingsToTeams)
        {
            Write-Warning -Message "The property 'MigrateMeetingsToTeams' is deprecated and will be ignored. It will be removed in a future release."
        }

        if ($this.Identity -eq 'Global' -and $this.Users.Length -eq 1 -and $this.Users[0] -eq '*')
        {
            Write-Verbose -Message "Granting TeamsUpgradePolicy {$($this.Identity)} to all Users"
            Grant-CsTeamsUpgradePolicy -PolicyName $this.Identity -Global -ErrorAction Stop
        }
        else
        {
            foreach ($user in $this.Users)
            {
                Write-Verbose -Message "Granting TeamsUpgradePolicy {$($this.Identity)} to User {$user}"
                Grant-CsTeamsUpgradePolicy -PolicyName $this.Identity -Identity $user -ErrorAction Stop
            }
        }
    }

    [bool] Test()
    {
        $this.WarnResourceDeprecated("'TeamsUserPolicyAssignment'", '')

        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftTeams'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        $this.WarnResourceDeprecated("'TeamsUserPolicyAssignment'", '')

        return Get-CsTeamsUpgradePolicy -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Identity = $Instance.Identity.Replace('Tag:', '')
        }
    }
}
