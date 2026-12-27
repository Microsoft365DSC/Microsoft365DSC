using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class ADOSecurityPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the Azure DevOPS Organization.')]
    [System.String] $OrganizationName

    [DscProperty()]
    [System.ComponentModel.Description('Controls the external guest access.')]
    [System.Nullable[System.Boolean]] $DisallowAadGuestUserAccess

    [DscProperty()]
    [System.ComponentModel.Description('Controls the Third-party application access via OAuth.')]
    [System.Nullable[System.Boolean]] $DisallowOAuthAuthentication

    [DscProperty()]
    [System.ComponentModel.Description('Controls SSH Authentication.')]
    [System.Nullable[System.Boolean]] $DisallowSecureShell

    [DscProperty()]
    [System.ComponentModel.Description('Controls Log Audit Events.')]
    [System.Nullable[System.Boolean]] $LogAuditEvents

    [DscProperty()]
    [System.ComponentModel.Description('Controls the Allow public projects setting.')]
    [System.Nullable[System.Boolean]] $AllowAnonymousAccess

    [DscProperty()]
    [System.ComponentModel.Description('Controls the Additional protections when using public package registries setting.')]
    [System.Nullable[System.Boolean]] $ArtifactsExternalPackageProtectionToken

    [DscProperty()]
    [System.ComponentModel.Description('Controls the Enable IP Conditional Access policy validation setting.')]
    [System.Nullable[System.Boolean]] $EnforceAADConditionalAccess

    [DscProperty()]
    [System.ComponentModel.Description('Controls the Allow team and project administrators to invite new user setting.')]
    [System.Nullable[System.Boolean]] $AllowTeamAdminsInvitationsAccessToken

    [DscProperty()]
    [System.ComponentModel.Description('Controls the Request access setting.')]
    [System.Nullable[System.Boolean]] $AllowRequestAccessToken

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the workload''s Admin')]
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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [ADOSecurityPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [ADOSecurityPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure DevOps Security Policy with OrganizationName {$($this.OrganizationName)}"

        try
        {
            $null = $this.Connect('AzureDevOPS')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            Write-Verbose -Message "Found the Azure DevOps Security Policy with OrganizationName {$($this.OrganizationName)}"
            $results = @{
                OrganizationName = $this.OrganizationName
            }
            foreach ($policy in $this.GetPolicyDefaults().GetEnumerator())
            {
                $uri = "https://dev.azure.com/$($this.OrganizationName)/_apis/OrganizationPolicy/Policies/Policy.$($policy.Key)?defaultValue"
                $value = (Invoke-M365DSCAzureDevOPSWebRequest -Uri $uri).Value
                if ([System.String]::IsNullOrEmpty($value))
                {
                    $value = $policy.Value
                }
                $results.Add($policy.Key, [System.Boolean]::Parse($value))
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

        Write-Verbose -Message "Setting configuration of the Azure DevOps Security Policy with OrganizationName {$($this.OrganizationName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('AzureDevOPS')

        $boundParameters = $this.GetBoundParameters()
        foreach ($policyName in $this.GetPolicyDefaults().Keys)
        {
            if (-not $boundParameters.ContainsKey($policyName))
            {
                continue
            }

            $uri = "https://dev.azure.com/$($this.OrganizationName)/_apis/OrganizationPolicy/Policies/Policy.$($policyName)?api-version=5.0-preview"
            $body = "[{`"from`":`"`",`"op`":2,`"path`":`"/Value`",`"value`":`"$($this.$policyName.ToString().ToLower())`"}]"
            Write-Verbose -Message "Updating $policyName policy with values: $($body)"

            Invoke-M365DSCAzureDevOPSWebRequest -Uri $uri -Method 'PATCH' -Body $body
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

        $ConnectionMode = $this.Connect('AzureDevOPS')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $devOpsProfile = Invoke-M365DSCAzureDevOPSWebRequest -Uri 'https://app.vssps.visualstudio.com/_apis/profile/profiles/me?api-version=5.1'
            $accounts = Invoke-M365DSCAzureDevOPSWebRequest -Uri "https://app.vssps.visualstudio.com/_apis/accounts?api-version=7.1-preview.1&memberId=$($devOpsProfile.id)"

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($accounts.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($account in $accounts.Value)
            {
                $organization = $account.accountName
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($accounts.Value.Count)] $organization" -DeferWrite
                $params = @{
                    OrganizationName = $organization
                }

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
            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    # Returns the value that applies to each policy when the organization has not set it.
    hidden [System.Collections.Specialized.OrderedDictionary] GetPolicyDefaults()
    {
        return [ordered]@{
            DisallowAadGuestUserAccess              = $false
            DisallowOAuthAuthentication             = $false
            DisallowSecureShell                     = $false
            LogAuditEvents                          = $false
            AllowAnonymousAccess                    = $false
            ArtifactsExternalPackageProtectionToken = $true
            EnforceAADConditionalAccess             = $false
            AllowTeamAdminsInvitationsAccessToken   = $true
            AllowRequestAccessToken                 = $true
        }
    }
}
