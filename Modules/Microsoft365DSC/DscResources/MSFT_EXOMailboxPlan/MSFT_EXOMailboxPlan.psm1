using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOMailboxPlan : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identity parameter specifies the Mailbox Plan that you want to modify.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the mailbox plan.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('MailboxPlans cannot be created/removed in O365.  This resource cannot be removed and the value must be set to ''Ensure''.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('The IssueWarningQuota parameter specifies the warning threshold for the size of the mailboxes that are created or enabled using the mailbox plan.')]
    [System.String] $IssueWarningQuota

    [DscProperty()]
    [System.ComponentModel.Description('The MaxReceiveSize parameter specifies the maximum size of a message that can be sent to the mailbox.')]
    [System.String] $MaxReceiveSize

    [DscProperty()]
    [System.ComponentModel.Description('The MaxSendSize parameter specifies the maximum size of a message that can be sent by the mailbox.')]
    [System.String] $MaxSendSize

    [DscProperty()]
    [System.ComponentModel.Description('The ProhibitSendQuota parameter specifies a size limit for the mailbox.')]
    [System.String] $ProhibitSendQuota

    [DscProperty()]
    [System.ComponentModel.Description('The ProhibitSendReceiveQuota parameter specifies a size limit for the mailbox.')]
    [System.String] $ProhibitSendReceiveQuota

    [DscProperty()]
    [System.ComponentModel.Description('The RetainDeletedItemsFor parameter specifies the length of time to keep soft-deleted items for the mailbox.')]
    [System.String] $RetainDeletedItemsFor

    [DscProperty()]
    [System.ComponentModel.Description('The RetentionPolicy parameter specifies the retention policy that''s applied to the mailbox.')]
    [System.String] $RetentionPolicy

    [DscProperty()]
    [System.ComponentModel.Description('The RoleAssignmentPolicy parameter specifies the role assignment policy that''s applied to the mailbox.')]
    [System.String] $RoleAssignmentPolicy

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

    [EXOMailboxPlan] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOMailboxPlan]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Mailbox Plan with Identity {$($this.Identity)}"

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

                $MailboxPlan = Invoke-M365DSCCommand -ScriptBlock { Get-MailboxPlan -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
                if ($null -eq $MailboxPlan)
                {
                    if (-not [System.String]::IsNullOrEmpty($this.DisplayName))
                    {
                        Write-Verbose -Message "Could not find the Exchange Online Mailbox Plan with Identity {$($this.Identity)}"
                        $MailboxPlan = Get-MailboxPlan -Identity $this.DisplayName
                    }
                    else
                    {
                        $MailboxPlan = Get-MailboxPlan -Filter "Name -like '$($this.Identity.Split('-')[0])*'"
                    }

                    if ($null -eq $MailboxPlan)
                    {
                        return $this.AsResult($nullResult)
                    }
                }
            }
            else
            {
                $MailboxPlan = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Exchange Online Mailbox Plan with Identity {$($this.Identity)}"

            $result = @{
                Ensure                   = 'Present'
                Identity                 = $this.Identity
                DisplayName              = $MailboxPlan.DisplayName
                IssueWarningQuota        = $MailboxPlan.IssueWarningQuota
                MaxReceiveSize           = $MailboxPlan.MaxReceiveSize
                MaxSendSize              = $MailboxPlan.MaxSendSize
                ProhibitSendQuota        = $MailboxPlan.ProhibitSendQuota
                ProhibitSendReceiveQuota = $MailboxPlan.ProhibitSendReceiveQuota
                RetainDeletedItemsFor    = $MailboxPlan.RetainDeletedItemsFor
                RetentionPolicy          = $MailboxPlan.RetentionPolicy
                RoleAssignmentPolicy     = $MailboxPlan.RoleAssignmentPolicy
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

        Write-Verbose -Message "Setting configuration of the Exchange Online Mailbox Plan with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('ExchangeOnline')

        $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $updateParameters.Remove('DisplayName') | Out-Null

        $MailboxPlan = Get-MailboxPlan -Identity $this.Identity

        if ($null -ne $MailboxPlan)
        {
            Write-Verbose -Message "Setting MailboxPlan $($this.Identity) with values: $(Convert-M365DscHashtableToString -Hashtable $updateParameters)"
            Set-MailboxPlan @updateParameters
        }
        else
        {
            throw "The specified Mailbox Plan {$($this.Identity)} doesn't exist"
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
        return Get-MailboxPlan -ResultSize 'Unlimited' -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Identity    = $Instance.Identity
            DisplayName = $Instance.DisplayName
        }
    }
}
