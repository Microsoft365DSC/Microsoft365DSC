using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsCallParkPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('A unique identifier for the policy - this will be used to retrieve the policy later on to assign it to specific users.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('If set to true, customers will be able to leverage the call park feature to place calls on hold and then decide how the call should be handled - transferred to another department, retrieved using the same phone, or retrieved using a different phone.')]
    [System.Nullable[System.Boolean]] $AllowCallPark

    [DscProperty()]
    [System.ComponentModel.Description('Description of the Teams Call Park Policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Specify the number of seconds to wait before ringing the parker when the parked call hasn''t been picked up. Value can be from 120 to 1800 (seconds).')]
    [System.Nullable[System.UInt64]] $ParkTimeoutSeconds

    [DscProperty()]
    [System.ComponentModel.Description('Specify the maximum value that a rendered pickup code can take. Value can be from 10 to 9999. Note: PickupRangeStart must be smaller than PickupRangeEnd.')]
    [System.Nullable[System.UInt64]] $PickupRangeEnd

    [DscProperty()]
    [System.ComponentModel.Description('Specify the minimum value that a rendered pickup code can take. Value can be from 10 to 9999.')]
    [System.Nullable[System.UInt64]] $PickupRangeStart

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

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

    [System.String] $Filter = '*'

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [TeamsCallParkPolicy] Get()
    {
        $nullResult = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsCallParkPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Call Park Policy with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-CsTeamsCallParkPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams Call Park Policy with Identity {$($this.Identity)}"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Teams Call Park Policy with Identity {$($this.Identity)}"
            $results = @{
                Identity           = $instance.Identity
                AllowCallPark      = $instance.AllowCallPark
                Description        = $instance.Description
                ParkTimeoutSeconds = $instance.ParkTimeoutSeconds
                PickupRangeEnd     = $instance.PickupRangeEnd
                PickupRangeStart   = $instance.PickupRangeStart
                Ensure             = 'Present'
            }
            return $this.AsResult($results)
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

        Write-Verbose -Message "Setting configuration of the Teams Call Park Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            $createParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            Write-Verbose -Message "Creating the Teams Call Park Policy with Identity {$($this.Identity)}"
            New-CsTeamsCallParkPolicy @createParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams Call Park Policy with Identity {$($this.Identity)}"
            $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            Set-CsTeamsCallParkPolicy @updateParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams Call Park Policy with Identity {$($this.Identity)}"
            Remove-CsTeamsCallParkPolicy -Identity $currentInstance.Identity
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftTeams'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-CsTeamsCallParkPolicy -Filter $this.Filter -ErrorAction Stop
    }
}
