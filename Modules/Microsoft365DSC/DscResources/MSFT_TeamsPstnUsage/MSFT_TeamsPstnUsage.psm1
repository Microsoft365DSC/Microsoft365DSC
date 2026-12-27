using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsPstnUsage : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('An online PSTN usage (such as Local or Long Distance) that can be used in conjunction with voice routes and voice routing policies.')]
    [System.String] $Usage

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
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

    [TeamsPstnUsage] Get()
    {
        $nullReturn = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsPstnUsage]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams PSTN Usage with Usage {$($this.Usage)}"

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $deployedUsages = Get-CsOnlinePstnUsage -ErrorAction Stop | Select-Object -ExpandProperty Usage

                if ($deployedUsages -match $this.Usage)
                {
                    $foundUsage = $this.Usage
                }
                else
                {
                    $foundUsage = $null
                }
            }
            else
            {
                $foundUsage = $this.ExportedInstance
            }

            if ($null -eq $foundUsage)
            {
                Write-Verbose -Message "Could not find the Teams PSTN Usage with Usage {$($this.Usage)}"
                return $this.AsResult($nullReturn)
            }

            Write-Verbose -Message "Found the Teams PSTN Usage with Usage {$($this.Usage)}"
            $result = @{
                Usage  = $this.Usage
                Ensure = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams PSTN Usage with Usage {$($this.Usage)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentValues = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $CurrentValues.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Teams PSTN Usage with Usage {$($this.Usage)}"
            Set-CsOnlinePstnUsage -Usage @{ add = $this.Usage }
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams PSTN Usage with Usage {$($this.Usage)}"
            Set-CsOnlinePstnUsage -Usage @{ remove = $this.Usage }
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
        return Get-CsOnlinePstnUsage -ErrorAction Stop | Select-Object -ExpandProperty Usage
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Usage = $Instance
        }
    }
}
