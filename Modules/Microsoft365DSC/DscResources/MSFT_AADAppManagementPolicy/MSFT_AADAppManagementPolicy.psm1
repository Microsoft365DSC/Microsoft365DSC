using module ..\_Base\M365DSCResourceBase.psm1
using module ..\_Base\M365DSCComplexTypes.psm1

[DscResource()]
class AADAppManagementPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the policy.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Id of the policy.')]
    [System.String] $Id

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The description of the policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Denotes whether the policy is enabled.')]
    [System.Nullable[System.Boolean]] $IsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Restrictions that apply to an application or service principal object.')]
    [MSFT_AADAppManagementPolicyRestrictions] $Restrictions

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

    [System.String] $Filter

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [AADAppManagementPolicy] Get()
    {
        $instance = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADAppManagementPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID App Management Policy with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $instance = Get-MgBetaPolicyAppManagementPolicy -AppManagementPolicyId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Entra ID App Management Policy with Id {$($this.Id)}"
                    [array] $instance = Get-MgBetaPolicyAppManagementPolicy -All -ErrorAction Stop | Where-Object -Property DisplayName -EQ $this.DisplayName
                    if ($instance.Count -gt 1)
                    {
                        throw "Multiple App Management Policies with DisplayName {$($this.DisplayName)} were found. Specify the Id of the desired policy."
                    }
                }

                if ($null -eq $instance -or $instance.Count -eq 0)
                {
                    Write-Verbose -Message "Could not find the Entra ID App Management Policy with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            $restrictionsValue = ConvertFrom-M365DSCAppManagementRestriction -Restrictions $this.GetComplexValue($instance, 'Restrictions') `
                -DesiredRestrictions $this.Restrictions
            [M365DSCResourceBase]::FormatNestedDateTimes($restrictionsValue)

            Write-Verbose -Message "Found the Entra ID App Management Policy with DisplayName {$($this.DisplayName)}"
            $results = @{
                DisplayName  = $instance.DisplayName
                Id           = $instance.Id
                Description  = $instance.Description
                IsEnabled    = $instance.IsEnabled
                Restrictions = $restrictionsValue
                Ensure       = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID App Management Policy with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $setParameters.Remove('Id') | Out-Null
        if ($this.Ensure -eq 'Present' -and $null -ne $this.Restrictions)
        {
            $setParameters.Restrictions = ConvertTo-M365DSCAppManagementRestriction -Restrictions $this.Restrictions `
                -CurrentRestrictions $currentInstance.Restrictions
            [M365DSCResourceBase]::FormatNestedDateTimes($setParameters.Restrictions)
        }

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID App Management Policy with DisplayName {$($this.DisplayName)}"
            Write-Verbose -Message "Creating new App Management Policy {$($this.DisplayName)} with:`r`n$(ConvertTo-Json $setParameters -Depth 10)"
            New-MgBetaPolicyAppManagementPolicy -BodyParameter $setParameters
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID App Management Policy with DisplayName {$($this.DisplayName)}"
            Write-Verbose -Message "Updating App Management Policy {$($this.DisplayName)} with:`r`n$(ConvertTo-Json $setParameters -Depth 10)"
            Update-MgBetaPolicyAppManagementPolicy -AppManagementPolicyId $currentInstance.Id -BodyParameter $setParameters
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID App Management Policy with DisplayName {$($this.DisplayName)}"
            Remove-MgBetaPolicyAppManagementPolicy -AppManagementPolicyId $currentInstance.Id
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaPolicyAppManagementPolicy -Filter $this.Filter -All -ErrorAction Stop
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{
                    Type  = 'Normalize'
                    Paths = @(
                        'Restrictions.KeyCredentials[].MaxLifetime'
                        'Restrictions.PasswordCredentials[].MaxLifetime'
                    )
                    Using = 'FormatDuration'
                }
                @{
                    Type  = 'Normalize'
                    Paths = @(
                        'Restrictions.KeyCredentials[].RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.PasswordCredentials[].RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.Audiences.AzureAdMultipleOrgs.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.Audiences.PersonalMicrosoftAccount.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.IdentifierUris.NonDefaultUriAddition.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.IdentifierUris.UriAdditionWithoutUniqueTenantIdentifier.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.RedirectUris.UriWithBlockedDomain.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.RedirectUris.UriWithBlockedScheme.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.RedirectUris.UriWithoutAllowedDomain.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.RedirectUris.UriWithoutAllowedScheme.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ApplicationRestrictions.RedirectUris.UriWithWildcard.RestrictForAppsCreatedAfterDateTime'
                        'Restrictions.ServicePrincipalRestrictions.Credentials.CredentialAddition.RestrictForServicePrincipalsCreatedAfterDateTime'
                        'Restrictions.ServicePrincipalRestrictions.Credentials.ForeignServicePrincipalCredentialAddition.RestrictForServicePrincipalsCreatedAfterDateTime'
                    )
                    Using = 'FormatDateTime'
                }
            )
        }
    }
}

class MSFT_AADAppManagementPolicyRestrictions
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of keyCredential restrictions settings to be applied to an application or service principal.')]
    [MSFT_AADAppManagementPolicyRestrictionsCredential[]] $KeyCredentials

    [DscProperty()]
    [System.ComponentModel.Description('Collection of password restrictions settings to be applied to an application or service principal.')]
    [MSFT_AADAppManagementPolicyRestrictionsCredential[]] $PasswordCredentials

    [DscProperty()]
    [System.ComponentModel.Description('Restrictions that are applicable only to application objects to which the policy is attached.')]
    [MSFT_MicrosoftGraphCustomAppManagementApplicationConfiguration] $ApplicationRestrictions

    [DscProperty()]
    [System.ComponentModel.Description('Restrictions that are applicable only to service principal objects to which the policy is attached.')]
    [MSFT_MicrosoftGraphCustomAppManagementServicePrincipalConfiguration] $ServicePrincipalRestrictions
}

class MSFT_AADAppManagementPolicyRestrictionsCredential
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of display names or GUIDs of certificateBasedApplicationConfiguration objects that represent trusted certificate authorities. Used when restrictionType is set to trustedCertificateAuthority for keyCredentials.')]
    [System.String[]] $CertificateBasedApplicationConfigurationIds

    [DscProperty()]
    [System.ComponentModel.Description('Collection of custom security attribute exemptions. If an actor user or service principal has the custom security attribute defined in this section, they''re exempted from the restriction. This means that calls the user or service principal makes to create or update apps are exempt from this policy enforcement.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('String value that indicates the maximum lifetime for password expiration, defined as an ISO 8601 duration. For example, P4DT12H30M5S represents four days, 12 hours, 30 minutes, and five seconds. This property is required when restrictionType is set to passwordLifetime.')]
    [System.String] $MaxLifetime

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the date from which the policy restriction applies to newly created applications. For existing applications, the enforcement date can be retroactively applied.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of restriction being applied. The possible values are: passwordAddition, passwordLifetime, symmetricKeyAddition, symmetricKeyLifetime, customPasswordAddition, asymmetricKeyLifetime, trustedCertificateAuthority, and unknownFutureValue. Each value of restrictionType can be used only once per policy.')]
    [System.String] $RestrictionType

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [System.String] $State
}

class MSFT_MicrosoftGraphCustomAppManagementApplicationConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Property to restrict creation or update of apps based on their target signInAudience types.')]
    [MSFT_MicrosoftGraphAudiencesConfiguration] $Audiences

    [DscProperty()]
    [System.ComponentModel.Description('Configuration for identifierUris restrictions.')]
    [MSFT_MicrosoftGraphIdentifierUriConfiguration] $IdentifierUris

    [DscProperty()]
    [System.ComponentModel.Description('Configuration for redirect URI validation rules and restrictions.')]
    [MSFT_MicrosoftGraphRedirectUriConfiguration] $RedirectUris
}

class MSFT_MicrosoftGraphCustomAppManagementServicePrincipalConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Container for the credential-addition restrictions that apply to service principals targeted by this custom app management policy.')]
    [MSFT_MicrosoftGraphServicePrincipalCredentialConfiguration] $Credentials
}
