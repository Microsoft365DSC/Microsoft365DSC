using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SHSpaceUser : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of the associated Services Hub space.')]
    [System.String] $SpaceName

    [DscProperty(Key)]
    [System.ComponentModel.Description('Email identifier for the user.')]
    [System.String] $Email

    [DscProperty()]
    [System.ComponentModel.Description('List of roles associated with the user. Accepted values are: CustomerActivityPagePermissionRole, HealthPermissionRole, InviteUsersPermissionRole, PlansPermissionRole, SharedFilesPermissionRole, SupportCasePermissionRole, TrainingManager, TrainingPermissionRole, WorkspaceAdministratorRole. Role Account manager,IncidentManagerUnified,CSMAdministrator, ContractSupportUser are read-only and inherited from the upstream system and cannot be modified.')]
    [System.String[]] $Roles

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

    [SHSpaceUser] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SHSpaceUser]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Services Hub Space User with SpaceName {$($this.SpaceName)} and Email {$($this.Email)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.email -ne $this.Email)
            {
                $null = $this.Connect('EngageHub')

                #Ensure the proper dependencies are installed in the current environment.
                Confirm-M365DSCDependencies

                #region Telemetry
                $this.AddTelemetry('Get')
                #endregion

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                Write-Verbose -Message "Retrieving space by name {$($this.SpaceName)}"
                $spacesUri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces'
                $response = Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $spacesUri -Method GET
                $space = $response.value | Where-Object -FilterScript { $_.name -eq $this.SpaceName }

                if ($space.Length -gt 1)
                {
                    throw "Multiple spaces with name {$($this.SpaceName)} were found"
                }
                elseif ($null -eq $space -or $space.Length -eq 0)
                {
                    return $this.AsResult($nullResult)
                }

                $usersUri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces/' + $space.spaceId + '/users'
                $response = Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $usersUri -Method GET
                $instance = $response.value | Where-Object -FilterScript { $_.email -eq $this.Email }

                if ($instance.Length -gt 1)
                {
                    throw "Multiple users with email {$($this.Email)} were found."
                }
                elseif ($null -eq $instance)
                {
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Services Hub Space User with SpaceName {$($this.SpaceName)} and Email {$($this.Email)}"
            $results = @{
                SpaceName = $this.SpaceName
                Email     = $instance.email
                Roles     = $instance.roles
                Ensure    = 'Present'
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
        $user = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Services Hub Space User with SpaceName {$($this.SpaceName)} and Email {$($this.Email)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        Write-Verbose -Message "Retrieving space by name {$($this.SpaceName)}"
        $spacesUri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces'
        $response = Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $spacesUri -Method GET
        $space = $response.value | Where-Object -FilterScript { $_.name -eq $this.SpaceName }

        if ($currentInstance.Ensure -eq 'Present')
        {
            $usersUri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces/' + $space.spaceId + '/users'
            $response = Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $usersUri -Method GET
            $user = $response.value | Where-Object -FilterScript { $_.email -eq $this.Email }
        }

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Services Hub Space User with SpaceName {$($this.SpaceName)} and Email {$($this.Email)}"
            $body = @{
                email = $this.Email
                roles = $this.Roles
            }

            $uri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces/' + $space.spaceId + '/users'
            Write-Verbose -Message "POST request to {$uri}:`r`n$(ConvertTo-Json $body -Depth 5)"
            Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $uri `
                -Method POST `
                -Body $body
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Services Hub Space User with SpaceName {$($this.SpaceName)} and Email {$($this.Email)}"
            $body = @{
                roles = $this.Roles
                email = $this.Email
            }

            $uri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces/' + $space.spaceId + '/users/' + $user.id
            Write-Verbose -Message "PATCH request to {$uri}:`r`n$(ConvertTo-Json $body -Depth 5)"
            Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $uri `
                -Method PATCH `
                -Body $body
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Services Hub Space User with SpaceName {$($this.SpaceName)} and Email {$($this.Email)}"
            $uri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces/' + $space.spaceId + '/users/' + $user.id
            Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $uri `
                -Method DELETE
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

        $ConnectionMode = $this.Connect('EngageHub')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $spacesUri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces'
            $response = Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $spacesUri -Method GET
            $spaces = $response.value

            $dscContent = [System.Text.StringBuilder]::new()
            if ($spaces.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            $j = 1
            foreach ($space in $spaces)
            {
                Write-M365DSCHost -Message "    |---[$j/$($spaces.Count)] $($space.name)" -DeferWrite

                $usersUri = (Get-MSCloudLoginConnectionProfile -Workload EngageHub).APIUrl + '/spaces/' + $space.spaceId + '/users'
                $response = Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri $usersUri -Method GET
                $users = $response.value

                if ($users.Length -eq 0)
                {
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
                else
                {
                    Write-M365DSCHost -Message "`r`n" -DeferWrite
                }

                $i = 1
                foreach ($user in $users)
                {
                    Write-M365DSCHost -Message "        |---[$i/$($users.Count)] $($user.email)" -DeferWrite
                    $params = @{
                        SpaceName = $space.name
                        Email     = $user.email
                    }

                    $this.ExportedInstance = $user
                    $Results = $this.GetForExport($Params)
                    $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                        -ConnectionMode $ConnectionMode `
                        -ModulePath $this.GetModulePath() `
                        -Results $Results `
                        -Credential $this.Credential
                    [void]$dscContent.Append($currentDSCBlock)
                    Save-M365DSCPartialExport -Content $currentDSCBlock `
                        -FileName $Global:PartialExportFileName
                    $i++
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
                $j++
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
