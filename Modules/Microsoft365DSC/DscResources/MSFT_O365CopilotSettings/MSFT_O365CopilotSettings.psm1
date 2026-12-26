using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class O365CopilotSettings : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Makes connected Office experiences available or unavailable to users. 0 disables the setting; 1 enables the setting. When unavailable, limited Office functionality and essential services such as licensing remain available.')]
    [ValidateSet('0', '1')]
    [System.String] $AllowConnectedOfficeExperiences

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents users from submitting feedback to Microsoft about their Microsoft 365 product experiences. 0 disables the setting; 1 enables the setting.')]
    [ValidateSet('0', '1')]
    [System.String] $AllowFeedback

    [DscProperty()]
    [System.ComponentModel.Description('Controls file uploads. 0 allows uploads in both Microsoft 365 Copilot and Microsoft 365 Copilot Chat. 1 prevents uploads in both. 2 disables uploads in Microsoft 365 Copilot Web mode and Microsoft 365 Copilot Chat while allowing uploads in Microsoft 365 Copilot Work mode.')]
    [ValidateSet('0', '1', '2')]
    [System.String] $AllowFileUpload

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents tenant admins from accessing Admin Copilot in the Microsoft 365 admin center. 0 disables the setting; 1 enables the setting.')]
    [ValidateSet('0', '1')]
    [System.String] $AllowInAdminCenters

    [DscProperty()]
    [System.ComponentModel.Description('Shows or hides the option to include additional log files and relevant content samples with feedback submitted to Microsoft. 0 disables the setting; 1 enables the setting. This setting has no effect when users aren''t allowed to submit feedback to Microsoft.')]
    [ValidateSet('0', '1')]
    [System.String] $AllowLogsInFeedback

    [DscProperty()]
    [System.ComponentModel.Description('Makes connected Office experiences that analyze content available or unavailable to users. 0 disables the setting; 1 enables the setting. These experiences remain unavailable when the broader connected-experiences-in-Office policy is disabled.')]
    [ValidateSet('0', '1')]
    [System.String] $AllowOfficeExperiencesAnalyzingContent

    [DscProperty()]
    [System.ComponentModel.Description('Makes additional optional connected experiences available or unavailable to users. 0 disables the setting; 1 enables the setting. Users can turn off these experiences as a group when they are available. They remain unavailable when the broader connected-experiences-in-Office policy is disabled.')]
    [ValidateSet('0', '1')]
    [System.String] $AllowOptionalConnectedExperiences

    [DscProperty()]
    [System.ComponentModel.Description('Controls web search. 0 enables it in Microsoft 365 Copilot and Microsoft 365 Copilot Chat. 1 disables it in both. 2 disables it in Microsoft 365 Copilot Work mode while enabling it in Microsoft 365 Copilot Web mode and Microsoft 365 Copilot Chat. When web search is available, users can turn it off for themselves. Web search can be enabled independently of the optional connected experiences policy.')]
    [ValidateSet('0', '1', '2')]
    [System.String] $AllowWebSearch

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents camera sharing for Vision in Microsoft Copilot. 0 disables the setting; 1 enables the setting.')]
    [ValidateSet('0', '1')]
    [System.String] $BlockAccessToCameraSharing

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents Copilot from accessing the currently open file when responding to prompts. 0 disables the setting; 1 enables the setting. In Outlook, blocking access also blocks all entry points to Copilot Chat.')]
    [ValidateSet('0', '1')]
    [System.String] $BlockAccessToOpenFiles

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents screen sharing for Vision in Microsoft Copilot. 0 disables the setting; 1 enables the setting.')]
    [ValidateSet('0', '1')]
    [System.String] $BlockAccessToScreenSharing

    [DscProperty()]
    [System.ComponentModel.Description('Pins or unpins Microsoft 365 Copilot Chat in Microsoft 365 apps. 0 disables the setting; 1 enables the setting. As of January 20, 2026, this setting no longer governs the Microsoft 365 Copilot app.')]
    [ValidateSet('0', '1')]
    [System.String] $CopilotChatPinning

    [DscProperty()]
    [System.ComponentModel.Description('Shows or hides Microsoft 365 Copilot Chat entry points in Microsoft 365 apps for users without a Microsoft 365 Copilot license. 0 disables the setting; 1 enables the setting. This policy doesn''t apply to licensed users.')]
    [ValidateSet('0', '1')]
    [System.String] $CopilotChatSidePane

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents creating and viewing Copilot Pages and Copilot Notebooks through Microsoft 365 Copilot Chat and Copilot Actions. 0 disables the setting; 1 enables the setting. When disabled, Copilot Chat doesn''t provide live access to view or edit shared Loop files, and Copilot Actions email and Teams notifications are disabled. This policy is separate from the policy for creating and viewing Loop files in supported Microsoft apps. Copilot Notebooks also require a Microsoft 365 Copilot license.')]
    [ValidateSet('0', '1')]
    [System.String] $CopilotPagesNotebooks

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents access to experimental, unsupported Frontier features in Microsoft 365 web apps. 0 disables the setting; 1 enables the setting.')]
    [ValidateSet('0', '1')]
    [System.String] $Frontier

    [DscProperty()]
    [System.ComponentModel.Description('Controls whether users can adjust harmful-content protection. 0 provides users with the option to adjust harmful-content protection. 1 doesn''t provide users with the option to adjust harmful-content protection. This policy applies only to Microsoft 365 Copilot Chat.')]
    [ValidateSet('0', '1')]
    [System.String] $HarmfulContentProtections

    [DscProperty()]
    [System.ComponentModel.Description('Blocks or retains tenant access to Designer Image Generation. 0 disables the setting; 1 enables the setting. Enabling the setting blocks access; disabling or not configuring it retains access.')]
    [ValidateSet('0', '1')]
    [System.String] $ImageGeneration

    [DscProperty()]
    [System.ComponentModel.Description('Allows or prevents users from using an external or personal Copilot license on work documents. 0 disables the setting; 1 enables the setting.')]
    [ValidateSet('0', '1')]
    [System.String] $MultipleAccountAccess

    [DscProperty()]
    [System.ComponentModel.Description('Enables or disables PowerPoint Designer. 0 disables the setting; 1 enables the setting.')]
    [ValidateSet('0', '1')]
    [System.String] $PowerPointDesigner

    [DscProperty()]
    [System.ComponentModel.Description('Credentials for the Microsoft Graph delegated permissions.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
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

    [O365CopilotSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [O365CopilotSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Microsoft 365 Copilot Settings'

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $settingNames = @(
                'AllowConnectedOfficeExperiences'
                'AllowFeedback'
                'AllowFileUpload'
                'AllowInAdminCenters'
                'AllowLogsInFeedback'
                'AllowOfficeExperiencesAnalyzingContent'
                'AllowOptionalConnectedExperiences'
                'AllowWebSearch'
                'BlockAccessToCameraSharing'
                'BlockAccessToOpenFiles'
                'BlockAccessToScreenSharing'
                'CopilotChatPinning'
                'CopilotChatSidePane'
                'CopilotPagesNotebooks'
                'Frontier'
                'HarmfulContentProtections'
                'ImageGeneration'
                'MultipleAccountAccess'
                'PowerPointDesigner'
            )

            $batchRequests = @()
            foreach ($settingName in $settingNames)
            {
                $batchRequests += @{
                    id     = $settingName
                    method = 'GET'
                    url    = "/copilot/admin/policySettings/microsoft.copilot.$($settingName.ToLowerInvariant())"
                }
            }
            $batchResponses = Invoke-M365DSCGraphBatchRequest -Requests $batchRequests -SkipErrorCheck

            Write-Verbose -Message 'Found the Microsoft 365 Copilot Settings'
            $results = @{
                IsSingleInstance = 'Yes'
            }
            foreach ($settingName in $settingNames)
            {
                $response = $batchResponses | Where-Object -Property id -EQ $settingName
                if ($response.status -eq 200)
                {
                    $results.$settingName = $response.body.value
                }
                # Graph answers with 422 for a setting that is configured in a group-level policy.
                elseif ($response.status -eq 422)
                {
                    Write-Warning -Message "The Copilot setting '$settingName' cannot be read. $($response.body.error.message)"
                }
                else
                {
                    throw "Reading the Copilot setting '$settingName' failed with status '$($response.status)'. $($response.body.error.message)"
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

        Write-Verbose -Message 'Setting configuration of the Microsoft 365 Copilot Settings'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $boundParameters.Remove('IsSingleInstance') | Out-Null

            $failedSettings = @()
            foreach ($settingName in $boundParameters.Keys)
            {
                Write-Verbose -Message "Updating the Copilot setting '$settingName'"
                try
                {
                    Update-MgBetaCopilotAdminPolicySetting -CopilotPolicySettingId "microsoft.copilot.$($settingName.ToLowerInvariant())" `
                        -BodyParameter @{
                            value = $boundParameters.$settingName
                        } `
                        -ErrorAction Stop | Out-Null
                }
                catch
                {
                    $failedSettings += "$($settingName): $_"
                }
            }

            if ($failedSettings.Count -gt 0)
            {
                throw "The following Copilot settings could not be updated: $($failedSettings -join ' ')"
            }
        }
        catch
        {
            $this.LogError($_, 'Error updating data:')

            throw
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

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            if ($null -ne $Global:M365DSCExportResourceInstancesCount)
            {
                $Global:M365DSCExportResourceInstancesCount++
            }

            $Params = @{
                IsSingleInstance = 'Yes'
            }
            $Results = $this.GetForExport($Params)

            $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                -ConnectionMode $ConnectionMode `
                -ModulePath $this.GetModulePath() `
                -Results $Results `
                -Credential $this.Credential
            Save-M365DSCPartialExport -Content $currentDSCBlock `
                -FileName $Global:PartialExportFileName
            Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite

            return $currentDSCBlock
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
