using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsRoomVideoTeleConferencingPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Identity of the room video teleconferencing policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('GUID provided by the CVI partner that the customer signed the agreement with.')]
    [System.String] $AreaCode

    [DscProperty()]
    [System.ComponentModel.Description('Enables administrators to provide additional text to accompany the policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The policy can exist for the tenant but it can be enabled or disabled.')]
    [System.Nullable[System.Boolean]] $Enabled

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether Teams rooms can place calls to video teleconferencing devices outside their own tenant. Possible values are: Enabled, Disabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $PlaceExternalCalls

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether Teams rooms can place calls to video teleconferencing devices within their own tenant. Possible values are: Enabled, Disabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $PlaceInternalCalls

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether Teams rooms can receive calls from video teleconferencing devices outside their own tenant. Possible values are: Enabled, Disabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $ReceiveExternalCalls

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether Teams rooms can receive calls from video teleconferencing devices within their own tenant. Possible values are: Enabled, Disabled')]
    [ValidateSet('Enabled', 'Disabled')]
    [System.String] $ReceiveInternalCalls

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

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

    [System.String] $Filter = '*'

    [TeamsRoomVideoTeleConferencingPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsRoomVideoTeleConferencingPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Room Video Tele Conferencing Policy with Identity {$($this.Identity)}"

        try
        {
            $nullReturn = $this.GetBoundParameters()
            $nullReturn.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity.Replace('Tag:', '') -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = Get-CsTeamsRoomVideoTeleConferencingPolicy -Identity $this.Identity `
                    -ErrorAction 'SilentlyContinue'
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams Room Video Tele Conferencing Policy with Identity {$($this.Identity)}"
                return $this.AsResult($nullReturn)
            }

            Write-Verbose -Message "Found the Teams Room Video Tele Conferencing Policy with Identity {$($this.Identity)}"
            $result = @{
                Identity             = $this.Identity
                AreaCode             = $instance.AreaCode
                Description          = $instance.Description
                Enabled              = $instance.Enabled
                PlaceExternalCalls   = $instance.PlaceExternalCalls
                PlaceInternalCalls   = $instance.PlaceInternalCalls
                ReceiveExternalCalls = $instance.ReceiveExternalCalls
                ReceiveInternalCalls = $instance.ReceiveInternalCalls
                Ensure               = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams Room Video Tele Conferencing Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentValues = $this.Get().ToHashtable()
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Teams Room Video Tele Conferencing Policy with Identity {$($this.Identity)}"
            New-CsTeamsRoomVideoTeleConferencingPolicy @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams Room Video Tele Conferencing Policy with Identity {$($this.Identity)}"
            Set-CsTeamsRoomVideoTeleConferencingPolicy @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams Room Video Tele Conferencing Policy with Identity {$($this.Identity)}"
            Remove-CsTeamsRoomVideoTeleConferencingPolicy -Identity $this.Identity | Out-Null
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
            [array] $instances = Get-CsTeamsRoomVideoTeleConferencingPolicy -Filter $this.Filter -ErrorAction Stop

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($instances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($instance in $instances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($instances.Count)] $($instance.Identity)" -DeferWrite

                $params = @{
                    Identity = $instance.Identity.Replace('Tag:', '')
                }

                $this.ExportedInstance = $instance
                $Results = $this.GetForExport($params)
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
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
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
