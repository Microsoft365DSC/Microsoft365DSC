using module ..\_Base\M365DSCResourceBase.psm1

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

class MSFT_MicrosoftGraphAppManagementPolicyActorExemptions
{
    [DscProperty()]
    [System.ComponentModel.Description('The collection of customSecurityAttributeExemption to exempt from the policy enforcement. Limit of 5.')]
    [MSFT_MicrosoftGraphCustomSecurityAttributeStringValueExemption[]] $CustomSecurityAttributes
}

class MSFT_MicrosoftGraphCustomSecurityAttributeStringValueExemption
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.customSecurityAttributeStringValueExemption')]
    [System.String] $odataType

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Unique identifier with combination of the custom security attribute set name and attribute name (AttributeSetName_AttributeName).')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The possible values are: equals. If equals, the customSecurityAttributeExemption value is compared to match the custom security attribute value for the exemption to be applied. The comparison is case sensitive.')]
    [ValidateSet('equals')]
    [System.String] $Operator

    [DscProperty()]
    [System.ComponentModel.Description('Value representing custom security attribute value to compare against while evaluating the exemption.')]
    [System.String] $Value
}

class MSFT_MicrosoftGraphAudiencesConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Setting to allow or disallow creation of apps with multitenant signInAudience.')]
    [MSFT_MicrosoftGraphAudienceRestriction] $AzureAdMultipleOrgs

    [DscProperty()]
    [System.ComponentModel.Description('Setting to allow or disallow creation of apps with personal Microsoft account signInAudience.')]
    [MSFT_MicrosoftGraphAudienceRestriction] $PersonalMicrosoftAccount
}

class MSFT_MicrosoftGraphAudienceRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of custom security attribute exemptions. If an actor user or service principal has the custom security attribute defined in this section, they''re exempted from the restriction. This means that calls the user or service principal makes to create or update apps are exempt from this policy enforcement.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the date from which the policy restriction applies to newly created applications. For existing applications, the enforcement date can be retroactively applied.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('String value that indicates if the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphIdentifierUriConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Block new identifier URIs for applications, unless they are the "default" URI of the format api://{appId} or api://{tenantId}/{appId}.')]
    [MSFT_MicrosoftGraphIdentifierUriRestriction] $NonDefaultUriAddition

    [DscProperty()]
    [System.ComponentModel.Description('Block new identifier URIs for applications, unless they contain a unique tenant identifier like the tenant ID, appId (client ID), or verified domain. For example, api://{tenantId}/string, api://{appId}/string, {scheme}://string/{tenantId}, {scheme}://string/{appId}, https://{verified-domain.com}/path, {scheme}://{subdomain}.{verified-domain.com}/path.')]
    [MSFT_MicrosoftGraphIdentifierUriRestriction] $UriAdditionWithoutUniqueTenantIdentifier
}

class MSFT_MicrosoftGraphIdentifierUriRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of custom security attribute exemptions. If an actor user or service principal has the custom security attribute defined in this section, they''re exempted from the restriction. This means that calls the user or service principal makes to create or update apps are exempt from this policy enforcement.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('If true, the restriction isn''t enforced for applications that are configured to receive V2 tokens in Microsoft Entra ID; else, the restriction is enforced for those applications.')]
    [System.Nullable[System.Boolean]] $ExcludeAppsReceivingV2Tokens

    [DscProperty()]
    [System.ComponentModel.Description('If true, the restriction isn''t enforced for SAML applications in Microsoft Entra ID; else, the restriction is enforced for those applications.')]
    [System.Nullable[System.Boolean]] $ExcludeSaml

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the date from which the policy restriction applies to newly created applications. For existing applications, the enforcement date can be retroactively applied.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates if the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphRedirectUriConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies blocked domains for redirect URIs with global and platform-specific settings.')]
    [MSFT_MicrosoftGraphRedirectUriBlockedDomainConfiguration] $UriWithBlockedDomain

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies blocked URI schemes for redirect URIs with global and platform-specific settings and exempt format patterns.')]
    [MSFT_MicrosoftGraphRedirectUriBlockedSchemeConfiguration] $UriWithBlockedScheme

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies allowed domains for redirect URIs with global and platform-specific settings.')]
    [MSFT_MicrosoftGraphRedirectUriAllowedDomainConfiguration] $UriWithoutAllowedDomain

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies allowed URI schemes for redirect URIs with global and platform-specific settings.')]
    [MSFT_MicrosoftGraphRedirectUriAllowedSchemeConfiguration] $UriWithoutAllowedScheme

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that controls the use of wildcard patterns in redirect URIs with configurable exceptions.')]
    [MSFT_MicrosoftGraphRedirectUriWildcardConfiguration] $UriWithWildcard
}

class MSFT_MicrosoftGraphRedirectUriAllowedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are allowed globally across all platforms. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $AllowedDomains

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed domain configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed domain configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed domain configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriAllowedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are allowed globally across all platforms. Schemes refer to URI schemes as defined in RFC 3986 section 3.1. The value "*" can be used to allow any scheme.')]
    [System.String[]] $AllowedSchemes

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed scheme configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed scheme configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific allowed scheme configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriBlockedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are blocked globally across all platforms. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $BlockedDomains

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked domain configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked domain configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked domain configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriBlockedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are blocked globally across all platforms. Schemes refer to URI schemes as defined in RFC 3986 section 3.1.')]
    [System.String[]] $BlockedSchemes

    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI patterns that are exempt from the blocked scheme restrictions. Patterns must follow specific validation rules for standard URI formats or URN formats.')]
    [System.String[]] $ExemptFormats

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked scheme configuration for public client applications (native/mobile apps).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration] $PublicClient

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked scheme configuration for single-page applications (SPAs).')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration] $Spa

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('Platform-specific blocked scheme configuration for web applications.')]
    [MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration] $Web
}

class MSFT_MicrosoftGraphRedirectUriWildcardConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Applications or service principals that are exempt from this restriction.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('Configuration that specifies exceptions to the wildcard restriction, such as allowing wildcards for specific trusted domains.')]
    [MSFT_MicrosoftGraphRedirectUriWildcardExcludeFormats] $ExcludeFormats

    [DscProperty()]
    [System.ComponentModel.Description('Date and time when this restriction starts applying to newly created applications. Applications created before this date are not affected.')]
    [System.String] $RestrictForAppsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, the restriction isn''t evaluated or enforced. If audit, the restriction is evaluated but not enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphRedirectUriPlatformAllowedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are allowed for this specific platform. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $AllowedDomains
}

class MSFT_MicrosoftGraphRedirectUriPlatformAllowedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are allowed for this specific platform. Schemes refer to URI schemes as defined in RFC 3986 section 3.1. The value "*" can be used to allow any scheme for this platform.')]
    [System.String[]] $AllowedSchemes
}

class MSFT_MicrosoftGraphRedirectUriPlatformBlockedDomainConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names that are blocked for this specific platform. Domain validation follows RFC 3986 (URI syntax, section 3.2.2 for the host component). Domain matching is case-insensitive and exact; wildcards are not supported.')]
    [System.String[]] $BlockedDomains
}

class MSFT_MicrosoftGraphRedirectUriPlatformBlockedSchemeConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI schemes that are blocked for this specific platform. Schemes refer to URI schemes as defined in RFC 3986 section 3.1.')]
    [System.String[]] $BlockedSchemes

    [DscProperty()]
    [System.ComponentModel.Description('Collection of URI patterns that are exempt from the blocked scheme restrictions for this platform. Patterns must follow specific validation rules for standard URI formats or URN formats.')]
    [System.String[]] $ExemptFormats
}

class MSFT_MicrosoftGraphRedirectUriWildcardExcludeFormats
{
    [DscProperty()]
    [System.ComponentModel.Description('When true, blocks the use of wildcards in the path portion of redirect URIs. When false, allows wildcards in paths.')]
    [System.Nullable[System.Boolean]] $ExcludeWildcardsInPath

    [DscProperty()]
    [System.ComponentModel.Description('Collection of domain names where wildcards in the path portion of redirect URIs are blocked. Accepts only valid host names (no wildcards) as defined in RFC 3986 section 3.2.2. For example, login.microsoft.com or contoso.com.')]
    [System.String[]] $ExcludeWildcardsInPathWithDomains
}

class MSFT_MicrosoftGraphServicePrincipalCredentialConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Restriction that blocks all credential additions to service principals in scope, regardless of where their backing application is registered.')]
    [MSFT_MicrosoftGraphServicePrincipalCredentialAdditionRestriction] $CredentialAddition

    [DscProperty()]
    [System.ComponentModel.Description('Restriction that blocks adding credentials only to service principals whose backing application is registered in a different tenant. Home-tenant service principals are unaffected.')]
    [MSFT_MicrosoftGraphForeignServicePrincipalCredentialAdditionRestriction] $ForeignServicePrincipalCredentialAddition
}

class MSFT_MicrosoftGraphServicePrincipalCredentialAdditionRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Custom security attribute conditions that exempt calling users or service principals from this restriction when they add credentials to a target service principal. Exemptions apply only to the restriction instance that declares them.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('true if additions of key (certificate) credentials are exempt from this restriction; otherwise, false. Default is false.')]
    [System.Nullable[System.Boolean]] $ExcludeKeyCredentials

    [DscProperty()]
    [System.ComponentModel.Description('true if additions of password (secret) credentials are exempt from this restriction; otherwise, false. Default is false.')]
    [System.Nullable[System.Boolean]] $ExcludePasswordCredentials

    [DscProperty()]
    [System.ComponentModel.Description('true to allow addition of certificates required by the SAML protocol; otherwise, false. Default is false.')]
    [System.Nullable[System.Boolean]] $ExcludeSaml

    [DscProperty()]
    [System.ComponentModel.Description('If set, applies the restriction only to service principals created after this timestamp in the tenant that contains them. A null value applies the restriction to all otherwise-in-scope service principals, regardless of creation time.')]
    [System.String] $RestrictForServicePrincipalsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated and enforced. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, it isn''t evaluated or enforced. If audit, the restriction is evaluated and the result is recorded, but the restriction isn''t enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}

class MSFT_MicrosoftGraphForeignServicePrincipalCredentialAdditionRestriction
{
    [DscProperty()]
    [System.ComponentModel.Description('Custom security attribute conditions that exempt calling users or service principals from this restriction when they add credentials to a target service principal. Exemptions apply only to the restriction instance that declares them.')]
    [MSFT_MicrosoftGraphAppManagementPolicyActorExemptions] $ExcludeActors

    [DscProperty()]
    [System.ComponentModel.Description('If set, applies the restriction only to service principals created after this timestamp in the tenant that contains them. A null value applies the restriction to all otherwise-in-scope service principals, regardless of creation time.')]
    [System.String] $RestrictForServicePrincipalsCreatedAfterDateTime

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the restriction is evaluated and enforced. The possible values are: enabled, disabled, audit. If enabled, the restriction is evaluated and enforced. If disabled, it isn''t evaluated or enforced. If audit, the restriction is evaluated and the result is recorded, but the restriction isn''t enforced.')]
    [ValidateSet('enabled', 'disabled', 'audit')]
    [System.String] $State
}
