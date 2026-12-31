using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXORetentionPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identity parameter specifies the name, distinguished name (DN), or GUID of the retention policy.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('The IsDefault switch specifies that this retention policy is the default retention policy. You don''t need to specify a value with this switch.')]
    [System.Nullable[System.Boolean]] $IsDefault

    [DscProperty()]
    [System.ComponentModel.Description('The IsDefaultArbitrationMailbox switch configures this policy as the default retention policy for arbitration mailboxes in your Exchange Online organization. You don''t need to specify a value with this switch.')]
    [System.Nullable[System.Boolean]] $IsDefaultArbitrationMailbox

    [DscProperty()]
    [System.ComponentModel.Description('The Name parameter specifies a unique name for the retention policy.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The RetentionId parameter specifies the identity of the retention policy to make sure mailboxes moved between two Exchange organizations continue to have the same retention policy applied to them.')]
    [System.String] $RetentionId

    [DscProperty()]
    [System.ComponentModel.Description('The RetentionPolicyTagLinks parameter specifies the identity of retention policy tags to associate with the retention policy. Mailboxes that get a retention policy applied have retention tags linked with that retention policy.')]
    [System.String[]] $RetentionPolicyTagLinks

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if this report submission rule should exist.')]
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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [EXORetentionPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXORetentionPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Retention Policy with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-RetentionPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Exchange Online Retention Policy with Identity {$($this.Identity)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Exchange Online Retention Policy with Identity {$($this.Identity)}"

            $results = @{
                Ensure                      = 'Present'
                Identity                    = [System.String]$instance.Identity
                IsDefault                   = [System.Boolean]$instance.IsDefault
                IsDefaultArbitrationMailbox = [System.Boolean]$instance.IsDefaultArbitrationMailbox
                Name                        = [System.String]$instance.Name
                RetentionId                 = [System.Guid]$instance.RetentionId
                RetentionPolicyTagLinks     = [System.String[]]$instance.RetentionPolicyTagLinks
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

        Write-Verbose -Message "Setting configuration of the Exchange Online Retention Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Exchange Online Retention Policy with Identity {$($this.Identity)}"
            $setParameters.Remove('Identity')
            New-RetentionPolicy @SetParameters
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Exchange Online Retention Policy with Identity {$($this.Identity)}"
            Set-RetentionPolicy @SetParameters -Force
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Exchange Online Retention Policy with Identity {$($this.Identity)}"
            Remove-RetentionPolicy -Identity $this.Identity -Force -Confirm:$false
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'ExchangeOnline'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-RetentionPolicy -ErrorAction Stop
    }
}
