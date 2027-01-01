using module ..\_Base\M365DSCResourceBase.psm1
using module ..\_Base\M365DSCComplexTypes.psm1

[DscResource()]
class AADTenantAppManagementPolicy : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The display name of the policy.')]
    [System.String] $DisplayName

    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The description of the policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Denotes whether the policy is enabled.')]
    [System.Nullable[System.Boolean]] $IsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Restrictions that apply to an application  object.')]
    [MSFT_AADTenantAppManagementPolicyRestrictions] $ApplicationRestrictions

    [DscProperty()]
    [System.ComponentModel.Description('Restrictions that apply to a service principal  object.')]
    [MSFT_AADTenantAppManagementPolicyRestrictions] $ServicePrincipalRestrictions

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

    [AADTenantAppManagementPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADTenantAppManagementPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Entra ID Tenant App Management Policy'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = Get-MgBetaPolicyDefaultAppManagementPolicy -ErrorAction SilentlyContinue

                if ($null -eq $instance)
                {
                    throw 'Could not find the tenant app management policy.'
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            $appRestrictionsValue = ConvertFrom-M365DSCAppManagementRestriction -Restrictions $this.GetComplexValue($instance, 'ApplicationRestrictions') `
                -DesiredRestrictions $this.ApplicationRestrictions
            [M365DSCResourceBase]::FormatNestedDateTimes($appRestrictionsValue)
            $spnRestrictionsValue = ConvertFrom-M365DSCAppManagementRestriction -Restrictions $this.GetComplexValue($instance, 'ServicePrincipalRestrictions') `
                -DesiredRestrictions $this.ServicePrincipalRestrictions
            [M365DSCResourceBase]::FormatNestedDateTimes($spnRestrictionsValue)

            Write-Verbose -Message 'Found the Entra ID Tenant App Management Policy'
            $results = @{
                DisplayName                  = $instance.DisplayName
                Description                  = $instance.Description
                IsEnabled                    = $instance.IsEnabled
                ApplicationRestrictions      = $appRestrictionsValue
                ServicePrincipalRestrictions = $spnRestrictionsValue
                IsSingleInstance             = 'Yes'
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

        Write-Verbose -Message 'Setting configuration of the Entra ID Tenant App Management Policy'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        foreach ($propertyName in @('ApplicationRestrictions', 'ServicePrincipalRestrictions'))
        {
            if ($null -ne $this.$propertyName)
            {
                $setParameters.$propertyName = ConvertTo-M365DSCAppManagementRestriction -Restrictions $this.$propertyName `
                    -CurrentRestrictions $currentInstance.$propertyName
                [M365DSCResourceBase]::FormatNestedDateTimes($setParameters.$propertyName)
            }
        }
        $setParameters.Remove('IsSingleInstance') | Out-Null

        Write-Verbose -Message 'Updating the Default App Management Policy'
        Update-MgBetaPolicyDefaultAppManagementPolicy -BodyParameter $setParameters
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
        return Get-MgBetaPolicyDefaultAppManagementPolicy -ErrorAction Stop
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{
                    Type  = 'Normalize'
                    Paths = @(
                        'ApplicationRestrictions.KeyCredentials[].MaxLifetime'
                        'ApplicationRestrictions.PasswordCredentials[].MaxLifetime'
                        'ServicePrincipalRestrictions.KeyCredentials[].MaxLifetime'
                        'ServicePrincipalRestrictions.PasswordCredentials[].MaxLifetime'
                    )
                    Using = 'FormatDuration'
                }
                @{
                    Type  = 'Normalize'
                    Paths = @(
                        'ApplicationRestrictions.KeyCredentials[].RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.PasswordCredentials[].RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.Audiences.AzureAdMultipleOrgs.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.Audiences.PersonalMicrosoftAccount.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.IdentifierUris.NonDefaultUriAddition.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.IdentifierUris.UriAdditionWithoutUniqueTenantIdentifier.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.RedirectUris.UriWithBlockedDomain.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.RedirectUris.UriWithBlockedScheme.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.RedirectUris.UriWithoutAllowedDomain.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.RedirectUris.UriWithoutAllowedScheme.RestrictForAppsCreatedAfterDateTime'
                        'ApplicationRestrictions.RedirectUris.UriWithWildcard.RestrictForAppsCreatedAfterDateTime'
                        'ServicePrincipalRestrictions.KeyCredentials[].RestrictForAppsCreatedAfterDateTime'
                        'ServicePrincipalRestrictions.PasswordCredentials[].RestrictForAppsCreatedAfterDateTime'
                        'ServicePrincipalRestrictions.Credentials.CredentialAddition.RestrictForServicePrincipalsCreatedAfterDateTime'
                        'ServicePrincipalRestrictions.Credentials.ForeignServicePrincipalCredentialAddition.RestrictForServicePrincipalsCreatedAfterDateTime'
                    )
                    Using = 'FormatDateTime'
                }
            )
        }
    }
}

class MSFT_AADTenantAppManagementPolicyRestrictions
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of keyCredential restrictions settings to be applied to an application or service principal.')]
    [MSFT_AADTenantAppManagementPolicyRestrictionsCredential[]] $KeyCredentials

    [DscProperty()]
    [System.ComponentModel.Description('Collection of password restrictions settings to be applied to an application or service principal.')]
    [MSFT_AADTenantAppManagementPolicyRestrictionsCredential[]] $PasswordCredentials

    [DscProperty()]
    [System.ComponentModel.Description('Property to restrict creation or update of apps based on their target signInAudience types. Only valid for ApplicationRestrictions.')]
    [MSFT_MicrosoftGraphAudiencesConfiguration] $Audiences

    [DscProperty()]
    [System.ComponentModel.Description('Configuration object for restrictions on identifierUris property for an application. Only valid for ApplicationRestrictions.')]
    [MSFT_MicrosoftGraphIdentifierUriConfiguration] $IdentifierUris

    [DscProperty()]
    [System.ComponentModel.Description('Configuration object for redirect URI validation rules and restrictions for an application. Only valid for ApplicationRestrictions.')]
    [MSFT_MicrosoftGraphRedirectUriConfiguration] $RedirectUris

    [DscProperty()]
    [System.ComponentModel.Description('Configuration object for credential-addition restrictions for a service principal. Only valid for ServicePrincipalRestrictions.')]
    [MSFT_MicrosoftGraphServicePrincipalCredentialConfiguration] $Credentials
}

class MSFT_AADTenantAppManagementPolicyRestrictionsCredential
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
