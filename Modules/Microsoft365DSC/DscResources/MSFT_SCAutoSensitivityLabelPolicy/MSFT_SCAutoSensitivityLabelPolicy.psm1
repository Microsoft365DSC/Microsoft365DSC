using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCAutoSensitivityLabelPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies the unique name for the sensitivity label. The maximum length is 64 characters. If the value contains spaces, enclose the value in quotation marks.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this label policy should exist or not.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('The Comment parameter specifies an optional comment.')]
    [System.String] $Comment

    [DscProperty()]
    [System.ComponentModel.Description('The ApplySensitivityLabel parameter specifies the label to use for the auto label policy.')]
    [System.String] $ApplySensitivityLabel

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeSender parameter specifies which senders to include in the policy.')]
    [System.String[]] $ExchangeSender

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeSenderException parameter specifies which senders to exclude in the policy.')]
    [System.String[]] $ExchangeSenderException

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeSenderMemberOf parameter specifies the distribution groups, mail-enabled security groups, or dynamic distribution groups to include in the auto-labeling policy.')]
    [System.String[]] $ExchangeSenderMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('he ExchangeSenderMemberOf parameter specifies the distribution groups, mail-enabled security groups, or dynamic distribution groups to exclude from the auto-labeling policy.')]
    [System.String[]] $ExchangeSenderMemberOfException

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeSender parameter specifies which senders to include in the policy.')]
    [System.String[]] $ExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('This AddExchangeLocation parameter specifies new Exchange locations to be added to the policy without affecting the existing ones.')]
    [System.String[]] $AddExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveExchangeLocation parameter removes locations on Exchange from the policy.')]
    [System.String[]] $RemoveExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('The ExternalMailRightsManagementOwner parameter specifies the email address of a user mailbox that''s used to encrypt incoming email messages from external senders using RMS. This parameter works only on Exchange locations, and the policy must apply a label that has an encryption action.')]
    [System.String] $ExternalMailRightsManagementOwner

    [DscProperty()]
    [System.ComponentModel.Description('The Mode parameter specifies the action and notification level of the auto-labeling policy.')]
    [ValidateSet('Enable', 'Disable', 'TestWithNotifications', 'TestWithoutNotifications')]
    [System.String] $Mode

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveLocation parameter specifies the OneDrive for Business sites to include. You identify the site by its URL value, or you can use the value.')]
    [System.String[]] $OneDriveLocation

    [DscProperty()]
    [System.ComponentModel.Description('The AddOneDriveLocation parameter specifies the OneDrive for Business sites to add to the list of included sites when you aren''t using the value All for the OneDriveLocation parameter.')]
    [System.String[]] $AddOneDriveLocation

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveOneDriveLocation parameter specifies the OneDrive for Business sites to remove from the list of included sites when you aren''t using the value All for the OneDriveLocation parameter.')]
    [System.String[]] $RemoveOneDriveLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the OneDrive for Business sites to exclude when you use the value All for the OneDriveLocation parameter.')]
    [System.String[]] $AddOneDriveLocationException

    [DscProperty()]
    [System.ComponentModel.Description('This RemoveOneDriveLocationException parameter specifies the OneDrive for Business sites to remove from the list of excluded sites when you use the value All for the OneDriveLocation parameter.')]
    [System.String[]] $RemoveOneDriveLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The AddOneDriveLocationException parameter specifies the OneDrive for Business sites to add to the list of excluded sites when you use the value All for the OneDriveLocation parameter.')]
    [System.String[]] $OneDriveLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveSharedBy parameter specifies the users to include in the policy (the sites of the OneDrive user accounts are included in the policy). You identify the users by UPN. You can''t use this parameter with the ExceptIfOneDriveSharedBy parameter.')]
    [System.String[]] $OneDriveSharedBy

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfOneDriveSharedBy parameter specifies the users to exclude from the policy (the sites of the OneDrive user accounts are included in the policy). You identify the users by UPN. You can''t use this parameter with the OneDriveSharedBy parameter.')]
    [System.String[]] $ExceptIfOneDriveSharedBy

    [DscProperty()]
    [System.ComponentModel.Description('The Priority parameter specifies the priority of the policy. The highest priority policy will take action over lower priority policies if two policies are applicable for a file.')]
    [System.Nullable[System.UInt32]] $Priority

    [DscProperty()]
    [System.ComponentModel.Description('The SharePointLocation parameter specifies the SharePoint Online sites to include. You identify the site by its URL value, or you can use the value All to include all sites.')]
    [System.String[]] $SharePointLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the SharePoint Online sites to exclude when you use the value All for the SharePointLocation parameter.')]
    [System.String[]] $SharePointLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The AddSharePointLocation parameter specifies the SharePoint Online sites to add to the list of included sites when you aren''t using the value All for the SharePointLocation parameter.')]
    [System.String[]] $AddSharePointLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveSharePointLocationException parameter specifies the SharePoint Online sites to remove from the list of excluded sites when you use the value All for the SharePointLocation parameter.')]
    [System.String[]] $RemoveSharePointLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The AddSharePointLocation parameter specifies the SharePoint Online sites to add to the list of included sites when you aren''t using the value All for the SharePointLocation parameter.')]
    [System.String[]] $AddSharePointLocation

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveSharePointLocation parameter specifies the SharePoint Online sites to remove from the list of included sites when you aren''t using the value All for the SharePointLocation parameter.')]
    [System.String[]] $RemoveSharePointLocation

    [DscProperty()]
    [System.ComponentModel.Description('The OverwriteLabel parameter specifies whether to overwrite a manual label. Valid values are: $true: Overwrite the manual label. $false: Don''t overwrite the manual label. This value is the default. This parameter works only on Exchange locations. Requires ApplySensitivityLabelOverwriteWorkloads.')]
    [System.Nullable[System.Boolean]] $OverwriteLabel

    [DscProperty()]
    [System.ComponentModel.Description('The ApplySensitivityLabelOverwriteWorkloads parameter specifies the workloads where the policy overwrites an existing label. Valid values are: None, Exchange and ''Exchange, SharePoint, OneDriveForBusiness''. The value must be Exchange when OverwriteLabel is $true.')]
    [System.String] $ApplySensitivityLabelOverwriteWorkloads

    [DscProperty()]
    [System.ComponentModel.Description('The PolicyRBACScopes parameter specifies the administrative units to assign to the policy. A valid value is the display name or the Microsoft Entra ObjectID (GUID value) of the administrative unit.')]
    [System.String[]] $PolicyRBACScopes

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

    [SCAutoSensitivityLabelPolicy] Get()
    {
        Write-Verbose -Message "Getting configuration of the Purview Auto Sensitivity Label Policy with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                $this.AddTelemetry('Get')

                $nullReturn = @{
                    Ensure = 'Absent'
                    Name   = $this.Name
                }

                # There is a bug with the Get-AutoSensitivityLabelPolicy where if you get by Identity, the priority is an invalid number.
                # Threfore we get it by name.
                [array]$allPolicies = Invoke-M365DSCCommand -ScriptBlock { Get-M365DSCExportCachedCollection -Collection 'purviewAutoLabelPolicies' } -SuppressNotFoundError
                $policy = $allPolicies | Where-Object -Property Name -EQ -Value $this.Name

                if ($null -eq $policy -or $policy.Mode -eq 'PendingDeletion')
                {
                    Write-Verbose -Message "Could not find the Purview Auto Sensitivity Label Policy with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $policy = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Purview Auto Sensitivity Label Policy with Name {$($this.Name)}"

            $policyRBACScopesValue = @()
            if ($policy.PolicyRBACScopes.Count -gt 0)
            {
                $null = $this.Connect('MicrosoftGraph')
                $policyRBACScopesValue = Resolve-M365DSCAdministrativeUnitName -CurrentValues $policy.PolicyRBACScopes -DesiredValues $this.PolicyRBACScopes
            }

            $result = @{
                Name                                    = $policy.Name
                Comment                                 = $policy.Comment
                ApplySensitivityLabel                   = $policy.ApplySensitivityLabel
                ApplySensitivityLabelOverwriteWorkloads = $policy.ApplySensitivityLabelOverwriteWorkloads
                Ensure                                  = 'Present'
                ExchangeSender                          = [SCAutoSensitivityLabelPolicy]::GetRecipientAddresses($policy.ExchangeSender)
                ExchangeSenderException                 = [SCAutoSensitivityLabelPolicy]::GetRecipientAddresses($policy.ExchangeSenderException)
                ExchangeSenderMemberOf                  = [SCAutoSensitivityLabelPolicy]::GetRecipientAddresses($policy.ExchangeSenderMemberOf)
                ExchangeSenderMemberOfException         = [SCAutoSensitivityLabelPolicy]::GetRecipientAddresses($policy.ExchangeSenderMemberOfException)
                ExchangeLocation                        = $policy.ExchangeLocation.Name
                AddExchangeLocation                     = $policy.AddExchangeLocation
                RemoveExchangeLocation                  = $policy.RemoveExchangeLocation
                ExternalMailRightsManagementOwner       = $policy.ExternalMailRightsManagementOwner
                Mode                                    = $policy.Mode
                OneDriveLocation                        = $policy.OneDriveLocation.Name
                AddOneDriveLocation                     = $policy.AddOneDriveLocation
                RemoveOneDriveLocation                  = $policy.RemoveOneDriveLocation
                OneDriveLocationException               = $policy.OneDriveLocationException.Name
                OneDriveSharedBy                        = [SCAutoSensitivityLabelPolicy]::GetRecipientAddresses($policy.OneDriveSharedBy)
                ExceptIfOneDriveSharedBy                = [SCAutoSensitivityLabelPolicy]::GetRecipientAddresses($policy.ExceptIfOneDriveSharedBy)
                AddOneDriveLocationException            = $policy.AddOneDriveLocationException.Name
                RemoveOneDriveLocationException         = $policy.RemoveOneDriveLocationException.Name
                OverwriteLabel                          = $policy.OverwriteLabel
                PolicyRBACScopes                        = $policyRBACScopesValue
                Priority                                = $policy.Priority
                SharePointLocation                      = $policy.SharePointLocation.Name
                SharePointLocationException             = $policy.SharePointLocationException.Name
                AddSharePointLocationException          = $policy.AddSharePointLocationException.Name
                RemoveSharePointLocationException       = $policy.RemoveSharePointLocationException.Name
                AddSharePointLocation                   = $policy.AddSharePointLocation
                RemoveSharePointLocation                = $policy.RemoveSharePointLocation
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
        Write-Verbose -Message "Setting configuration of the Purview Auto Sensitivity Label Policy with Name {$($this.Name)}"

        #region Telemetry
        $this.AddTelemetry('Set')
        #endregion

        $CurrentPolicy = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()

        if ($boundParameters.ContainsKey('SharePointLocation') -or $boundParameters.ContainsKey('OneDriveLocation'))
        {
            if ($boundParameters.ContainsKey('Mode') -eq $false)
            {
                Write-Verbose -Message 'SharePoint or OneDrive location has been specified. Setting Mode to TestWithoutNotifications.'
                $boundParameters.Add('Mode', 'TestWithoutNotifications')
            }
            elseif ($boundParameters.Mode -eq 'Enable')
            {
                Write-Verbose -Message 'SharePoint or OneDrive location has been specified. Changing Mode to TestWithoutNotifications.'
                $boundParameters.Mode = 'TestWithoutNotifications'
            }
        }

        if ($boundParameters.ContainsKey('ExternalMailRightsManagementOwner') -and [System.String]::IsNullOrEmpty($this.ExternalMailRightsManagementOwner))
        {
            $boundParameters.ExternalMailRightsManagementOwner = $null
        }

        if ($this.Ensure -eq 'Present' -and $boundParameters.ContainsKey('PolicyRBACScopes'))
        {
            $null = $this.Connect('MicrosoftGraph')
            $boundParameters.PolicyRBACScopes = Resolve-M365DSCAdministrativeUnitId -Values $this.PolicyRBACScopes
        }

        if ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview Auto Sensitivity Label Policy with Name {$($this.Name)}"

            $createParameters = $boundParameters
            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $createParameters

            # Remove parameters not used in New-LabelPolicy
            $CreationParams.Remove('AddExchangeLocation') | Out-Null
            $CreationParams.Remove('AddOneDriveLocation') | Out-Null
            $CreationParams.Remove('AddOneDriveLocationException') | Out-Null
            $CreationParams.Remove('AddSharePointLocation') | Out-Null
            $CreationParams.Remove('AddSharePointLocationException') | Out-Null
            $CreationParams.Remove('RemoveExchangeLocation') | Out-Null
            $CreationParams.Remove('RemoveOneDriveLocation') | Out-Null
            $CreationParams.Remove('RemoveOneDriveLocationException') | Out-Null
            $CreationParams.Remove('RemoveSharePointLocation') | Out-Null
            $CreationParams.Remove('RemoveSharePointLocationException') | Out-Null

            New-AutoSensitivityLabelPolicy @CreationParams

            Start-Sleep 5
            $SetParams = Remove-M365DSCAuthenticationParameter -BoundParameters $createParameters

            #Remove unused parameters for Set-Label cmdlet
            $SetParams.Remove('Name') | Out-Null
            $SetParams.Remove('ExchangeLocationException') | Out-Null
            $SetParams.Remove('ExchangeLocation') | Out-Null
            $SetParams.Remove('OneDriveLocation') | Out-Null
            $SetParams.Remove('OneDriveLocationException') | Out-Null
            $SetParams.Remove('SharePointLocation') | Out-Null
            $SetParams.Remove('SharePointLocationException') | Out-Null

            Set-AutoSensitivityLabelPolicy @SetParams -Identity $this.Name
        }
        elseif ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview Auto Sensitivity Label Policy with Name {$($this.Name)}"
            $updateParameters = $boundParameters
            $SetParams = Remove-M365DSCAuthenticationParameter -BoundParameters $updateParameters

            foreach ($locationName in @('ExchangeLocation', 'OneDriveLocation', 'OneDriveLocationException', 'SharePointLocation', 'SharePointLocationException'))
            {
                if (-not $SetParams.ContainsKey("Add$locationName") -and -not $SetParams.ContainsKey("Remove$locationName"))
                {
                    Update-M365DSCLocationParameter -Parameters $SetParams `
                        -CurrentValues $CurrentPolicy `
                        -DesiredValues $this `
                        -LocationNames $locationName
                }
            }

            #Remove unused parameters for Set-Label cmdlet
            $SetParams.Remove('Name') | Out-Null
            $SetParams.Remove('ExchangeLocationException') | Out-Null
            $SetParams.Remove('ExchangeLocation') | Out-Null
            $SetParams.Remove('OneDriveLocation') | Out-Null
            $SetParams.Remove('OneDriveLocationException') | Out-Null
            $SetParams.Remove('SharePointLocation') | Out-Null
            $SetParams.Remove('SharePointLocationException') | Out-Null

            Set-AutoSensitivityLabelPolicy @SetParams -Identity $this.Name
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            # If the label exists and it shouldn't, simply remove it;Need to force deletoion
            Write-Verbose -Message "Removing the Purview Auto Sensitivity Label Policy with Name {$($this.Name)}"

            Remove-AutoSensitivityLabelPolicy -Identity $this.Name -Confirm:$false
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        # Declared up front: assigned conditionally below, which class methods reject.
        $dscContent = $null
        $ConnectionMode = $this.Connect('SecurityComplianceCenter')

        #region Telemetry
        $this.AddTelemetry('Export')
        #endregion

        try
        {
            [array]$policies = Get-M365DSCExportCachedCollection -Collection 'purviewAutoLabelPolicies'

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1
            if ($policies.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($policy in $policies)
            {
                Write-M365DSCHost -Message "    |---[$i/$($policies.Count)] $($policy.Name)" -DeferWrite

                $this.ExportedInstance = $policy
                $Results = $this.GetForExport(@{ Name = $policy.Name })

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                $i++
            }
        }
        catch
        {
            if ($_.Exception.Message -like '*is not recognized as*name of a cmdlet*')
            {
                Write-M365DSCHost -Message "`r`n    $($Global:M365DSCEmojiYellowCircle) The current tenant is not registered for this feature."
                $this.SkipExport($_)
            }
            else
            {
                $this.LogError($_, 'Error during Export:')

                throw
            }
        }
        return $dscContent.ToString()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @(
                'AddExchangeLocation'
                'AddOneDriveLocation'
                'AddOneDriveLocationException'
                'AddSharePointLocation'
                'AddSharePointLocationException'
                'RemoveExchangeLocation'
                'RemoveOneDriveLocation'
                'RemoveOneDriveLocationException'
                'RemoveSharePointLocation'
                'RemoveSharePointLocationException'
            )
            CompareRules       = @(
                @{ Type = 'CustomCompare'; Name = 'SCAutoSensitivityLabelPolicy' }
            )
        }
    }

    hidden static [System.String[]] GetRecipientAddresses([System.Object] $Values)
    {
        $addresses = @()
        foreach ($value in @($Values))
        {
            if ($null -eq $value)
            {
                continue
            }

            if ($value -is [System.String] -and $value.TrimStart().StartsWith('{'))
            {
                $value = ConvertFrom-Json -InputObject $value
            }

            if ($value -is [System.String])
            {
                $addresses += $value
            }
            elseif (-not [System.String]::IsNullOrEmpty($value.PrimarySmtpAddress))
            {
                $addresses += [System.String] $value.PrimarySmtpAddress
            }
            elseif (-not [System.String]::IsNullOrEmpty($value.Name))
            {
                $addresses += [System.String] $value.Name
            }
        }

        return $addresses
    }
}
