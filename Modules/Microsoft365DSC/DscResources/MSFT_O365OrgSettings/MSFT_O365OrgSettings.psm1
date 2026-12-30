using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class O365OrgSettings : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Specifies the resource is a single instance, the value must be ''Yes''')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Allow people in your organization to start trial subscriptions for apps and services that support trials. Admins manage licenses for these trials in the same way as other licenses in your organization. Only admins can upgrade these trials to paid subscriptions, so they won''t affect your billing.')]
    [System.Nullable[System.Boolean]] $AppsAndServicesIsAppAndServicesTrialEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Allow people in your organization to access the Office Store using their work account. The Office Store provides access to apps that aren''t curated or managed by Microsoft.')]
    [System.Nullable[System.Boolean]] $AppsAndServicesIsOfficeStoreEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Allow Cortana in windows 10 (version 1909 and earlier), and the Cortana app on iOS and Android, to access Microsoft-hosted data on behalf of people in your organization.')]
    [System.Nullable[System.Boolean]] $CortanaEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Automatically block any internal surveys that request confidential information. Admins will be notified in the Message Center when a survey is blocked.')]
    [System.Nullable[System.Boolean]] $DynamicsCustomerVoiceIsInOrgFormsPhishingScanEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Capture the first and last names of respondents in your organization that complete a survey. You can still change this for individual surveys.')]
    [System.Nullable[System.Boolean]] $DynamicsCustomerVoiceIsRecordIdentityByDefaultEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Capture the first and last names of respondents in your organization that complete a survey. You can still change this for individual surveys.')]
    [System.Nullable[System.Boolean]] $DynamicsCustomerVoiceIsRestrictedSurveyAccessEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Allow YouTube and Bing.')]
    [System.Nullable[System.Boolean]] $FormsIsBingImageSearchEnabled

    [DscProperty()]
    [System.ComponentModel.Description('External Sharing - Send a link to the form and collect responses.')]
    [System.Nullable[System.Boolean]] $FormsIsExternalSendFormEnabled

    [DscProperty()]
    [System.ComponentModel.Description('External Sharing - Share to collaborate on the form layout and structure.')]
    [System.Nullable[System.Boolean]] $FormsIsExternalShareCollaborationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('External Sharing - Share form result summary.')]
    [System.Nullable[System.Boolean]] $FormsIsExternalShareResultEnabled

    [DscProperty()]
    [System.ComponentModel.Description('External Sharing - Share the form as a template that can be duplicated.')]
    [System.Nullable[System.Boolean]] $FormsIsExternalShareTemplateEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Phishing protection.')]
    [System.Nullable[System.Boolean]] $FormsIsInOrgFormsPhishingScanEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Record names of people in your org.')]
    [System.Nullable[System.Boolean]] $FormsIsRecordIdentityByDefaultEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Let users open files stored in third-party storage services in Microsoft 365 on the Web.')]
    [System.Nullable[System.Boolean]] $M365WebEnableUsersToOpenFilesFrom3PStorage

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether or not to allow users to have access to use the Viva Insights web experience.')]
    [System.Nullable[System.Boolean]] $VivaInsightsWebExperience

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether or not to allow users to have access to use the Viva Insights digest email feature.')]
    [System.Nullable[System.Boolean]] $VivaInsightsDigestEmail

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether or not to allow users to have access to use the Viva Insights Outlook add-in and inline suggestions.')]
    [System.Nullable[System.Boolean]] $VivaInsightsOutlookAddInAndInlineSuggestions

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether or not to allow users to have access to use the Viva Insights schedule send suggestions feature.')]
    [System.Nullable[System.Boolean]] $VivaInsightsScheduleSendSuggestions

    [DscProperty()]
    [System.ComponentModel.Description('Allow Planner users to publish their plans and assigned tasks to Outlook or other calendars through iCalendar feeds.')]
    [System.Nullable[System.Boolean]] $PlannerAllowCalendarSharing

    [DscProperty()]
    [System.ComponentModel.Description('Enables Copilot for Planner.')]
    [System.Nullable[System.Boolean]] $AllowPlannerCopilot

    [DscProperty()]
    [System.ComponentModel.Description('Display name of the security group whose members have access to Planner Agent when AllowPlannerCopilot is enabled. An empty value gives access to all users.')]
    [System.String] $PlannerCopilotAllowedGroup

    [DscProperty()]
    [System.ComponentModel.Description('Allows configuring if Microsoft Planner is enabled on the tenant.')]
    [System.Nullable[System.Boolean]] $IsPlannerAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Allows configuring whether the direct push notifications are enabled where contents of the push notification are being sent directly through Apple''s or Google''s services to get to the iOS or Android client.')]
    [System.Nullable[System.Boolean]] $AllowPlannerMobilePushNotifications

    [DscProperty()]
    [System.ComponentModel.Description('Allows configuring whether the creation of Roster containers (Planner plans without Microsoft 365 Groups) is allowed.')]
    [System.Nullable[System.Boolean]] $PlannerAllowRosterCreation

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether the Planner tab in shared and private channels is enabled.')]
    [System.Nullable[System.Boolean]] $PlannerAllowTeamsChannelContainerAccess

    [DscProperty()]
    [System.ComponentModel.Description('Allows configuring whether a tenant move into a new region is currently authorized.')]
    [System.Nullable[System.Boolean]] $PlannerAllowTenantMoveWithDataLoss

    [DscProperty()]
    [System.ComponentModel.Description('Allows configuring whether a tenant move with data migration is authorized.')]
    [System.Nullable[System.Boolean]] $PlannerAllowTenantMoveWithDataMigration

    [DscProperty()]
    [System.ComponentModel.Description('To Do - Allow external users to join.')]
    [System.Nullable[System.Boolean]] $ToDoIsExternalJoinEnabled

    [DscProperty()]
    [System.ComponentModel.Description('To Do - Allow sharing with external users.')]
    [System.Nullable[System.Boolean]] $ToDoIsExternalShareEnabled

    [DscProperty()]
    [System.ComponentModel.Description('To Do - Allow your users to receive push notifications.')]
    [System.Nullable[System.Boolean]] $ToDoIsPushNotificationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Controls whether or not the Admin Center reports will conceale user, group and site names.')]
    [System.Nullable[System.Boolean]] $AdminCenterReportDisplayConcealedNames

    [DscProperty()]
    [System.ComponentModel.Description('Defines how often you want your users to get feature updates for Microsoft 365 apps installed on devices running Windows')]
    [ValidateSet('current', 'monthlyEnterprise', 'semiAnnual')]
    [System.String] $InstallationOptionsUpdateChannel

    [DscProperty()]
    [System.ComponentModel.Description('Defines the apps users can install on Windows and mobile devices.')]
    [ValidateSet('isVisioEnabled', 'isSkypeForBusinessEnabled', 'isProjectEnabled', 'isMicrosoft365AppsEnabled')]
    [System.String[]] $InstallationOptionsAppsForWindows

    [DscProperty()]
    [System.ComponentModel.Description('Defines the apps users can install on Mac devices.')]
    [ValidateSet('isSkypeForBusinessEnabled', 'isMicrosoft365AppsEnabled')]
    [System.String[]] $InstallationOptionsAppsForMac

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
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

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

    [O365OrgSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [O365OrgSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Microsoft 365 Org Settings'

        try
        {
            $null = $this.Connect('ExchangeOnline')

            $null = $this.Connect('MicrosoftGraph')

            $ConnectionModeTasks = $this.Connect('Tasks')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            Write-Verbose -Message 'Found the Microsoft 365 Org Settings'
            $results = @{
                IsSingleInstance = 'Yes'
            }

            if ($this.GetBoundParameters().ContainsKey('M365WebEnableUsersToOpenFilesFrom3PStorage') -or `
                    $this.ExportedInstance)
            {
                $OfficeOnline3rdPtyStorageAppId = 'c1f33bc0-bdb4-4248-ba9b-096807ddb43e'
                $M365WebEnableUsersToOpenFilesFrom3PStorageValue = Get-MgServicePrincipal -Filter "appId eq '$OfficeOnline3rdPtyStorageAppId'" -Property 'AccountEnabled' -ErrorAction SilentlyContinue
                if ($null -ne $M365WebEnableUsersToOpenFilesFrom3PStorageValue)
                {
                    $results += @{
                        M365WebEnableUsersToOpenFilesFrom3PStorage = $M365WebEnableUsersToOpenFilesFrom3PStorageValue.AccountEnabled
                    }
                }
                else
                {
                    # Third-party storage is enabled by default.
                    $results += @{
                        M365WebEnableUsersToOpenFilesFrom3PStorage = $true
                    }
                }
            }

            # Planner settings
            $plannerSettingNames = $this.GetPlannerSettingNames()
            if ($this.ExportedInstance -or ($this.GetBoundParameters().Keys | Where-Object -FilterScript { $_ -in $plannerSettingNames.Keys }))
            {
                $PlannerSettings = Invoke-M365DSCCommand -ScriptBlock { $this.GetPlannerConfig() } -RetryOnNotFoundError
                if ($null -ne $PlannerSettings)
                {
                    foreach ($propertyName in $plannerSettingNames.Keys)
                    {
                        $results.Add($propertyName, $PlannerSettings.($plannerSettingNames[$propertyName]))
                    }

                    $results.Remove('PlannerCopilotAllowedGroup')
                    if ($this.GetBoundParameters().ContainsKey('PlannerCopilotAllowedGroup') -or $this.ExportedInstance)
                    {
                        $groupName = ''
                        if ($PlannerSettings.plannerCopilotAllowedGroupId -notin @($null, [System.Guid]::Empty.ToString()))
                        {
                            $groupName = Get-M365DSCGroupDisplayNameById -GroupId $PlannerSettings.plannerCopilotAllowedGroupId
                        }
                        $results.Add('PlannerCopilotAllowedGroup', $groupName)
                    }
                }
            }

            # Cortana settings
            if ($this.GetBoundParameters().ContainsKey('CortanaEnabled') -or `
                    $this.ExportedInstance)
            {
                $CortanaId = '0a0a29f9-0a25-49c7-94bf-c53c3f8fa69d'
                $CortanaEnabledValue = Get-MgServicePrincipal -Filter "appId eq '$CortanaId'" -Property 'AccountEnabled'
                if ($null -ne $CortanaEnabledValue)
                {
                    $results += @{
                        CortanaEnabled = $CortanaEnabledValue.AccountEnabled
                    }
                }
            }

            # Viva Insights settings
            if ($this.GetBoundParameters().ContainsKey('VivaInsightsDigestEmail') -or `
                    $this.GetBoundParameters().ContainsKey('VivaInsightsOutlookAddInAndInlineSuggestions') -or `
                    $this.GetBoundParameters().ContainsKey('VivaInsightsScheduleSendSuggestions') -or `
                    $this.GetBoundParameters().ContainsKey('VivaInsightsWebExperience') -or `
                    $this.ExportedInstance)
            {
                try
                {
                    $currentVivaInsightsSettings = Invoke-M365DSCCommand -ScriptBlock { Get-DefaultTenantMyAnalyticsFeatureConfig } -RetryOnNotFoundError
                    if ($null -ne $currentVivaInsightsSettings)
                    {
                        $results += @{
                            VivaInsightsDigestEmail                      = $currentVivaInsightsSettings.IsDigestEmailEnabled
                            VivaInsightsOutlookAddInAndInlineSuggestions = $currentVivaInsightsSettings.IsAddInEnabled
                            VivaInsightsScheduleSendSuggestions          = $currentVivaInsightsSettings.IsScheduleSendEnabled
                            VivaInsightsWebExperience                    = $currentVivaInsightsSettings.IsDashboardEnabled
                        }
                    }
                }
                catch
                {
                    if ($_.Exception.Message -like '*The following authorization requirements are not satisfied*')
                    {
                        Write-Warning -Message "Exporting Viva Insights configuration requires either Exchange Administrator, Insights Administrator or Global Administrator."
                    }
                }
            }

            # Reports Display Settings
            if ($this.GetBoundParameters().ContainsKey('AdminCenterReportDisplayConcealedNames') -or `
                    $this.ExportedInstance)
            {
                $AdminCenterReportDisplayConcealedNamesValue = Invoke-M365DSCCommand -ScriptBlock { $this.GetOrgSettingsAdminCenterReport() } -RetryOnNotFoundError
                if ($null -ne $AdminCenterReportDisplayConcealedNamesValue)
                {
                    $results += @{
                        AdminCenterReportDisplayConcealedNames = $AdminCenterReportDisplayConcealedNamesValue.displayConcealedNames
                    }
                }
            }

            # Installation Options
            if ($this.GetBoundParameters().ContainsKey('InstallationOptionsUpdateChannel') -or `
                    $this.GetBoundParameters().ContainsKey('InstallationOptionsAppsForWindows') -or `
                    $this.GetBoundParameters().ContainsKey('InstallationOptionsAppsForMac') -or `
                    $this.ExportedInstance)
            {
                $installationOptions = Invoke-M365DSCCommand -ScriptBlock { $this.GetOrgSettingsInstallationOptions($ConnectionModeTasks) } -RetryOnNotFoundError
                if ($null -ne $installationOptions)
                {
                    $appsForWindowsValue = @()
                    foreach ($key in $installationOptions.appsForWindows.Keys)
                    {
                        if ($installationOptions.appsForWindows.$key)
                        {
                            $appsForWindowsValue += $key
                        }
                    }
                    $appsForMacValue = @()
                    foreach ($key in $installationOptions.appsForMac.Keys)
                    {
                        if ($installationOptions.appsForMac.$key)
                        {
                            $appsForMacValue += $key
                        }
                    }

                    $results += @{
                        InstallationOptionsUpdateChannel  = $installationOptions.updateChannel
                        InstallationOptionsAppsForWindows = @($appsForWindowsValue | Sort-Object)
                        InstallationOptionsAppsForMac     = @($appsForMacValue | Sort-Object)
                    }
                }
            }

            foreach ($serviceName in @('Forms', 'DynamicsCustomerVoice', 'AppsAndServices'))
            {
                if ($this.TestServiceConfigured($serviceName) -or $this.ExportedInstance)
                {
                    $results += Invoke-M365DSCCommand -ScriptBlock { $this.GetServiceSettings($serviceName) } -RetryOnNotFoundError
                }
            }

            # To do
            $isToDoConfigured = $this.TestServiceConfigured('ToDo')
            if ($isToDoConfigured -or $this.ExportedInstance)
            {
                try
                {
                    $results += Invoke-M365DSCCommand -ScriptBlock { $this.GetServiceSettings('ToDo') } -RetryOnNotFoundError
                }
                catch
                {
                    if ($isToDoConfigured)
                    {
                        throw
                    }

                    # TODO: Check if the endpoint is still flaky at a later time
                    Write-Warning -Message "Could not retrieve the Microsoft To Do settings. The ToDo properties are skipped. Error: $($_.Exception.Message)"
                }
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

        Write-Verbose -Message 'Setting configuration of the Microsoft 365 Org Settings'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('MicrosoftGraph')
        $currentValues = $this.Get().ToHashtable()

        $MRODeviceManagerService = 'ebe0c285-db95-403f-a1a3-a793bd6d7767'
        try
        {
            $servicePrincipal = Get-MgServicePrincipal -Filter "appid eq '$($MRODeviceManagerService)'"
            if ($null -eq $servicePrincipal)
            {
                Write-Verbose -Message 'Registering the MRO Device Manager Service Principal'
                New-MgServicePrincipal -AppId $MRODeviceManagerService -ErrorAction Stop | Out-Null
            }
        }
        catch
        {
            Write-Verbose -Message $_
        }

        if ($this.GetBoundParameters().ContainsKey('M365WebEnableUsersToOpenFilesFrom3PStorage') -and `
            ($this.M365WebEnableUsersToOpenFilesFrom3PStorage -ne $currentValues.M365WebEnableUsersToOpenFilesFrom3PStorage))
        {
            Write-Verbose -Message "Updating the Microsoft 365 On the Web setting to {$($this.M365WebEnableUsersToOpenFilesFrom3PStorage)}"
            $OfficeOnlineId = 'c1f33bc0-bdb4-4248-ba9b-096807ddb43e'
            $M365WebEnableUsersToOpenFilesFrom3PStorageValue = Get-MgServicePrincipal -Filter "appId eq '$OfficeOnlineId'" -Property 'AccountEnabled, Id'
            if ($null -eq $M365WebEnableUsersToOpenFilesFrom3PStorageValue)
            {
                Write-Verbose -Message 'Registering the Office on the web Service Principal'
                New-MgServicePrincipal -AppId $OfficeOnlineId -ErrorAction Stop | Out-Null
                $M365WebEnableUsersToOpenFilesFrom3PStorageValue = Invoke-M365DSCCommand -ScriptBlock {
                    Get-MgServicePrincipal -Filter "appId eq '$OfficeOnlineId'" -Property 'AccountEnabled, Id' -ErrorAction Stop
                } -RetryOnNotFoundError
            }
            Invoke-M365DSCCommand -ScriptBlock {
                Update-MgServicePrincipal -ServicePrincipalId $($M365WebEnableUsersToOpenFilesFrom3PStorageValue.Id) `
                -BodyParameter @{ accountEnabled = $this.M365WebEnableUsersToOpenFilesFrom3PStorage }
            } -RetryOnNotFoundError
        }

        $plannerSettingNames = $this.GetPlannerSettingNames()
        $plannerSettingsToUpdate = @{}
        foreach ($propertyName in $plannerSettingNames.Keys)
        {
            if ($this.GetBoundParameters().ContainsKey($propertyName) -and $this.$propertyName -ne $currentValues.$propertyName)
            {
                $plannerSettingsToUpdate.Add($plannerSettingNames[$propertyName], $this.$propertyName)
            }
        }

        if ($plannerSettingsToUpdate.ContainsKey('plannerCopilotAllowedGroupId'))
        {
            $plannerCopilotAllowedGroupId = [System.Guid]::Empty.ToString()
            if (-not [System.String]::IsNullOrEmpty($this.PlannerCopilotAllowedGroup))
            {
                $plannerCopilotAllowedGroupId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $this.PlannerCopilotAllowedGroup
                if ($null -eq $plannerCopilotAllowedGroupId)
                {
                    throw "Could not resolve the group {$($this.PlannerCopilotAllowedGroup)} in PlannerCopilotAllowedGroup."
                }
            }
            $plannerSettingsToUpdate.plannerCopilotAllowedGroupId = $plannerCopilotAllowedGroupId
        }

        if ($plannerSettingsToUpdate.Count -gt 0)
        {
            Invoke-M365DSCCommand -ScriptBlock {
                $this.SetPlannerConfig($plannerSettingsToUpdate)
            } -RetryOnNotFoundError
        }

        if ($this.GetBoundParameters().ContainsKey('CortanaEnabled') -and `
            ($this.CortanaEnabled -ne $currentValues.CortanaEnabled))
        {
            $CortanaId = '0a0a29f9-0a25-49c7-94bf-c53c3f8fa69d'
            $CortanaEnabledValue = Get-MgServicePrincipal -Filter "appId eq '$CortanaId'" -Property 'AccountEnabled, Id'

            if ($null -ne $CortanaEnabledValue.Id)
            {
                Write-Verbose -Message "Updating the Cortana setting to {$($this.CortanaEnabled)}"
                Update-MgServicePrincipal -ServicePrincipalId $($CortanaEnabledValue.Id) `
                    -BodyParameter @{ accountEnabled = $this.CortanaEnabled }
            }
        }

        $vivaInsightsFeatures = [ordered]@{
            VivaInsightsWebExperience                    = 'Dashboard'
            VivaInsightsDigestEmail                      = 'Digest-email'
            VivaInsightsOutlookAddInAndInlineSuggestions = 'Add-In'
            VivaInsightsScheduleSendSuggestions          = 'Scheduled-send'
        }
        foreach ($feature in $vivaInsightsFeatures.GetEnumerator())
        {
            if ($this.GetBoundParameters().ContainsKey($feature.Key) -and $currentValues.($feature.Key) -ne $this.($feature.Key))
            {
                Write-Verbose -Message "Updating Viva Insights settings for $($feature.Value)"
                Invoke-M365DSCCommand -ScriptBlock {
                    Set-DefaultTenantMyAnalyticsFeatureConfig -Feature $feature.Value -IsEnabled $this.($feature.Key) | Out-Null
                } -RetryOnNotFoundError
            }
        }

        # Reports Display Names
        $AdminCenterReportDisplayConcealedNamesEnabled = $this.GetOrgSettingsAdminCenterReport()
        if ($this.GetBoundParameters().ContainsKey('AdminCenterReportDisplayConcealedNames') -and `
            ($this.AdminCenterReportDisplayConcealedNames -ne $AdminCenterReportDisplayConcealedNamesEnabled.displayConcealedNames))
        {
            Write-Verbose -Message "Updating the Admin Center Report Display Concealed Names setting to {$($this.AdminCenterReportDisplayConcealedNames)}"
            Invoke-M365DSCCommand -ScriptBlock {
                $this.UpdateOrgSettingsAdminCenterReport($this.AdminCenterReportDisplayConcealedNames)
            } -RetryOnNotFoundError
        }

        # Apps Installation
        if (($this.GetBoundParameters().ContainsKey('InstallationOptionsAppsForWindows') -and `
            ($null -ne (Compare-Object -ReferenceObject (Get-M365DSCArrayFromProperty -PropertyValue $currentValues.InstallationOptionsAppsForWindows -ElementType ([System.String])) -DifferenceObject $this.InstallationOptionsAppsForWindows))) `
        -or ($this.GetBoundParameters().ContainsKey('InstallationOptionsAppsForMac') -and `
            ($null -ne (Compare-Object -ReferenceObject (Get-M365DSCArrayFromProperty -PropertyValue $currentValues.InstallationOptionsAppsForMac -ElementType ([System.String])) -DifferenceObject $this.InstallationOptionsAppsForMac))) `
        -or ($this.GetBoundParameters().ContainsKey('InstallationOptionsUpdateChannel') -and `
            ($this.InstallationOptionsUpdateChannel -ne $currentValues.InstallationOptionsUpdateChannel)))
        {
            $ConnectionModeTasks = $this.Connect('Tasks')
            $InstallationOptions = Invoke-M365DSCCommand -ScriptBlock { $this.GetOrgSettingsInstallationOptions($ConnectionModeTasks) } -RetryOnNotFoundError
            $InstallationOptionsToUpdate = @{
                updateChannel  = ''
                appsForWindows = @{
                    isMicrosoft365AppsEnabled = $false
                    isProjectEnabled          = $false
                    isSkypeForBusinessEnabled = $false
                    isVisioEnabled            = $false
                }
                appsForMac     = @{
                    isMicrosoft365AppsEnabled = $false
                    isSkypeForBusinessEnabled = $false
                }
            }

            if ($this.GetBoundParameters().ContainsKey('InstallationOptionsUpdateChannel') -and `
                ($this.InstallationOptionsUpdateChannel -ne $InstallationOptions.updateChannel))
            {
                $InstallationOptionsToUpdate.updateChannel = $this.InstallationOptionsUpdateChannel
            }
            else
            {
                $InstallationOptionsToUpdate.Remove('updateChannel') | Out-Null
            }

            if ($this.GetBoundParameters().ContainsKey('InstallationOptionsAppsForWindows'))
            {
                foreach ($key in $this.InstallationOptionsAppsForWindows)
                {
                    $InstallationOptionsToUpdate.appsForWindows.$key = $true
                }
            }
            else
            {
                $InstallationOptionsToUpdate.Remove('appsForWindows') | Out-Null
            }

            if ($this.GetBoundParameters().ContainsKey('InstallationOptionsAppsForMac'))
            {
                foreach ($key in $this.InstallationOptionsAppsForMac)
                {
                    $InstallationOptionsToUpdate.appsForMac.$key = $true
                }
            }
            else
            {
                $InstallationOptionsToUpdate.Remove('appsForMac') | Out-Null
            }

            if ($InstallationOptionsToUpdate.Keys.Count -gt 0)
            {
                Write-Verbose -Message "Updating O365 Installation Options with $(Convert-M365DscHashtableToString -Hashtable $InstallationOptionsToUpdate)"
                Invoke-M365DSCCommand -ScriptBlock {
                    $this.UpdateOrgSettingsInstallationOptions($InstallationOptionsToUpdate, $ConnectionModeTasks)
                } -RetryOnNotFoundError
            }
        }

        foreach ($serviceName in @('Forms', 'DynamicsCustomerVoice', 'AppsAndServices', 'ToDo'))
        {
            $service = $this.GetService($serviceName)
            $parametersToUpdate = @{}
            foreach ($settingName in $service.Settings)
            {
                $propertyName = "$serviceName$settingName"
                if ($this.GetBoundParameters().ContainsKey($propertyName) -and $this.$propertyName -ne $currentValues.$propertyName)
                {
                    $parametersToUpdate.Add($settingName, $this.$propertyName)
                }
            }

            if ($parametersToUpdate.Count -gt 0)
            {
                Write-Verbose -Message "Updating the $($service.DisplayName) settings with values: $(Convert-M365DscHashtableToString -Hashtable $parametersToUpdate)"
                try
                {
                    Invoke-M365DSCCommand -ScriptBlock { Invoke-M365DSCGraphRequest -Method PATCH -Uri $service.Uri -Body $parametersToUpdate | Out-Null } -RetryOnNotFoundError
                }
                catch
                {
                    New-M365DSCLogEntry -Message "Error updating O365OrgSettings $($service.DisplayName) Settings" `
                        -Exception $_ `
                        -Source 'O365OrgSettings'
                    throw
                }
            }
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

        $null = $this.Connect('ExchangeOnline')

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        $null = $this.Connect('Tasks')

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
            $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                -ConnectionMode $ConnectionMode `
                -ModulePath $this.GetModulePath() `
                -Results $Results `
                -Credential $this.Credential
            [void]$dscContent.Append($currentDSCBlock)

            Save-M365DSCPartialExport -Content $currentDSCBlock `
                -FileName $Global:PartialExportFileName
            Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite

            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.Collections.Hashtable] GetOrgSettingsAdminCenterReport()
    {
        try
        {
            return Get-MgBetaAdminReportSetting -ErrorAction Stop
        }
        catch
        {
            Write-Verbose -Message 'Not able to retrieve Office 365 Report Settings. Please ensure correct permissions have been granted.'
            New-M365DSCLogEntry -Message 'Error retrieving O365OrgSettings Admin Center Report Settings' `
                -Exception $_ `
                -Source 'O365OrgSettings'

            throw
        }
    }

    # Returns the name of the Planner setting for each property.
    hidden [System.Collections.Hashtable] GetPlannerSettingNames()
    {
        return @{
            AllowPlannerCopilot                     = 'allowPlannerCopilot'
            AllowPlannerMobilePushNotifications     = 'allowPlannerMobilePushNotifications'
            IsPlannerAllowed                        = 'isPlannerAllowed'
            PlannerAllowCalendarSharing             = 'allowCalendarSharing'
            PlannerAllowRosterCreation              = 'allowRosterCreation'
            PlannerAllowTeamsChannelContainerAccess = 'allowTeamsChannelContainerAccess'
            PlannerAllowTenantMoveWithDataLoss      = 'allowTenantMoveWithDataLoss'
            PlannerAllowTenantMoveWithDataMigration = 'allowTenantMoveWithDataMigration'
            PlannerCopilotAllowedGroup              = 'plannerCopilotAllowedGroupId'
        }
    }

    hidden [Void] SetPlannerConfig([System.Collections.Hashtable] $Settings)
    {
        $requestBody = $Settings | ConvertTo-Json
        Write-Verbose -Message "Updating Planner settings with values:`r`n$($requestBody)"
        $Uri = (Get-MSCloudLoginConnectionProfile -Workload Tasks).HostUrl + '/taskAPI/tenantAdminSettings/Settings'
        $results = Invoke-RestMethod -ContentType 'application/json;odata.metadata=full' `
            -Headers @{'Accept' = 'application/json'; 'Authorization' = (Get-MSCloudLoginConnectionProfile -Workload Tasks).AccessToken; 'Accept-Charset' = 'UTF-8'; 'OData-Version' = '4.0;NetFx'; 'OData-MaxVersion' = '4.0;NetFx' } `
            -Method PATCH `
            -Body $requestBody `
            -Uri $Uri
    }

    hidden [Void] UpdateOrgSettingsAdminCenterReport([System.Boolean] $DisplayConcealedNames)
    {
        Update-MgBetaAdminReportSetting -DisplayConcealedNames $DisplayConcealedNames | Out-Null
    }

    hidden [System.Collections.Hashtable] GetOrgSettingsInstallationOptions([System.String] $AuthenticationOption)
    {
        try
        {
            $url = '/beta/admin/microsoft365Apps/installationOptions'
            $results = Invoke-M365DSCGraphRequest -Method GET -Uri $url
            return $results
        }
        catch
        {
            Write-Verbose -Message 'Not able to retrieve Office 365 Apps Installation Options. Please ensure correct permissions have been granted.'
            New-M365DSCLogEntry -Message 'Error retrieving Office 365 Apps Installation Options' `
                -Exception $_ `
                -Source 'O365OrgSettings'

            throw
        }
    }

    hidden [Void] UpdateOrgSettingsInstallationOptions([System.Collections.Hashtable] $Options, [System.String] $AuthenticationOption)
    {
        try
        {
            $url = '/beta/admin/microsoft365Apps/installationOptions'
            Invoke-M365DSCGraphRequest -Method PATCH -Uri $url -Body $Options | Out-Null
        }
        catch
        {
            if ($_.Exception.ToString().Contains('Forbidden (Forbidden)') -and $AuthenticationOption -eq 'Credentials')
            {
                $errorMessage = "You don't have the proper permissions to update the Office 365 Apps Installation Options." `
                    + ' When using Credentials to authenticate, you need to grant permissions to the Microsoft Graph PowerShell SDK by running' `
                    + ' Connect-MgGraph -Scopes OrgSettings-Microsoft365Install.ReadWrite.All'
                throw $errorMessage
            }

            throw
        }
    }

    hidden [System.Object] GetPlannerConfig()
    {
        try
        {
            $Uri = (Get-MSCloudLoginConnectionProfile -Workload Tasks).HostUrl + '/taskAPI/tenantAdminSettings/Settings'
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            $results = Invoke-RestMethod -ContentType 'application/json;odata.metadata=full' `
                -Headers @{'Accept' = 'application/json'; 'Authorization' = (Get-MSCloudLoginConnectionProfile -Workload Tasks).AccessToken; 'Accept-Charset' = 'UTF-8'; 'OData-Version' = '4.0;NetFx'; 'OData-MaxVersion' = '4.0;NetFx' } `
                -Method GET `
                -Uri $Uri -ErrorAction Stop
            return $results
        }
        catch
        {
            if ($_.Exception.Message -eq 'The request was aborted: Could not create SSL/TLS secure channel.')
            {
                Write-Warning -Message 'Could not create SSL/TLS secure channel. Skipping the Planner settings.'
            }
            else
            {
                Write-Verbose -Message 'Not able to retrieve Office 365 Planner Settings. Please ensure correct permissions have been granted.'
                New-M365DSCLogEntry -Message 'Error retrieving Office 365 Planner Settings' `
                    -Exception $_ `
                    -Source 'O365OrgSettings'
            }
            throw
        }
    }

    # Returns the endpoint and the settings of a service. The name of a property is the name of the service and the setting.
    hidden [System.Collections.Hashtable] GetService([System.String] $ServiceName)
    {
        $services = @{
            Forms                 = @{
                DisplayName = 'Forms'
                Uri         = '/beta/admin/forms/settings'
                Settings    = @(
                    'isExternalSendFormEnabled'
                    'isExternalShareCollaborationEnabled'
                    'isExternalShareResultEnabled'
                    'isExternalShareTemplateEnabled'
                    'isRecordIdentityByDefaultEnabled'
                    'isBingImageSearchEnabled'
                    'isInOrgFormsPhishingScanEnabled'
                )
            }
            DynamicsCustomerVoice = @{
                DisplayName = 'Dynamics Customer Voice'
                Uri         = '/beta/admin/dynamics/customerVoice'
                Settings    = @(
                    'isRestrictedSurveyAccessEnabled'
                    'isRecordIdentityByDefaultEnabled'
                    'isInOrgFormsPhishingScanEnabled'
                )
            }
            AppsAndServices       = @{
                DisplayName = 'Apps and Services'
                Uri         = '/beta/admin/appsAndServices/settings'
                Settings    = @(
                    'isOfficeStoreEnabled'
                    'isAppAndServicesTrialEnabled'
                )
            }
            ToDo                  = @{
                DisplayName = 'To Do'
                Uri         = '/beta/admin/todo/settings'
                Settings    = @(
                    'isPushNotificationEnabled'
                    'isExternalJoinEnabled'
                    'isExternalShareEnabled'
                )
            }
        }

        return $services[$ServiceName]
    }

    hidden [System.Boolean] TestServiceConfigured([System.String] $ServiceName)
    {
        $boundParameters = $this.GetBoundParameters()
        foreach ($settingName in $this.GetService($ServiceName).Settings)
        {
            if ($boundParameters.ContainsKey("$ServiceName$settingName"))
            {
                return $true
            }
        }

        return $false
    }

    hidden [System.Collections.Hashtable] GetServiceSettings([System.String] $ServiceName)
    {
        $service = $this.GetService($ServiceName)
        try
        {
            $response = Invoke-M365DSCGraphRequest -Method GET -Uri $service.Uri -ErrorAction Stop
        }
        catch
        {
            New-M365DSCLogEntry -Message "Error retrieving O365OrgSettings $($service.DisplayName) Settings" `
                -Exception $_ `
                -Source 'O365OrgSettings'
            throw
        }

        $values = @{}
        if ($null -ne $response)
        {
            foreach ($settingName in $service.Settings)
            {
                $values.Add("$ServiceName$settingName", $response.$settingName)
            }
        }

        return $values
    }
}
