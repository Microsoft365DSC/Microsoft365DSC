using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOCASMailboxPlan : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identity parameter specifies the CAS Mailbox Plan that you want to modify.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the CAS Mailbox Plan.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('CASMailboxPlans cannot be created/removed in O365.  This must be set to ''Present''')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('The ActiveSyncEnabled parameter enables or disables access to the mailbox by using Exchange Active Sync. Default is $true.')]
    [System.Nullable[System.Boolean]] $ActiveSyncEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The ImapEnabled parameter enables or disables access to the mailbox by using IMAP4 clients. The default value is $true for all CAS mailbox plans except ExchangeOnlineDeskless which is $false by default.')]
    [System.Nullable[System.Boolean]] $ImapEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The OwaMailboxPolicy parameter specifies the Outlook on the web (formerly known as Outlook Web App) mailbox policy for the mailbox plan. The default value is OwaMailboxPolicy-Default. You can use the Get-OwaMailboxPolicy cmdlet to view the available Outlook on the web mailbox policies.')]
    [System.String] $OwaMailboxPolicy

    [DscProperty()]
    [System.ComponentModel.Description('The PopEnabled parameter enables or disables access to the mailbox by using POP3 clients. Default is $true.')]
    [System.Nullable[System.Boolean]] $PopEnabled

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

    [EXOCASMailboxPlan] Get()
    {
        $MailboxPlan = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOCASMailboxPlan]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online CAS Mailbox Plan with Identity {$($this.Identity)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity -ne $this.Identity)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = @{
                    Identity = $this.Identity
                    Ensure   = 'Absent'
                }

                $CASMailboxPlan = Invoke-M365DSCCommand -ScriptBlock { Get-CASMailboxPlan -Identity $this.Identity } -SuppressNotFoundError
                if ($null -eq $MailboxPlan)
                {
                    Write-Verbose -Message "MailboxPlan $($this.Identity) does not exist."

                    # Try and retrieve by Display Name
                    if (-not [System.String]::IsNullOrEmpty($this.DisplayName))
                    {
                        $CASMailboxPlan = Invoke-M365DSCCommand -ScriptBlock { Get-CASMailboxPlan -Filter "DisplayName -eq '$($this.DisplayName -replace "'", "''")'" }
                    }

                    if ($null -eq $MailboxPlan)
                    {
                        $CASMailboxPlan = Invoke-M365DSCCommand -ScriptBlock { Get-CASMailboxPlan -Filter "Name -like '$($this.Identity.Split('-')[0])-*'" }
                        if ($null -eq $CASMailboxPlan)
                        {
                            Write-Verbose -Message "Could not find the Exchange Online CAS Mailbox Plan with Identity {$($this.Identity)}"
                            return $this.AsResult($nullResult)
                        }
                    }
                }
            }
            else
            {
                $CASMailboxPlan = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Exchange Online CAS Mailbox Plan with Identity {$($this.Identity)}"

            $result = @{
                Ensure            = 'Present'
                Identity          = $CASMailboxPlan.Identity
                DisplayName       = $CASMailboxPlan.DisplayName
                ActiveSyncEnabled = $CASMailboxPlan.ActiveSyncEnabled
                ImapEnabled       = $CASMailboxPlan.ImapEnabled
                OwaMailboxPolicy  = $CASMailboxPlan.OwaMailboxPolicy
                PopEnabled        = $CASMailboxPlan.PopEnabled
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

        Write-Verbose -Message "Setting configuration of the Exchange Online CAS Mailbox Plan with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $updateParameters.Remove('DisplayName') | Out-Null

        if ($null -eq $currentInstance -or $currentInstance.Ensure -eq 'Absent')
        {
            throw "The specified CAS Mailbox Plan {$($this.Identity)} doesn't exist"
        }

        $updateParameters.Identity = $currentInstance.Identity
        Write-Verbose -Message "Setting CASMailboxPlan $($this.Identity) with values: $(Convert-M365DscHashtableToString -Hashtable $updateParameters)"
        Invoke-M365DSCCommand -ScriptBlock { Set-CASMailboxPlan @updateParameters }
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
        return Get-CASMailboxPlan -ResultSize 'Unlimited' -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Identity    = $Instance.Identity
            DisplayName = $Instance.DisplayName
        }
    }
}
