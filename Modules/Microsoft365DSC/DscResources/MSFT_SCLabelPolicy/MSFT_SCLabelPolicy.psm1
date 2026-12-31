using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCLabelPolicy : M365DSCResourceBase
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
    [System.ComponentModel.Description('The AdvancedSettings parameter enables client-specific features and capabilities on the sensitivity label. The settings that you configure with this parameter only affect apps that are designed for the setting.')]
    [MSFT_SCLabelSetting[]] $AdvancedSettings

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeLocation parameter specifies the mailboxes to include in the policy.')]
    [System.String[]] $ExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeLocationException parameter specifies the mailboxes to exclude when you use the value All for the ExchangeLocation parameter.')]
    [System.String[]] $ExchangeLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The ModernGroupLocation parameter specifies the Microsoft 365 Groups to include in the policy.')]
    [System.String[]] $ModernGroupLocation

    [DscProperty()]
    [System.ComponentModel.Description('The ModernGroupLocationException parameter specifies the Microsoft 365 Groups to exclude when you''re using the value All for the ModernGroupLocation parameter.')]
    [System.String[]] $ModernGroupLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The Labels parameter specifies the sensitivity labels that are associated with the policy. You can use any value that uniquely identifies the label.')]
    [System.String[]] $Labels

    [DscProperty()]
    [System.ComponentModel.Description('The AddExchangeLocation parameter specifies the mailboxes to add in the existing policy.')]
    [System.String[]] $AddExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('The AddExchangeLocationException parameter specifies the mailboxes to add to exclusions when you use the value All for the ExchangeLocation parameter.')]
    [System.String[]] $AddExchangeLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The AddModernGroupLocation parameter specifies the Microsoft 365 Groups to add to include the policy.')]
    [System.String[]] $AddModernGroupLocation

    [DscProperty()]
    [System.ComponentModel.Description('The AddModernGroupLocationException parameter specifies the Microsoft 365 Groups to add to exclusions when you''re using the value All for the ModernGroupLocation parameter.')]
    [System.String[]] $AddModernGroupLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The AddLabels parameter specifies the sensitivity labels to add to the policy. You can use any value that uniquely identifies the label.')]
    [System.String[]] $AddLabels

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveExchangeLocation parameter specifies the mailboxes to remove from the policy.')]
    [System.String[]] $RemoveExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveExchangeLocationException parameter specifies the mailboxes to remove when you use the value All for the ExchangeLocation parameter.')]
    [System.String[]] $RemoveExchangeLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveModernGroupLocation parameter specifies the Microsoft 365 Groups to remove from the policy.')]
    [System.String[]] $RemoveModernGroupLocation

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveModernGroupLocationException parameter specifies the Microsoft 365 Groups to remove from excluded values when you''re using the value All for the ModernGroupLocation parameter.')]
    [System.String[]] $RemoveModernGroupLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The RemoveLabels parameter specifies the sensitivity labels that are removed from the policy. You can use any value that uniquely identifies the label.')]
    [System.String[]] $RemoveLabels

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

    [SCLabelPolicy] Get()
    {
        $advancedSettingsValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCLabelPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview Label Policy with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                if ($this.GetBoundParameters().ContainsKey('Labels') -and `
                    ($this.GetBoundParameters().ContainsKey('AddLabels') -or $this.GetBoundParameters().ContainsKey('RemoveLabels')))
                {
                    throw 'You cannot use the Labels parameter and the AddLabels or RemoveLabels parameters at the same time.'
                }

                if ($this.GetBoundParameters().ContainsKey('AddLabels') -and $this.GetBoundParameters().ContainsKey('RemoveLabels'))
                {
                    # Check if AddLabels and RemoveLabels contain the same labels
                    [array]$diff = Compare-Object -ReferenceObject $this.AddLabels -DifferenceObject $this.RemoveLabels -ExcludeDifferent -IncludeEqual
                    if ($diff.Count -gt 0)
                    {
                        throw 'Parameters AddLabels and RemoveLabels cannot contain the same labels. Make sure labels are not present in both parameters.'
                    }
                }

                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                try
                {
                    $policy = Invoke-M365DSCCommand -ScriptBlock { Get-LabelPolicy -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError
                }
                catch
                {
                    throw $_
                }

                if ($null -eq $policy -or "$($policy.Mode)" -eq 'PendingDeletion')
                {
                    Write-Verbose -Message "Could not find the Purview Label Policy with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $policy = $this.ExportedInstance
            }

            if ($null -ne $policy.Settings)
            {
                Write-Verbose -Message 'Converting Settings'
                $advancedSettingsValue = $this.ConvertStringToAdvancedSettings($policy.Settings)
            }

            Write-Verbose -Message "Found the Purview Label Policy with Name {$($this.Name)}"

            $policyRBACScopesValue = @()
            if ($policy.PolicyRBACScopes.Count -gt 0)
            {
                $null = $this.Connect('MicrosoftGraph')
                $policyRBACScopesValue = Resolve-M365DSCAdministrativeUnitName -CurrentValues $policy.PolicyRBACScopes -DesiredValues $this.PolicyRBACScopes
            }

            $labelsValue = $policy.Labels
            if ($this.Labels.Count -gt 0 -and @($labelsValue | Where-Object -FilterScript { $_ -notin $this.Labels }).Count -gt 0)
            {
                # Purview adds and removes the group of a label together with the label.
                $labelGroups = @(Get-Label -ErrorAction Stop | Where-Object -Property IsLabelGroup -EQ $true).Name
                $labelsValue = @($labelsValue | Where-Object -FilterScript { $_ -in $this.Labels -or $_ -notin $labelGroups })
            }

            $exchangeLocationValue = $this.GetLocationIdentities($policy.ExchangeLocation)
            if ($policyRBACScopesValue.Count -gt 0 -and $this.ExchangeLocation.Count -gt 0 -and 'All' -notin $this.ExchangeLocation -and $exchangeLocationValue.Count -gt 1)
            {
                # Purview adds All to the mailboxes of a policy with administrative units.
                $exchangeLocationValue = @($exchangeLocationValue | Where-Object -FilterScript { $_ -ne 'All' })
            }

            $result = @{
                Name                         = $policy.Name
                Comment                      = $policy.Comment
                AdvancedSettings             = $advancedSettingsValue
                Ensure                       = 'Present'
                Labels                       = $labelsValue
                ExchangeLocation             = $exchangeLocationValue
                ExchangeLocationException    = $this.GetLocationIdentities($policy.ExchangeLocationException)
                ModernGroupLocation          = $this.GetLocationIdentities($policy.ModernGroupLocation)
                ModernGroupLocationException = $this.GetLocationIdentities($policy.ModernGroupLocationException)
                PolicyRBACScopes             = $policyRBACScopesValue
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

        Write-Verbose -Message "Setting configuration of the Purview Label Policy with Name {$($this.Name)}"

        if ($this.GetBoundParameters().ContainsKey('Labels') -and `
            ($this.GetBoundParameters().ContainsKey('AddLabels') -or $this.GetBoundParameters().ContainsKey('RemoveLabels')))
        {
            throw 'You cannot use the Labels parameter and the AddLabels or RemoveLabels parameters at the same time.'
        }

        if ($this.GetBoundParameters().ContainsKey('AddLabels') -and $this.GetBoundParameters().ContainsKey('RemoveLabels'))
        {
            # Check if AddLabels and RemoveLabels contain the same labels
            [array]$diff = Compare-Object -ReferenceObject $this.AddLabels -DifferenceObject $this.RemoveLabels -ExcludeDifferent -IncludeEqual
            if ($diff.Count -gt 0)
            {
                throw 'Parameters AddLabels and RemoveLabels cannot contain the same labels. Make sure labels are not present in both parameters.'
            }
        }

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentPolicy = $this.Get().ToHashtable()
        $boundParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        foreach ($locationProperty in @('ModernGroupLocation', 'ModernGroupLocationException', 'ExchangeLocation', 'ExchangeLocationException'))
        {
            if ($CurrentPolicy.Ensure -ne 'Present' -or -not $this.GetBoundParameters().ContainsKey($locationProperty))
            {
                continue
            }

            $desiredLocations = $this.GetBoundParameters()[$locationProperty]
            $currentLocations = $CurrentPolicy.$locationProperty

            [array]$diffs = Compare-Object `
                -ReferenceObject @($currentLocations | Where-Object { $null -ne $_ }) `
                -DifferenceObject @($desiredLocations | Where-Object { $null -ne $_ })
            if ($diffs.Count -gt 0)
            {
                $add = @()
                $remove = @()
                foreach ($diff in $diffs)
                {
                    if ($diff.SideIndicator -eq '<=')
                    {
                        Write-Verbose -Message "Removing $locationProperty $($diff.InputObject) from policy $($this.Name)."
                        $remove += $diff.InputObject
                    }
                    elseif ($diff.SideIndicator -eq '=>')
                    {
                        Write-Verbose -Message "Adding $locationProperty $($diff.InputObject) to policy $($this.Name)."
                        $add += $diff.InputObject
                    }
                }

                if ($add.Count -gt 0)
                {
                    $boundParams["Add$locationProperty"] = $add
                }

                if ($remove.Count -gt 0)
                {
                    $boundParams["Remove$locationProperty"] = $remove
                }
            }
            $boundParams.Remove($locationProperty) | Out-Null
        }

        if ($this.Ensure -eq 'Present')
        {
            $this.ResolveLocationIdentities($boundParams)

            if ($boundParams.ContainsKey('PolicyRBACScopes'))
            {
                $null = $this.Connect('MicrosoftGraph')
                $boundParams.PolicyRBACScopes = Resolve-M365DSCAdministrativeUnitId -Values $this.PolicyRBACScopes
            }
        }

        if ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview Label Policy with Name {$($this.Name)}"
            $CreationParams = $boundParams

            if ($this.GetBoundParameters().ContainsKey('AdvancedSettings'))
            {
                $advanced = $this.ConvertCIMToAdvancedSettings($this.AdvancedSettings)
                $CreationParams['AdvancedSettings'] = $advanced
            }

            if ($this.GetBoundParameters().ContainsKey('AddLabels'))
            {
                $CreationParams['Labels'] = $this.AddLabels
            }
            $CreationParams.Remove('AddLabels') | Out-Null
            $CreationParams.Remove('RemoveLabels') | Out-Null

            # Remove parameters not used in New-LabelPolicy
            $CreationParams.Remove('AddExchangeLocation') | Out-Null
            $CreationParams.Remove('AddExchangeLocationException') | Out-Null
            $CreationParams.Remove('AddModernGroupLocation') | Out-Null
            $CreationParams.Remove('AddModernGroupLocationException') | Out-Null
            $CreationParams.Remove('RemoveExchangeLocation') | Out-Null
            $CreationParams.Remove('RemoveExchangeLocationException') | Out-Null
            $CreationParams.Remove('RemoveModernGroupLocation') | Out-Null
            $CreationParams.Remove('RemoveModernGroupLocationException') | Out-Null

            try
            {
                New-LabelPolicy @CreationParams
            }
            catch
            {
                $this.LogError($_, "Error calling New-LabelPolicy for {$($this.Name)}:")
                throw
            }
            try
            {
                Start-Sleep 5
                Write-Verbose -Message "Updating Sensitivity label policy '$($this.Name)' settings."
                $SetParams = $boundParams

                if ($this.GetBoundParameters().ContainsKey('AdvancedSettings'))
                {
                    $advanced = $this.ConvertCIMToAdvancedSettings($this.AdvancedSettings)
                    $SetParams['AdvancedSettings'] = $advanced
                }

                #Remove unused parameters for Set-Label cmdlet
                $SetParams.Remove('Name') | Out-Null
                $SetParams.Remove('ExchangeLocationException') | Out-Null
                $SetParams.Remove('ExchangeLocation') | Out-Null
                $SetParams.Remove('ModernGroupLocation') | Out-Null
                $SetParams.Remove('ModernGroupLocationException') | Out-Null

                # Labels are already set during creation, removing parameters
                $SetParams.Remove('Labels') | Out-Null
                $SetParams.Remove('AddLabels') | Out-Null
                $SetParams.Remove('RemoveLabels') | Out-Null

                Set-LabelPolicy @SetParams -Identity $this.Name
            }
            catch
            {
                $this.LogError($_, "Error calling Set-LabelPolicy for {$($this.Name)}:")
                throw
            }
        }
        elseif ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview Label Policy with Name {$($this.Name)}"
            $SetParams = $boundParams

            if ($this.GetBoundParameters().ContainsKey('AdvancedSettings'))
            {
                $advanced = $this.ConvertCIMToAdvancedSettings($this.AdvancedSettings)
                $SetParams['AdvancedSettings'] = $advanced
            }

            if ($this.GetBoundParameters().ContainsKey('Labels'))
            {
                [array]$diffs = Compare-Object -ReferenceObject $CurrentPolicy.Labels -DifferenceObject $this.Labels
                if ($diffs.Count -gt 0)
                {
                    $add = @()
                    $remove = @()
                    foreach ($diff in $diffs)
                    {
                        if ($diff.SideIndicator -eq '<=')
                        {
                            Write-Verbose -Message "Removing label $($diff.InputObject) from policy $($this.Name)."
                            $remove += $diff.InputObject
                        }
                        elseif ($diff.SideIndicator -eq '=>')
                        {
                            Write-Verbose -Message "Adding label $($diff.InputObject) to policy $($this.Name)."
                            $add += $diff.InputObject
                        }
                    }

                    if ($add.Count -gt 0)
                    {
                        $SetParams['AddLabels'] = $add
                    }

                    if ($remove.Count -gt 0)
                    {
                        $SetParams['RemoveLabels'] = $remove
                    }
                }
                $SetParams.Remove('Labels') | Out-Null
            }

            #Remove unused parameters for Set-Label cmdlet
            $SetParams.Remove('Name') | Out-Null
            $SetParams.Remove('ExchangeLocationException') | Out-Null
            $SetParams.Remove('ExchangeLocation') | Out-Null
            $SetParams.Remove('ModernGroupLocation') | Out-Null
            $SetParams.Remove('ModernGroupLocationException') | Out-Null

            try
            {
                Set-LabelPolicy @SetParams -Identity $this.Name
            }
            catch
            {
                $this.LogError($_, "Error calling Set-LabelPolicy for {$($this.Name)}:")
                throw
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            # If the label exists and it shouldn't, simply remove it;Need to force deletoion
            Write-Verbose -Message "Removing the Purview Label Policy with Name {$($this.Name)}"

            try
            {
                Remove-LabelPolicy -Identity $this.Name -Confirm:$false
            }
            catch
            {
                $this.LogError($_, "Error calling Remove-LabelPolicy for {$($this.Name)}:")
                throw
            }
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'SecurityComplianceCenter'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-LabelPolicy -ErrorAction Stop -WarningAction Ignore
    }

    hidden [System.String[]] GetOmittedEmptyProperties()
    {
        return @('AdvancedSettings')
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @(
                'AddLabels',
                'AddExchangeLocation',
                'AddExchangeLocationException',
                'AddModernGroupLocation',
                'AddModernGroupLocationException',
                'RemoveLabels',
                'RemoveExchangeLocation',
                'RemoveExchangeLocationException',
                'RemoveModernGroupLocation',
                'RemoveModernGroupLocationException'
            )
            CompareRules       = @(
                @{ Type = 'CustomCompare'; Name = 'SCLabelPolicy' }
            )
        }
    }

    hidden [System.Object] ConvertCIMToAdvancedSettings([System.Object] $AdvancedSettings)
    {
        $entry = @{}
        $allLabels = $null
        foreach ($obj in $AdvancedSettings)
        {
            $settingsValues = ''
            if ($obj.Key -like '*defaultlabel*')
            {
                if ($obj.Value -ne 'None')
                {
                    if ($null -eq $allLabels)
                    {
                        $allLabels = @(Get-Label | Where-Object -Property IsLabelGroup -NE $true)
                    }
                    $matchingLabels = @($allLabels | Where-Object -FilterScript { $_.Name -eq $obj.Value -or $_.DisplayName -eq $obj.Value })
                    if ($matchingLabels.Count -eq 0)
                    {
                        throw "Label {$($obj.value)} doesn't exist. Please define the Sensitivy label first before trying to assign it to a policy."
                    }
                    if ($matchingLabels.Count -gt 1)
                    {
                        throw "Found $($matchingLabels.Count) labels with the name or display name {$($obj.Value)}. Use the name of the label instead."
                    }
                    $settingsValues = $matchingLabels[0].ImmutableId.ToString()
                }
                else
                {
                    $settingsValues = 'None'
                }
            }
            else
            {
                foreach ($objVal in $obj.Value)
                {
                    $settingsValues += $objVal
                    $settingsValues += ','
                }
            }
            $entry[$obj.Key] = $settingsValues.TrimEnd(',')
        }

        return $entry
    }

    hidden [System.Object[]] ConvertStringToAdvancedSettings([System.String[]] $AdvancedSettings)
    {
        $settings = @()
        $allLabels = $null
        foreach ($setting in $AdvancedSettings)
        {
            Write-Verbose -Message "SETTING: $setting"
            $settingString = $setting.Replace('[', '').Replace(']', '')
            $settingKey = $settingString.Split(',')[0]

            if ($settingKey -ne 'displayname')
            {
                $startPos = $settingString.IndexOf(',', 0) + 1
                $valueString = $settingString.Substring($startPos, $settingString.Length - $startPos).Trim()
                        $values = $null
                if ($valueString -like '*,*')
                {
                    $values = $valueString -split ','
                }
                else
                {
                    $values = $valueString
                }

                if ($settingKey -like '*defaultlabel*')
                {
                    if ($values -ne 'None')
                    {
                        if ($null -eq $allLabels)
                        {
                            $allLabels = @(Get-Label -ErrorAction SilentlyContinue | Where-Object -Property IsLabelGroup -NE $true)
                        }

                        $label = $allLabels | Where-Object -Property ImmutableId -EQ $values
                        if ($null -ne $label)
                        {
                            [System.String]$desiredValue = ($this.AdvancedSettings | Where-Object -Property Key -EQ $settingKey).Value
                            $matchingLabels = @($allLabels | Where-Object -FilterScript { $_.Name -eq $label.DisplayName -or $_.DisplayName -eq $label.DisplayName })
                            if ($desiredValue -in @($label.Name, $label.DisplayName))
                            {
                                $values = $desiredValue
                            }
                            elseif ($matchingLabels.Count -eq 1)
                            {
                                $values = $label.DisplayName
                            }
                            else
                            {
                                $values = $label.Name
                            }
                        }
                    }
                }

                $entry = [ordered]@{
                    Key   = $settingKey
                    Value = $values
                }
                $settings += $entry
            }
        }

        return $settings
    }

    # Returns the identities of policy locations: the Name, or the display name of a location
    # without a Name, such as a security group without an email address.
    hidden [System.String[]] GetLocationIdentities([System.Object[]] $Locations)
    {
        [System.String[]]$identities = @()
        foreach ($location in $Locations)
        {
            if (-not [System.String]::IsNullOrEmpty($location.Name))
            {
                $identities += $location.Name
            }
            elseif (-not [System.String]::IsNullOrEmpty($location.DisplayName))
            {
                $identities += $location.DisplayName
            }
            elseif (-not [System.String]::IsNullOrEmpty($location.ImmutableIdentity))
            {
                $identities += $location.ImmutableIdentity
            }
        }

        return $identities
    }

    # Replaces the group display names in the location parameters with the object IDs of the
    # groups. The cmdlets only accept an email address or an object ID.
    hidden [void] ResolveLocationIdentities([System.Collections.Hashtable] $Parameters)
    {
        foreach ($key in @($Parameters.Keys | Where-Object -FilterScript { $_ -like '*Location*' }))
        {
            $identities = @()
            foreach ($identity in $Parameters[$key])
            {
                $guid = [System.Guid]::Empty
                if ($identity -eq 'All' -or $identity -like '*@*' -or [System.Guid]::TryParse($identity, [ref]$guid))
                {
                    $identities += $identity
                    continue
                }

                if ($null -eq $this.ResourceCache['GroupIds'])
                {
                    $null = $this.Connect('MicrosoftGraph')
                    $this.ResourceCache['GroupIds'] = @{}
                }

                $groupIds = $this.ResourceCache['GroupIds']
                if (-not $groupIds.ContainsKey($identity))
                {
                    $filter = "displayName eq '$($identity -replace "'", "''")'"
                    $groups = @(Get-MgGroup -Filter $filter -Property Id -All -ErrorAction Stop)
                    if ($groups.Count -eq 0)
                    {
                        throw "Could not find a group with the display name '$identity' for $key in policy '$($this.Name)'."
                    }
                    if ($groups.Count -gt 1)
                    {
                        throw "Found $($groups.Count) groups with the display name '$identity' for $key in policy '$($this.Name)'. Use the object ID of the group instead."
                    }

                    Write-Verbose -Message "Resolved the group '$identity' to the object ID $($groups[0].Id)."
                    $groupIds[$identity] = $groups[0].Id
                }

                $identities += $groupIds[$identity]
            }

            $Parameters[$key] = $identities
        }
    }
}

class MSFT_SCLabelSetting
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Advanced settings key.')]
    [System.String] $Key

    [DscProperty()]
    [System.ComponentModel.Description('Advanced settings value.')]
    [System.String[]] $Value
}
