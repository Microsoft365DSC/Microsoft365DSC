using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOMailboxPermission : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Identity parameter specifies the mailbox where you want to assign permissions to the user. You can use any value that uniquely identifies the mailbox.')]
    [System.String] $Identity

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The AccessRights parameter specifies the permission that you want to add for the user on the mailbox. Valid values are: ChangeOwner, ChangePermission, DeleteItem, ExternalAccount, FullAccess and ReadPermission.')]
    [System.String[]] $AccessRights

    [DscProperty(Key)]
    [System.ComponentModel.Description('The User parameter specifies who gets the permissions on the mailbox.')]
    [System.String] $User

    [DscProperty(Key)]
    [System.ComponentModel.Description('The InheritanceType parameter specifies how permissions are inherited by folders in the mailbox. Valid values are: None, All, Children, Descendents, SelfAndChildren.')]
    [ValidateSet('None', 'All', 'Children', 'Descendents', 'SelfAndChildren')]
    [System.String] $InheritanceType

    [DscProperty()]
    [System.ComponentModel.Description('The Owner parameter specifies the owner of the mailbox object.')]
    [System.String] $Owner

    [DscProperty()]
    [System.ComponentModel.Description('The Deny switch specifies that the permissions you''re adding are Deny permissions.')]
    [System.Nullable[System.Boolean]] $Deny

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether or not the permission should exist on the mailbox.')]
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

    [EXOMailboxPermission] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOMailboxPermission]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Exchange Online Mailbox Permission with Identity {$($this.Identity)}, User {$($this.User)} and InheritanceType {$($this.InheritanceType)}"

        try
        {
            if (-not $this.ExportedInstance -or $null -eq $this.ResourceCache['UsersCache'] -or $this.ResourceCache['UsersCache'][$this.ExportedInstance.Identity] -ne $this.Identity)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = @{
                    Identity = $this.Identity
                    Ensure   = 'Absent'
                }

                [Array]$permissions = Invoke-M365DSCCommand -ScriptBlock { Get-MailboxPermission -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
                $permission = $permissions | Where-Object -FilterScript {
                    $_.User -eq $this.User -and
                    $_.InheritanceType -eq $this.InheritanceType -and
                    ($null -eq $this.Deny -or $_.Deny -eq $this.Deny) -and
                    (Compare-Object -ReferenceObject $_.AccessRights.Replace(' ', '').Split(',') -DifferenceObject $this.AccessRights).Count -eq 0
                } | Select-Object -First 1

                if ($null -eq $permission)
                {
                    Write-Verbose -Message "Permission for mailbox {$($this.Identity)} do not exist."
                    return $this.AsResult($nullResult)
                }

                $userInfo = (Get-User -Identity $permission.Identity).UserPrincipalName
            }
            else
            {
                $permission = $this.ExportedInstance
                $userInfo = $this.ResourceCache['UsersCache'][$permission.Identity]
            }

            $result = @{
                Identity        = $userInfo
                AccessRights    = [System.String[]]$permission.AccessRights.Replace(' ', '').Split(',')
                InheritanceType = $permission.InheritanceType
                Owner           = $permission.Owner
                User            = $permission.User
                Deny            = [Boolean]$permission.Deny
                Ensure          = 'Present'
            }

            Write-Verbose -Message "Found the Exchange Online Mailbox Permission with Identity {$($this.Identity)}, User {$($this.User)} and InheritanceType {$($this.InheritanceType)}"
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

        Write-Verbose -Message "Setting configuration of the Exchange Online Mailbox Permission with Identity {$($this.Identity)}, User {$($this.User)} and InheritanceType {$($this.InheritanceType)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentValues = $this.Get().ToHashtable()
        $instanceParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Exchange Online Mailbox Permission with Identity {$($this.Identity)}, User {$($this.User)} and InheritanceType {$($this.InheritanceType)}"
            Add-MailboxPermission @instanceParams | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Removing permission for user {$($this.User)} on Mailbox {$($this.Identity)}"
            Remove-MailboxPermission @instanceParams -Confirm:$false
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

        $ConnectionMode = $this.Connect('ExchangeOnline')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array]$mailboxes = Get-M365DSCExportCachedCollection -Collection 'exoMailboxes' -Filter $this.Filter
            if ($mailboxes.Count -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1
            if ($null -eq $this.ResourceCache['UsersCache'])
            {
                $this.ResourceCache['UsersCache'] = [System.Collections.Generic.Dictionary[System.String, System.String]]::new()
                [array]$exoUsers = Get-M365DSCExportCachedCollection -Collection 'exoUsers'
                foreach ($exoUser in $exoUsers)
                {
                    $this.ResourceCache['UsersCache'][$exoUser.Identity] = $exoUser.UserPrincipalName
                }
            }

            $permissionsByMailbox = @{}
            if ($mailboxes.Count -gt 0)
            {
                $allPermissions = $mailboxes.UserPrincipalName | Get-EXOMailboxPermission -ErrorAction SilentlyContinue
                foreach ($mailboxPermission in $allPermissions)
                {
                    $permissionsByMailbox[[System.String]$mailboxPermission.Identity] += @($mailboxPermission)
                }
            }

            foreach ($mailbox in $mailboxes)
            {
                Write-M365DSCHost -Message "    |---[$i/$($mailboxes.Count)] $($mailbox.UserPrincipalName)" -DeferWrite

                [Array]$permissions = $permissionsByMailbox[[System.String]$mailbox.Identity]
                if ($permissions.Count -eq 0)
                {
                    [Array]$permissions = Invoke-M365DSCCommand -ScriptBlock { Get-MailboxPermission -Identity $mailbox.UserPrincipalName -ErrorAction Stop } -SuppressNotFoundError
                }

                $j = 1
                Write-M365DSCHost -Message "`r`n" -DeferWrite
                foreach ($permission in $permissions)
                {
                    Write-M365DSCHost -Message "        |---[$j/$($permissions.Count)] $($permission.Identity)" -DeferWrite
                    $Params = @{
                        Identity        = $mailbox.UserPrincipalName
                        AccessRights    = [System.String[]]($permission.AccessRights.Replace(' ', '').Split(',') | Where-Object -FilterScript { $_ -ne 'SendAs' }) # ignore SendAs permissions since they are not supported by *-MailboxPermission cmdlets
                        InheritanceType = $permission.InheritanceType
                        User            = $permission.User
                    }

                    $this.ExportedInstance = $permission
                    $Results = $this.GetForExport($Params)
                    if ($Results -is [System.Collections.Hashtable] -and $Results.Count -gt 1)
                    {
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
                    $j++
                }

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
