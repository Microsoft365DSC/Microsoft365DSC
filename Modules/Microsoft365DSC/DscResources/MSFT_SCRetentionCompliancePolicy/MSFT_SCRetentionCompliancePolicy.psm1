using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCRetentionCompliancePolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies the unique name of the retention policy.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this policy should exist or not.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('The AdaptiveScopeLocation parameter specifies the names of the adaptive scopes the policy applies to. An adaptive policy cannot use any other location, and a policy cannot switch between adaptive and static locations.')]
    [System.String[]] $AdaptiveScopeLocation

    [DscProperty()]
    [System.ComponentModel.Description('The Applications parameter specifies the workloads the policy applies to, in the format <LocationType>:<Workload>, for example User:Exchange. Adaptive scopes of the User or Group location type require it.')]
    [System.String[]] $Applications

    [DscProperty()]
    [System.ComponentModel.Description('The Comment parameter specifies an optional comment.')]
    [System.String] $Comment

    [DscProperty()]
    [System.ComponentModel.Description('Determines if the policy is enabled or not.')]
    [System.Nullable[System.Boolean]] $Enabled

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeLocation parameter specifies the mailboxes to include.')]
    [System.String[]] $ExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the mailboxes to remove from the list of excluded mailboxes when you use the value All for the ExchangeLocation parameter')]
    [System.String[]] $ExchangeLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The ModernGroupLocation parameter specifies the Office 365 groups to include in the policy.')]
    [System.String[]] $ModernGroupLocation

    [DscProperty()]
    [System.ComponentModel.Description('The ModernGroupLocationException parameter specifies the Office 365 groups to exclude when you''re using the value All for the ModernGroupLocation parameter.')]
    [System.String[]] $ModernGroupLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveLocation parameter specifies the OneDrive for Business sites to include. You identify the site by its URL value, or you can use the value All to include all sites.')]
    [System.String[]] $OneDriveLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the OneDrive for Business sites to exclude when you use the value All for the OneDriveLocation parameter. You identify the site by its URL value.')]
    [System.String[]] $OneDriveLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The PublicFolderLocation parameter specifies that you want to include all public folders in the retention policy. You use the value All for this parameter.')]
    [System.String[]] $PublicFolderLocation

    [DscProperty()]
    [System.ComponentModel.Description('The RestrictiveRetention parameter specifies whether Preservation Lock is enabled for the policy.')]
    [System.Nullable[System.Boolean]] $RestrictiveRetention

    [DscProperty()]
    [System.ComponentModel.Description('The SharePointLocation parameter specifies the SharePoint Online sites to include. You identify the site by its URL value, or you can use the value All to include all sites.')]
    [System.String[]] $SharePointLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the SharePoint Online sites to exclude when you use the value All for the SharePointLocation parameter. You identify the site by its URL value.')]
    [System.String[]] $SharePointLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The SkypeLocation parameter specifies the Skype for Business Online users to include in the policy.')]
    [System.String[]] $SkypeLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter is reserved for internal Microsoft use.')]
    [System.String[]] $SkypeLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The TeamsChannelLocation parameter specifies the Teams Channel to include in the policy. If the service refuses a new policy, use SCAppRetentionCompliancePolicy with the application Group:MicrosoftTeams.')]
    [System.String[]] $TeamsChannelLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the SharePoint Online sites to exclude when you use the value All for the TeamsChannelLocation parameter. You identify the site by its URL value.')]
    [System.String[]] $TeamsChannelLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The TeamsChatLocation parameter specifies the Teams Chat to include in the policy. If the service refuses a new policy, use SCAppRetentionCompliancePolicy with the application User:TeamsChatUserInteractions.')]
    [System.String[]] $TeamsChatLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the SharePoint Online sites to exclude when you use the value All for the TeamsChatLocation parameter. You identify the site by its URL value.')]
    [System.String[]] $TeamsChatLocationException

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Exchange Global Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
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

    [SCRetentionCompliancePolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCRetentionCompliancePolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview Retention Compliance Policy with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $PolicyObject = Invoke-M365DSCCommand -ScriptBlock { Get-RetentionCompliancePolicy -Identity $this.Name -DistributionDetail -ErrorAction Stop } -SuppressNotFoundError

                if ($null -eq $PolicyObject -or $PolicyObject.Mode -eq 'PendingDeletion')
                {
                    Write-Verbose -Message "Could not find the Purview Retention Compliance Policy with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $PolicyObject = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Purview Retention Compliance Policy with Name {$($this.Name)}"

            $result = @{
                Ensure               = 'Present'
                Name                 = $PolicyObject.Name
                Comment              = $PolicyObject.Comment
                Enabled              = $PolicyObject.Enabled
                RestrictiveRetention = $PolicyObject.RestrictiveRetention
            }

            $locationNames = $this.GetLocationNames()
            if ($PolicyObject.TeamsPolicy)
            {
                $locationNames = $this.GetTeamsLocationNames()
            }
            else
            {
                if ($PolicyObject.AdaptiveScopeLocation.Count -gt 0)
                {
                    $result.AdaptiveScopeLocation = [System.String[]]$PolicyObject.AdaptiveScopeLocation.Name
                }
                if ($PolicyObject.Applications.Count -gt 0)
                {
                    $result.Applications = [System.String[]]$PolicyObject.Applications
                }
            }
            foreach ($locationName in $locationNames)
            {
                $result.Add($locationName, (Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.$locationName.Name -ElementType ([System.String])))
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

        $staticLocations = @(
            $this.SharePointLocation, $this.ExchangeLocation, $this.OneDriveLocation, $this.SkypeLocation,
            $this.PublicFolderLocation, $this.ModernGroupLocation, $this.TeamsChannelLocation, $this.TeamsChatLocation
        ) | Where-Object -FilterScript { $null -ne $_ }
        $isAdaptive = @($this.AdaptiveScopeLocation | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) }).Count -gt 0

        if (-not $isAdaptive -and @($staticLocations).Count -eq 0 -and $this.Ensure -eq 'Present')
        {
            throw 'You need to specify at least one Location for this Policy.'
        }

        if ($isAdaptive -and @($staticLocations).Count -gt 0)
        {
            throw "Retention Compliance Policy {$($this.Name)} cannot combine AdaptiveScopeLocation with static locations."
        }

        if ($null -ne $this.SkypeLocation -and $this.SkypeLocation -eq 'all')
        {
            throw 'Skype Location must be a any value that uniquely identifies the user.Ex Name, email address, GUID'
        }

        Write-Verbose -Message "Setting configuration of the Purview Retention Compliance Policy with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentPolicy = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Present' -and
            $isAdaptive -ne (@($CurrentPolicy.AdaptiveScopeLocation | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) }).Count -gt 0))
        {
            throw "Retention Compliance Policy {$($this.Name)} cannot switch between adaptive and static locations. Remove the policy and create it again instead."
        }

        $isTeamsBased = $false
        if ($null -eq $this.TeamsChannelLocation -and $null -eq $this.TeamsChatLocation)
        {
            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $CreationParams.Remove('Name')
            $CreationParams.Add('Identity', $this.Name)
            $CreationParams.Remove('TeamsChannelLocation')
            $CreationParams.Remove('TeamsChannelLocationException')
            $CreationParams.Remove('TeamsChatLocation')
            $CreationParams.Remove('TeamsChatLocationException')

            if ($CurrentPolicy.Ensure -eq 'Present')
            {
                $locationNames = $this.GetLocationNames()
                if ($isAdaptive)
                {
                    $locationNames += 'AdaptiveScopeLocation'
                }
                Update-M365DSCLocationParameter -Parameters $CreationParams `
                    -CurrentValues $CurrentPolicy `
                    -DesiredValues $this `
                    -LocationNames $locationNames
            }
        }
        else
        {
            $isTeamsBased = $true
            Write-Verbose -Message "Policy $($this.Name) is a Teams Policy"
            $CreationParams = @{
                Identity = $this.Name
            }

            foreach ($propertyName in @('Comment', 'Enabled', 'RestrictiveRetention') + $this.GetTeamsLocationNames())
            {
                if ($null -ne $this.$propertyName)
                {
                    $CreationParams.Add($propertyName, $this.$propertyName)
                }
            }

            if ($CurrentPolicy.Ensure -eq 'Present')
            {
                Update-M365DSCLocationParameter -Parameters $CreationParams `
                    -CurrentValues $CurrentPolicy `
                    -DesiredValues $this `
                    -LocationNames $this.GetTeamsLocationNames()
            }
        }
        if ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview Retention Compliance Policy with Name {$($this.Name)}"
            $pendingPolicy = Invoke-M365DSCCommand -ScriptBlock { Get-RetentionCompliancePolicy -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError
            if ($null -ne $pendingPolicy -and "$($pendingPolicy.Mode)" -eq 'PendingDeletion')
            {
                Write-Verbose -Message "Completing the pending deletion of the Retention Compliance Policy {$($this.Name)}"
                $this.CompleteDeletion($pendingPolicy.Guid)
            }

            $CreationParams.Add('Name', $this.Name)
            $CreationParams.Remove('Identity') | Out-Null
            Write-Verbose -Message "Creating new Retention Compliance Policy $($this.Name) with values: $(Convert-M365DscHashtableToString -Hashtable $CreationParams)"
            for ($attempt = 1; $attempt -le 10; $attempt++)
            {
                try
                {
                    New-RetentionCompliancePolicy @CreationParams -ErrorAction Stop
                    break
                }
                catch
                {
                    if ($_.Exception.Message -like '*failed to be deployed*')
                    {
                        Write-Warning -Message "The creation succeeded, but the policy failed to be deployed. The service retries the deployment later. $($_.Exception.Message)"
                        break
                    }

                    if ($_.Exception.Message -notlike '*already exists in scenario*' -or $attempt -eq 10)
                    {
                        throw
                    }

                    Write-Verbose -Message "The deletion of the previous policy is still in progress. Waiting 30 seconds for a maximum of 300 seconds (5 minutes). Total time waited so far {$($attempt * 30) seconds}"
                    Start-Sleep -Seconds 30
                }
            }
        }
        elseif ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview Retention Compliance Policy with Name {$($this.Name)}"
            if ($isTeamsBased)
            {
                $CreationParams.Remove('RestrictiveRetention') | Out-Null
            }

            Write-Verbose -Message "Updating Policy with values: $(Convert-M365DscHashtableToString -Hashtable $CreationParams)"
            $success = $false
            $retries = 1
            while (!$success -and $retries -le 10)
            {
                try
                {
                    Set-RetentionCompliancePolicy @CreationParams -Force -ErrorAction Stop
                    $success = $true
                }
                catch
                {
                    if ($_.Exception.Message -like '*failed to be deployed*')
                    {
                        Write-Warning -Message "The update succeeded, but the policy failed to be deployed. The service retries the deployment later. $($_.Exception.Message)"
                        $success = $true
                    }
                    elseif ($_.Exception.Message -like '*are being deployed. Once deployed, additional actions can be performed*' -and $retries -lt 10)
                    {
                        Write-Verbose -Message "The policy has pending changes being deployed. Waiting 30 seconds for a maximum of 300 seconds (5 minutes). Total time waited so far {$($retries * 30) seconds}"
                        Start-Sleep -Seconds 30
                    }
                    else
                    {
                        throw
                    }
                }
                $retries++
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Purview Retention Compliance Policy with Name {$($this.Name)}"
            $success = $false
            $retries = 1
            while (!$success -and $retries -le 10)
            {
                try
                {
                    Remove-RetentionCompliancePolicy -Identity $this.Name -Confirm:$false -ErrorAction Stop
                    $success = $true
                }
                catch
                {
                    if ($_.Exception.Message -like '*failed to be deployed*')
                    {
                        Write-Warning -Message "The removal succeeded, but the policy failed to be deployed. The service retries the deployment later. $($_.Exception.Message)"
                        $success = $true
                    }
                    elseif ($_.Exception.Message -like '*are being deployed. Once deployed, additional actions can be performed*' -and $retries -lt 10)
                    {
                        Write-Verbose -Message "The policy has pending changes being deployed. Waiting 30 seconds for a maximum of 300 seconds (5 minutes). Total time waited so far {$($retries * 30) seconds}"
                        Start-Sleep -Seconds 30
                    }
                    else
                    {
                        throw
                    }
                }
                $retries++
            }

            $this.CompleteDeletion($this.Name)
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

        $ConnectionMode = $this.Connect('SecurityComplianceCenter')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array]$policies = @(Get-RetentionCompliancePolicy -DistributionDetail -ErrorAction Stop | Where-Object -FilterScript { $_.Mode -ne 'PendingDeletion' })

            $i = 1
            if ($policies.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            $dscContent = [System.Text.StringBuilder]::new()
            foreach ($policy in $policies)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($policies.Length)] $($policy.Name)" -DeferWrite

                $this.ExportedInstance = $policy
                $Results = $this.GetForExport(@{ Name = $policy.Name })
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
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

    hidden [void] CompleteDeletion([System.String] $Identity)
    {
        for ($attempt = 1; $attempt -le 10; $attempt++)
        {
            try
            {
                Remove-RetentionCompliancePolicy -Identity $Identity -ForceDeletion -Confirm:$false -ErrorAction Stop
                return
            }
            catch
            {
                if ($_.Exception.Message -like '*failed to be deployed*')
                {
                    Write-Warning -Message "The deletion succeeded, but the policy failed to be deployed. The service retries the deployment later. $($_.Exception.Message)"
                    return
                }

                if ($_.Exception.Message -notlike '*are being deployed. Once deployed, additional actions can be performed*' -or $attempt -eq 10)
                {
                    throw
                }

                Write-Verbose -Message "The policy has pending changes being deployed. Waiting 30 seconds for a maximum of 300 seconds (5 minutes). Total time waited so far {$($attempt * 30) seconds}"
                Start-Sleep -Seconds 30
            }
        }
    }

    hidden [System.String[]] GetLocationNames()
    {
        return @(
            'ExchangeLocation'
            'ModernGroupLocation'
            'OneDriveLocation'
            'PublicFolderLocation'
            'SharePointLocation'
            'SkypeLocation'
            'ExchangeLocationException'
            'ModernGroupLocationException'
            'OneDriveLocationException'
            'SharePointLocationException'
            'SkypeLocationException'
        )
    }

    hidden [System.String[]] GetTeamsLocationNames()
    {
        return @(
            'TeamsChannelLocation'
            'TeamsChatLocation'
            'TeamsChannelLocationException'
            'TeamsChatLocationException'
        )
    }
}
