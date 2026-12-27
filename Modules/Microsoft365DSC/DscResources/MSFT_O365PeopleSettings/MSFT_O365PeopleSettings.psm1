using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class O365PeopleSettings : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('true to enable pronouns in the organization; otherwise, false. The default value is false, and pronouns are disabled.')]
    [System.Nullable[System.Boolean]] $IsPronounsEnabledInOrganization

    [DscProperty()]
    [System.ComponentModel.Description('true to enable name pronunciation in the organization; otherwise, false. The default value is false.')]
    [System.Nullable[System.Boolean]] $IsNamePronunciationEnabledInOrganization

    [DscProperty()]
    [System.ComponentModel.Description('Specifies what photo updates are allowed. The possible values are: cloud, onPremises.')]
    [ValidateSet('cloud', 'onPremises')]
    [System.String] $PhotoUpdateSource

    [DscProperty()]
    [System.ComponentModel.Description('Contains a list of roles allowed to perform edit operations in the cloud. Use the display names of the roles. Must be empty when PhotoUpdateSource is onPremises.')]
    [System.String[]] $PhotoUpdateAllowedRoles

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

    [O365PeopleSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [O365PeopleSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Microsoft 365 People Settings'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')
            }

            $pronounSettings = Get-MgBetaAdminPeoplePronoun -ErrorAction Stop
            $namePronunciationSettings = Get-MgBetaAdminPeopleNamePronunciation -ErrorAction Stop
            $photoUpdateSettings = Get-MgBetaAdminPeoplePhotoUpdateSetting -ErrorAction Stop

            $allowedRoleNames = @()
            foreach ($roleId in $photoUpdateSettings.AllowedRoles)
            {
                $allowedRoleNames += (Get-MgBetaRoleManagementDirectoryRoleDefinition -UnifiedRoleDefinitionId $roleId -ErrorAction Stop).DisplayName
            }

            Write-Verbose -Message 'Found the Microsoft 365 People Settings'
            $result = @{
                IsSingleInstance                         = 'Yes'
                IsPronounsEnabledInOrganization          = $pronounSettings.IsEnabledInOrganization
                IsNamePronunciationEnabledInOrganization = $namePronunciationSettings.IsEnabledInOrganization
                PhotoUpdateSource                        = $photoUpdateSettings.Source
                PhotoUpdateAllowedRoles                  = $allowedRoleNames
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

        Write-Verbose -Message 'Setting configuration of the Microsoft 365 People Settings'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $boundParameters = $this.GetBoundParameters()

            if ($boundParameters.ContainsKey('IsPronounsEnabledInOrganization'))
            {
                Write-Verbose -Message 'Updating the pronouns settings'
                $pronounParameters = @{
                    isEnabledInOrganization = $this.IsPronounsEnabledInOrganization
                }
                Update-MgBetaAdminPeoplePronoun -BodyParameter $pronounParameters -ErrorAction Stop | Out-Null
            }

            if ($boundParameters.ContainsKey('IsNamePronunciationEnabledInOrganization'))
            {
                Write-Verbose -Message 'Updating the name pronunciation settings'
                $namePronunciationParameters = @{
                    isEnabledInOrganization = $this.IsNamePronunciationEnabledInOrganization
                }
                Update-MgBetaAdminPeopleNamePronunciation -BodyParameter $namePronunciationParameters -ErrorAction Stop | Out-Null
            }

            $photoUpdateParameters = @{}
            if ($boundParameters.ContainsKey('PhotoUpdateSource'))
            {
                $photoUpdateParameters.Add('source', $this.PhotoUpdateSource)
            }
            if ($boundParameters.ContainsKey('PhotoUpdateAllowedRoles'))
            {
                $allowedRoleIds = @()
                foreach ($roleName in $this.PhotoUpdateAllowedRoles)
                {
                    $role = Get-MgBetaRoleManagementDirectoryRoleDefinition -Filter "displayName eq '$($roleName -replace "'", "''")'" -ErrorAction Stop
                    if ($null -eq $role)
                    {
                        throw "The role {$roleName} was not found."
                    }
                    $allowedRoleIds += $role.Id
                }
                $photoUpdateParameters.Add('allowedRoles', $allowedRoleIds)
            }
            if ($photoUpdateParameters.Count -gt 0)
            {
                Write-Verbose -Message 'Updating the photo update settings'
                Update-MgBetaAdminPeoplePhotoUpdateSetting -BodyParameter $photoUpdateParameters -ErrorAction Stop | Out-Null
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
            [array] $exportedInstances = Get-MgBetaAdminPeoplePronoun -ErrorAction Stop

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($exportedInstance in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] Microsoft 365 People Settings" -DeferWrite

                $Params = @{
                    IsSingleInstance = 'Yes'
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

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
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
