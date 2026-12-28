using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXODataAtRestEncryptionPolicyAssignment : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The DataEncryptionPolicy parameter specifies the Microsoft 365 data-at-rest encryption policy.')]
    [System.String] $DataEncryptionPolicy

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

    [EXODataAtRestEncryptionPolicyAssignment] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXODataAtRestEncryptionPolicyAssignment]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Exchange Online Data at Rest Encryption Policy Assignment'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = $this.GetAssignment()
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "The tenant uses the DataEncryptionPolicy {$($instance.Name)}"

            Write-Verbose -Message 'Found the Exchange Online Data at Rest Encryption Policy Assignment'
            $results = @{
                DataEncryptionPolicy = [System.String]$instance.Name
                IsSingleInstance     = 'Yes'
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

        Write-Verbose -Message 'Setting configuration of the Exchange Online Data at Rest Encryption Policy Assignment'

        $null = $this.Connect('ExchangeOnline')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $setParameters.Remove('IsSingleInstance') | Out-Null

        Set-M365DataAtRestEncryptionPolicyAssignment @SetParameters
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
        return $this.GetAssignment()
    }

    hidden [System.Object] GetAssignment()
    {
        [array]$policies = Invoke-M365DSCCommand -ScriptBlock { Get-M365DataAtRestEncryptionPolicy -ErrorAction Stop }
        if ($policies.Count -eq 0)
        {
            Write-Verbose -Message 'The tenant has no data-at-rest encryption policy and assignments.'
            return $null
        }

        return Invoke-M365DSCCommand -ScriptBlock { Get-M365DataAtRestEncryptionPolicyAssignment -ErrorAction Stop }
    }
}
