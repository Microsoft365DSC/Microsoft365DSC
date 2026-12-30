using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class O365SearchAndIntelligenceConfigurations : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Specifies the resource is a single instance, the value must be ''Yes''')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether or not Item Insights should be available for the organization.')]
    [System.Nullable[System.Boolean]] $ItemInsightsIsEnabledInOrganization

    [DscProperty()]
    [System.ComponentModel.Description('Specifies a single Azure AD Group for which Item Insights needs to be disabled.')]
    [System.String] $ItemInsightsDisabledForGroup

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether or not Meeting Insights should be available for the organization.')]
    [System.Nullable[System.Boolean]] $MeetingInsightsIsEnabledInOrganization

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether or not Person Insights should be available for the organization.')]
    [System.Nullable[System.Boolean]] $PersonInsightsIsEnabledInOrganization

    [DscProperty()]
    [System.ComponentModel.Description('Specifies a single Azure AD Group for which Person Insights needs to be disabled.')]
    [System.String] $PersonInsightsDisabledForGroup

    [DscProperty()]
    [System.ComponentModel.Description('true if insights of the specified type are enabled for the organization; false if insights of the specified type are disabled for all users without exceptions. The default value is true.')]
    [System.Nullable[System.Boolean]] $ContactInsightsIsEnabledInOrganization

    [DscProperty()]
    [System.ComponentModel.Description('The display name of a Microsoft Entra group, of which the specified type of insights are disabled for its members. The default value is null.')]
    [System.String] $ContactInsightsDisabledForGroup

    [DscProperty()]
    [System.ComponentModel.Description('When set to true, all users in the organization can access in a Microsoft app any Microsoft 365 data that the user has been authorized to access. The Microsoft app can be a Microsoft 365 app (for example, Excel, Outlook) or non-Microsoft 365 app (for example, Edge). The default is true. It is possible to disable this access for a subset of users in a Microsoft Entra security group, by specifying the group in the disabledForGroup property. When set to false, all users can access authorized Microsoft 365 data only in a Microsoft 365 app.')]
    [System.Nullable[System.Boolean]] $MicrosoftApplicationDataAccessIsEnabledForAllMicrosoftApplications

    [DscProperty()]
    [System.ComponentModel.Description('The display name of a Microsoft Entra security group for which the members are allowed to access Microsoft 365 data using only Microsoft 365 apps, but not other Microsoft apps such as Edge. This is only applicable if isEnabledForAllMicrosoftApplications is set to true.')]
    [System.String] $MicrosoftApplicationDataAccessDisabledForGroup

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

    [O365SearchAndIntelligenceConfigurations] Get()
    {
        $PersonInsights = $null
        $PersonInsightsDisabledForGroupValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [O365SearchAndIntelligenceConfigurations]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Microsoft 365 Search and Intelligence Configurations'

        try
        {
            $ConnectionMode = $this.Connect('ExchangeOnline')

            $ConnectionMode = $this.Connect('MicrosoftGraph')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $tenantIdValue = $this.TenantId
            if ($ConnectionMode -eq 'Credentials')
            {
                $tenantIdValue = $this.Credential.UserName.Split('@')[1]
            }

            $ItemInsights = Get-MgBetaOrganizationSettingItemInsight -OrganizationId $tenantIdValue
            $itemInsightsDisabledForGroupValue = $null
            if (-not [System.String]::IsNullOrEmpty($ItemInsights.DisabledForGroup))
            {
                $itemInsightsDisabledForGroupValue = Get-M365DSCGroupDisplayNameById -GroupId $ItemInsights.DisabledForGroup
            }

            try
            {
                $PersonInsights = Get-MgBetaOrganizationSettingPersonInsight -OrganizationId $tenantIdValue `
                    -ErrorAction Stop
                $PersonInsightsDisabledForGroupValue = $null
                if (-not [System.String]::IsNullOrEmpty($PersonInsights.DisabledForGroup))
                {
                    $PersonInsightsDisabledForGroupValue = Get-M365DSCGroupDisplayNameById -GroupId $PersonInsights.DisabledForGroup
                }
            }
            catch
            {
                if ($_.Exception.Message -eq "[BadRequest] : Resource not found for the segment 'peopleInsights'.")
                {
                    Write-Warning -Message 'The peopleInsights segment is not available in the selected environment.'
                }
                else
                {
                    throw
                }
            }

            $MeetingInsightsResponse = Invoke-M365DSCCommand -ScriptBlock { Get-MeetingInsightsSettings }
            $MeetingInsightsValue = [Boolean]::Parse($MeetingInsightsResponse.Split(':')[1].Trim())

            Write-Verbose -Message 'Found the Microsoft 365 Search and Intelligence Configurations'
            $result = @{
                IsSingleInstance                       = 'Yes'
                ItemInsightsIsEnabledInOrganization    = $ItemInsights.IsEnabledInOrganization
                ItemInsightsDisabledForGroup           = $itemInsightsDisabledForGroupValue
                MeetingInsightsIsEnabledInOrganization = $MeetingInsightsValue
                PersonInsightsIsEnabledInOrganization  = $PersonInsights.IsEnabledInOrganization
                PersonInsightsDisabledForGroup         = $PersonInsightsDisabledForGroupValue
                TenantId                               = $tenantIdValue
            }

            $boundParameterNames = $this.GetBoundParameters().Keys
            try
            {
                if ($this.ExportedInstance -or $boundParameterNames -like 'ContactInsights*')
                {
                    $contactInsights = Get-MgBetaOrganizationSettingContactInsight -OrganizationId $tenantIdValue -ErrorAction Stop
                    $result.ContactInsightsIsEnabledInOrganization = $contactInsights.IsEnabledInOrganization
                    if (-not [System.String]::IsNullOrEmpty($contactInsights.DisabledForGroup))
                    {
                        $result.ContactInsightsDisabledForGroup = Get-M365DSCGroupDisplayNameById -GroupId $contactInsights.DisabledForGroup
                    }
                }

                if ($this.ExportedInstance -or $boundParameterNames -like 'MicrosoftApplicationDataAccess*')
                {
                    $dataAccess = Get-MgBetaOrganizationSettingMicrosoftApplicationDataAccess -OrganizationId $tenantIdValue -ErrorAction Stop
                    $result.MicrosoftApplicationDataAccessIsEnabledForAllMicrosoftApplications = $dataAccess.IsEnabledForAllMicrosoftApplications
                    if (-not [System.String]::IsNullOrEmpty($dataAccess.DisabledForGroup))
                    {
                        $result.MicrosoftApplicationDataAccessDisabledForGroup = Get-M365DSCGroupDisplayNameById -GroupId $dataAccess.DisabledForGroup
                    }
                }
            }
            catch
            {
                if ($_.Exception.Message -like '*Resource not found for the segment*')
                {
                    Write-Warning -Message 'The contactInsights and microsoftApplicationDataAccess segments are not available in the selected environment.'
                }
                else
                {
                    throw
                }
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

        Write-Verbose -Message 'Setting configuration of the Microsoft 365 Search and Intelligence Configurations'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $ConnectionMode = $this.Connect('ExchangeOnline')
        $ConnectionMode = $this.Connect('MicrosoftGraph')

        $organizationId = $this.TenantId
        if ($ConnectionMode -eq 'Credentials')
        {
            $organizationId = $this.Credential.UserName.Split('@')[1]
        }

        $enabledPropertyNames = [ordered]@{
            ItemInsights                   = 'IsEnabledInOrganization'
            PersonInsights                 = 'IsEnabledInOrganization'
            ContactInsights                = 'IsEnabledInOrganization'
            MicrosoftApplicationDataAccess = 'IsEnabledForAllMicrosoftApplications'
        }
        foreach ($settingName in $enabledPropertyNames.Keys)
        {
            $updateParams = @{}
            $enabledPropertyName = $enabledPropertyNames[$settingName]
            if ($null -ne $this."$settingName$enabledPropertyName")
            {
                $updateParams.Add($enabledPropertyName, $this."$settingName$enabledPropertyName")
            }

            $groupPropertyName = "$($settingName)DisabledForGroup"
            if ($this.GetBoundParameters().ContainsKey($groupPropertyName))
            {
                $disabledForGroupValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.$groupPropertyName))
                {
                    $disabledForGroupValue = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $this.$groupPropertyName
                    if ($null -eq $disabledForGroupValue)
                    {
                        throw "Could not resolve the group {$($this.$groupPropertyName)} in $groupPropertyName."
                    }
                }
                $updateParams.Add('DisabledForGroup', $disabledForGroupValue)
            }

            if ($updateParams.Count -eq 0)
            {
                continue
            }

            Write-Verbose -Message "Updating settings for $settingName"
            $null = switch ($settingName)
            {
                'ItemInsights' { Update-MgBetaOrganizationSettingItemInsight -OrganizationId $organizationId -BodyParameter $updateParams }
                'PersonInsights' { Update-MgBetaOrganizationSettingPersonInsight -OrganizationId $organizationId -BodyParameter $updateParams }
                'ContactInsights' { Update-MgBetaOrganizationSettingContactInsight -OrganizationId $organizationId -BodyParameter $updateParams }
                'MicrosoftApplicationDataAccess' { Update-MgBetaOrganizationSettingMicrosoftApplicationDataAccess -OrganizationId $organizationId -BodyParameter $updateParams }
            }
        }

        if ($null -ne $this.MeetingInsightsIsEnabledInOrganization)
        {
            Set-MeetingInsightsSettings -Enabled $this.MeetingInsightsIsEnabledInOrganization | Out-Null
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

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $Params = @{
                IsSingleInstance = 'Yes'
            }

            $this.ExportedInstance = $true
            $Results = $this.GetForExport($Params)
            $dscContent = [System.Text.StringBuilder]::new()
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
            }
            Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite

            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
