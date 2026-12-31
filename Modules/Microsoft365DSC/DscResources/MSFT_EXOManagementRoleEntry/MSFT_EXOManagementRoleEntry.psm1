using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOManagementRoleEntry : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identity parameter specifies the role entry that you want to modify.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('The Parameters parameter specifies the parameters to be added to or removed from the role entry.')]
    [System.String[]] $Parameters

    [DscProperty()]
    [System.ComponentModel.Description('The Type parameter specifies the type of role entry to return.')]
    [ValidateSet('Cmdlet', 'Script', 'ApplicationPermission', 'WebService')]
    [System.String] $Type

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the Management Role entry should exist or not.')]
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

    [System.String] $Filter

    [EXOManagementRoleEntry] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOManagementRoleEntry]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Management Role Entry with Identity {$($this.Identity)}"

        $boundParameters = $this.GetBoundParameters()

        try
        {
            if (-not $this.ExportedInstance -or ($this.ExportedInstance.Identity + '\' + $this.ExportedInstance.Name) -ne $this.Identity)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $roleEntry = Invoke-M365DSCCommand -ScriptBlock { Get-ManagementRoleEntry -Identity $this.Identity -ResultSize 'Unlimited' -ErrorAction Stop } -SuppressNotFoundError

                if ($null -eq $roleEntry)
                {
                    Write-Verbose -Message "Could not find the Exchange Online Management Role Entry with Identity {$($this.Identity)}"
                    $nullReturn = $boundParameters
                    $nullReturn.Ensure = 'Absent'
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $roleEntry = $this.ExportedInstance
            }

            $result = @{
                Identity   = $this.Identity
                Parameters = $roleEntry.Parameters
                Type       = $roleEntry.Type
                Ensure     = 'Present'
            }

            Write-Verbose -Message "Found the Exchange Online Management Role Entry with Identity {$($this.Identity)}"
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

        Write-Verbose -Message "Setting configuration of the Exchange Online Management Role Entry with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentValues = $this.Get().ToHashtable()

        if ($currentValues.Ensure -eq 'Absent' -and $this.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Creating new Management Role Entry {$($this.Identity)}"
            $params = @{
                Identity = $this.Identity
            }

            if ($null -ne $this.Parameters -and $this.Parameters.Length -gt 0)
            {
                $params.Add('Parameters', $this.Parameters)
            }

            if (-not [System.String]::IsNullOrEmpty($this.Type))
            {
                $params.Add('Type', $this.Type)
            }

            Add-ManagementRoleEntry @params
        }
        elseif ($currentValues.Ensure -eq 'Present' -and $this.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating Management Role Entry {$($this.Identity)}"
            $paramDifference = Compare-Object -ReferenceObject $currentValues.Parameters -DifferenceObject $this.Parameters

            $paramsToAdd = $paramDifference | Where-Object -FilterScript { $_.SideIndicator -eq '=>' }
            $paramsToAddEntries = @()
            foreach ($diff in $paramsToAdd)
            {
                $paramsToAddEntries += $diff.InputObject.ToString()
            }
            if ($paramsToAddEntries.Count -gt 0)
            {
                Write-Verbose -Message "Adding the following parameters to {$($this.Identity)}: $($paramsToAddEntries -join ',')"
                Set-ManagementRoleEntry -Identity $this.Identity -AddParameter -Parameters $paramsToAddEntries
            }

            $paramsToRemove = $paramDifference | Where-Object -FilterScript { $_.SideIndicator -eq '<=' }
            $paramsToRemoveEntries = @()
            foreach ($diff in $paramsToRemove)
            {
                $paramsToRemoveEntries += $diff.InputObject.ToString()
            }
            if ($paramsToRemoveEntries.Count -gt 0)
            {
                Write-Verbose -Message "Removing the following parameters to {$($this.Identity)}: $($paramsToRemoveEntries -join ',')"
                Set-ManagementRoleEntry -Identity $this.Identity -RemoveParameter -Parameters $paramsToRemoveEntries
            }
        }
        elseif ($currentValues.Ensure -eq 'Present' -and $this.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Removing Management Role Entry {$($this.Identity)}"
            Remove-ManagementRoleEntry -Identity $this.Identity -Confirm:$false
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
        $roleEntries = Get-ManagementRoleEntry -Identity '*\*' -ResultSize 'Unlimited'
        if (-not [System.String]::IsNullOrEmpty($this.Filter))
        {
            $roleEntries = $roleEntries | Where-Object -FilterScript ([System.Management.Automation.ScriptBlock]::Create($this.Filter))
        }

        return $roleEntries
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Identity = $Instance.Identity + '\' + $Instance.Name
        }
    }
}
