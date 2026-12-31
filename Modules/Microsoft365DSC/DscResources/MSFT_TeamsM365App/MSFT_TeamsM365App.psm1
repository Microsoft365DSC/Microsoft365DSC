using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsM365App : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Application ID of Microsoft Teams app.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The state of the app in the tenant.')]
    [System.Nullable[System.Boolean]] $IsBlocked

    [DscProperty()]
    [System.ComponentModel.Description('App availability type.')]
    [ValidateSet('Everyone', 'UsersAndGroups', 'NoOne')]
    [System.String] $AssignmentType

    [DscProperty()]
    [System.ComponentModel.Description('List of all the users for whom the app is enabled or disabled.')]
    [System.String[]] $Users

    [DscProperty()]
    [System.ComponentModel.Description('List of all the groups for whom the app is enabled or disabled.')]
    [System.String[]] $Groups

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

    [TeamsM365App] Get()
    {
        $nullResult = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsM365App]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams M365 App with Id {$($this.Id)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftTeams')

                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = @{
                    Id = $this.Id
                }
                $instance = Invoke-M365DSCCommand -ScriptBlock { Get-M365TeamsApp -Id $this.Id -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams M365 App with Id {$($this.Id)}"
                return $this.AsResult($nullResult)
            }

            $usersValue = @()
            if ($null -ne $instance.AvailableTo.Users)
            {
                foreach ($userEntry in $instance.AvailableTo.Users)
                {
                    $userName = Get-M365DSCUserPrincipalNameById -UserId $userEntry.Id
                    if ($null -ne $userName)
                    {
                        $usersValue += $userName
                    }
                }
            }

            $groupsValue = @()
            if ($null -ne $instance.AvailableTo.Groups)
            {
                foreach ($groupEntry in $instance.AvailableTo.Groups)
                {
                    $groupName = Get-M365DSCGroupDisplayNameById -GroupId $groupEntry.Id
                    if ($null -ne $groupName)
                    {
                        $groupsValue += $groupName
                    }
                }
            }

            Write-Verbose -Message "Found the Teams M365 App with Id {$($this.Id)}"
            $results = @{
                Id             = $instance.Id
                IsBlocked      = [Boolean]$instance.IsBlocked
                AssignmentType = $instance.AvailableTo.AssignmentType
                Users          = $usersValue
                Groups         = $groupsValue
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

        Write-Verbose -Message "Setting configuration of the Teams M365 App with Id {$($this.Id)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        Write-Verbose -Message "Updating {$($this.Id)}"

        if ($this.AssignmentType -eq 'UsersAndGroups')
        {
            #region Users
            $usersDelta = Compare-Object -ReferenceObject $currentInstance.Users -DifferenceObject $this.Users
            $usersToAdd = @()
            $usersToRemove = @()
            foreach ($delta in $usersDelta)
            {
                if ($delta.SideIndicator -eq '<=')
                {
                    $userId = Get-M365DSCUserIdByPrincipalName -UserPrincipalName $delta.InputObject
                    if ($null -ne $userId)
                    {
                        $usersToRemove += $userId
                    }
                }
                elseif ($delta.SideIndicator -eq '=>')
                {
                    $userId = Get-M365DSCUserIdByPrincipalName -UserPrincipalName $delta.InputObject
                    if ($null -ne $userId)
                    {
                        $usersToAdd += $userId
                    }
                }
            }

            if ($usersToRemove.Length -gt 0)
            {
                Write-Verbose -Message "Removing Users Assignments for {$($usersToAdd)}"
                Update-M365TeamsApp -Id $this.Id `
                    -IsBlocked $this.IsBlocked `
                    -AppAssignmentType $this.AssignmentType `
                    -OperationType 'Remove' `
                    -Users $usersToRemove
            }

            if ($usersToAdd.Length -gt 0)
            {
                Write-Verbose -Message "Removing Users Assignments for {$($usersToAdd)}"
                Update-M365TeamsApp -Id $this.Id `
                    -IsBlocked $this.IsBlocked `
                    -AppAssignmentType $this.AssignmentType `
                    -OperationType 'Add' `
                    -Users $usersToAdd
            }
            #endregion

            #region Groups
            $groupsDelta = Compare-Object -ReferenceObject $currentInstance.Groups -DifferenceObject $this.Groups
            $groupsToAdd = @()
            $groupsToRemove = @()
            foreach ($delta in $groupsDelta)
            {
                if ($delta.SideIndicator -eq '<=')
                {
                    $groupId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $delta.InputObject
                    if ($null -ne $groupId)
                    {
                        $groupsToRemove += $groupId
                    }
                }
                elseif ($delta.SideIndicator -eq '=>')
                {
                    $groupId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $delta.InputObject
                    if ($null -ne $groupId)
                    {
                        $groupsToAdd += $groupId
                    }
                }
            }

            if ($groupsToRemove.Length -gt 0)
            {
                Write-Verbose -Message "Removing Group Assignments for {$($groupsToRemove)}"
                Update-M365TeamsApp -Id $this.Id `
                    -IsBlocked $this.IsBlocked `
                    -AppAssignmentType $this.AssignmentType `
                    -OperationType 'Remove' `
                    -Groups $groupsToRemove
            }

            if ($groupsToAdd.Length -gt 0)
            {
                Write-Verbose -Message "Adding Group Assignments for {$($groupsToAdd)}"
                Update-M365TeamsApp -Id $this.Id `
                    -IsBlocked $this.IsBlocked `
                    -AppAssignmentType $this.AssignmentType `
                    -OperationType 'Add' `
                    -Groups $groupsToAdd
            }
            #endregion
        }
        else
        {
            Write-Verbose -Message "Updating core settings for app {$($this.Id)}"
            Update-M365TeamsApp -Id $this.Id `
                -IsBlocked $this.IsBlocked `
                -AppAssignmentType $this.AssignmentType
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
            [array] $exportedInstances = @()
            try
            {
                [array] $exportedInstances = Get-AllM365TeamsApps -ErrorAction Stop
            }
            catch
            {
                Write-Verbose -Message $_
                $this.SkipExport($_)
            }

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($config in $exportedInstances)
            {
                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($config.Id)" -DeferWrite
                $params = @{
                    Id = $config.Id
                }

                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -RawResults $this.RawExportResults
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                $i++
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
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
