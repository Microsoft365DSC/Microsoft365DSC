using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXODataAtRestEncryptionPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identity parameter specifies the data-at-rest encryption policy that you want to modify.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('The Name parameter specifies a unique name for the Microsoft 365 data-at-rest encryption policy.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The Description parameter specifies an optional description for the policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The Enabled parameter specifies whether the policy is enabled or disabled. ')]
    [System.Nullable[System.Boolean]] $Enabled

    [DscProperty()]
    [System.ComponentModel.Description('The AzureKeyIDs parameter specifies the URL of the encryption key in the Azure Key Vault that''s used for encryption.')]
    [System.String[]] $AzureKeyIDs

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Absent', 'Present')]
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

    [EXODataAtRestEncryptionPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXODataAtRestEncryptionPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Data at Rest Encryption Policy with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-M365DataAtRestEncryptionPolicy -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Exchange Online Data at Rest Encryption Policy with Identity {$($this.Identity)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Exchange Online Data at Rest Encryption Policy with Identity {$($this.Identity)}"

            $results = @{
                Identity    = $this.Identity
                Description = [System.String]$instance.Description
                Enabled     = [System.Boolean]$instance.Enabled
                Name        = [System.String]$instance.Name
                AzureKeyIDs = [System.String[]]$instance.AzureKeyIDs
                Ensure      = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Exchange Online Data at Rest Encryption Policy with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Exchange Online Data at Rest Encryption Policy with Identity {$($this.Identity)}"
            $setParameters.Remove('Identity')
            New-M365DataAtRestEncryptionPolicy @SetParameters
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Exchange Online Data at Rest Encryption Policy with Identity {$($this.Identity)}"
            $setParameters.Remove('AzureKeyIDs')
            $setParameters.Remove('Name')
            Set-M365DataAtRestEncryptionPolicy @SetParameters
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Exchange Online Data at Rest Encryption Policy with Identity {$($this.Identity)}"
            Write-Warning -Message 'Removal of M365DataAtRestEncryptionPolicy is not supported.'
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
        return Get-M365DataAtRestEncryptionPolicy -ErrorAction Stop
    }
}
