using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsPhoneNumberTenantConfiguration : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Allows Direct Routing numbers to be migrated from on-premises to online automatically.')]
    [System.Nullable[System.Boolean]] $AllowOnPremToOnlineMigration

    [DscProperty()]
    [System.ComponentModel.Description('Sets a duration based assignment block, in days, on all the telephone numbers upon unassignment. Must be between 1 and 365.')]
    [ValidateRange(1, 365)]
    [System.Nullable[System.Int32]] $AssignmentBlockedDays

    [DscProperty()]
    [System.ComponentModel.Description('Sets an indefinite block on assignment for all the telephone numbers upon unassignment. Cannot be combined with AssignmentBlockedDays.')]
    [System.Nullable[System.Boolean]] $AssignmentBlockedForever

    [DscProperty()]
    [System.ComponentModel.Description('Enables email notifications for all telephone number assignment operations.')]
    [System.Nullable[System.Boolean]] $AssignmentEmailEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Enables email notifications for all telephone number unassignment operations.')]
    [System.Nullable[System.Boolean]] $UnassignmentEmailEnabled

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

    [TeamsPhoneNumberTenantConfiguration] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsPhoneNumberTenantConfiguration]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Teams Phone Number Tenant Configuration'

        try
        {
            $null = $this.Connect('MicrosoftTeams')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $config = Get-CsPhoneNumberTenantConfiguration -ErrorAction Stop

            Write-Verbose -Message 'Found the Teams Phone Number Tenant Configuration'
            $result = @{
                IsSingleInstance             = 'Yes'
                AllowOnPremToOnlineMigration = $config.AllowOnPremToOnlineMigration
                AssignmentBlockedDays        = $config.AssignmentBlockedDays
                AssignmentBlockedForever     = [System.Boolean] $config.AssignmentBlockedForever
                AssignmentEmailEnabled       = $config.AssignmentEmailEnabled
                UnassignmentEmailEnabled     = $config.UnassignmentEmailEnabled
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

        Write-Verbose -Message 'Setting configuration of the Teams Phone Number Tenant Configuration'

        $null = $this.Connect('MicrosoftTeams')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = Get-CsPhoneNumberTenantConfiguration -ErrorAction Stop
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $setParameters.Remove('IsSingleInstance') | Out-Null

        # Remove the block type first because Teams doesn't allow direct replacement
        if ($setParameters.AssignmentBlockedForever)
        {
            if ($null -ne $currentInstance.AssignmentBlockedDays)
            {
                Remove-CsPhoneNumberTenantConfiguration -AssignmentBlockedDays | Out-Null
            }
        }
        else
        {
            if ($null -ne $currentInstance.AssignmentBlockedForever -and ($setParameters.ContainsKey('AssignmentBlockedForever') -or $setParameters.ContainsKey('AssignmentBlockedDays')))
            {
                Remove-CsPhoneNumberTenantConfiguration -AssignmentBlockedForever | Out-Null
            }
            $setParameters.Remove('AssignmentBlockedForever') | Out-Null
        }

        if ($setParameters.Count -gt 0)
        {
            Set-CsPhoneNumberTenantConfiguration @setParameters | Out-Null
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
