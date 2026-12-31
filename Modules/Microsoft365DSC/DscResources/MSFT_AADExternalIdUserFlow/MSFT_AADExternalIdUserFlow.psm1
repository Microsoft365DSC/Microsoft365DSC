using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADExternalIdUserFlow : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Display names or application ids of the applications on which the user flow should trigger.')]
    [System.String[]] $Applications

    [DscProperty()]
    [System.ComponentModel.Description('The display configuration of attributes being collected on the attribute collection page. The order of the attributes is the order on the page. The attribute email is required.')]
    [MSFT_MicrosoftGraphAuthenticationAttributeCollectionInputConfiguration[]] $Attributes

    [DscProperty()]
    [System.ComponentModel.Description('The description of the events policy.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name for the events policy.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Display names or ids of the identity providers that user can sign in or sign up with. At least one identity provider must be specified.')]
    [System.String[]] $IdentityProviders

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether the authentication flow includes an option to sign up (create account) and sign in. Default value is false meaning only sign in is enabled.')]
    [System.Nullable[System.Boolean]] $IsSignUpAllowed

    [DscProperty()]
    [System.ComponentModel.Description('The description of the attribute collection page.')]
    [System.String] $PageDescription

    [DscProperty()]
    [System.ComponentModel.Description('The title of the attribute collection page.')]
    [System.String] $PageTitle

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the user flow exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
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

    [System.String] $Filter

    [AADExternalIdUserFlow] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADExternalIdUserFlow]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra External ID User Flow with Id {$($this.Id)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaIdentityAuthenticationEventFlow -AuthenticationEventsFlowId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaIdentityAuthenticationEventFlow `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")' and isof('microsoft.graph.externalUsersSelfServiceSignUpEventsFlow')" `
                        -NoPageSize `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Entra External ID User Flow with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Entra External ID User Flow with Id {$($this.Id)}"

            $applicationNames = @()
            foreach ($includedApplication in $getValue.conditions.applications.includeApplications)
            {
                $applicationName = $includedApplication.appId
                if ($applicationName -notin $this.Applications)
                {
                    $application = Get-MgBetaApplication -Filter "appId eq '$applicationName'" -Property 'displayName' -ErrorAction Stop
                    if ($null -ne $application)
                    {
                        $applicationName = $application.DisplayName
                    }
                }
                $applicationNames += $applicationName
            }

            $identityProviderNames = @()
            foreach ($linkedIdentityProvider in $getValue.onAuthenticationMethodLoadStart.identityProviders)
            {
                $identityProviderName = $linkedIdentityProvider.displayName
                if ([System.String]::IsNullOrEmpty($identityProviderName) -or $linkedIdentityProvider.id -in $this.IdentityProviders)
                {
                    $identityProviderName = $linkedIdentityProvider.id
                }
                $identityProviderNames += $identityProviderName
            }

            $attributePage = $getValue.onAttributeCollection.attributeCollectionPage.views | Select-Object -First 1
            foreach ($attributeInput in $attributePage.inputs)
            {
                # The id of a custom attribute contains an application id of the tenant.
                if ($attributeInput.attribute -like 'extension_*' -and $attributeInput.attribute -notin $this.Attributes.Attribute)
                {
                    $customAttribute = $getValue.onAttributeCollection.attributes | Where-Object -Property id -EQ $attributeInput.attribute
                    $attributeInput.attribute = $customAttribute.displayName
                }
            }

            $result = @{
                Applications      = $applicationNames
                Attributes        = $this.GetComplexValue(@{ Attributes = $attributePage.inputs }, 'Attributes')
                Description       = $getValue.Description
                DisplayName       = $getValue.DisplayName
                Id                = $getValue.Id
                IdentityProviders = $identityProviderNames
                IsSignUpAllowed   = $getValue.onInteractiveAuthFlowStart.isSignUpAllowed
                PageDescription   = $attributePage.description
                PageTitle         = $attributePage.title
                Ensure            = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra External ID User Flow with Id {$($this.Id)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $applicationIds = @()
            $identityProviderIds = @()
            $attributeInputs = @()
            if ($this.Ensure -eq 'Present')
            {
                foreach ($application in $this.Applications)
                {
                    $parsedId = [System.Guid]::Empty
                    if ([System.Guid]::TryParse($application, [ref] $parsedId))
                    {
                        $applicationIds += $application
                        continue
                    }

                    $matchingApplications = @(Get-MgBetaApplication -Filter "displayName eq '$($application -replace "'", "''")'" -Property 'appId' -ErrorAction Stop)
                    if ($matchingApplications.Count -gt 1)
                    {
                        throw "Several applications have the name {$application}. Specify the application id for the Entra External ID User Flow {$($this.DisplayName)}."
                    }

                    if ($matchingApplications.Count -eq 0)
                    {
                        Write-Warning -Message "Could not find the application {$application} for the Entra External ID User Flow {$($this.DisplayName)}. It will be skipped."
                        continue
                    }
                    $applicationIds += $matchingApplications[0].AppId
                }

                if ($null -ne $this.IdentityProviders)
                {
                    $availableIdentityProviders = Get-MgBetaIdentityProvider -All -NoPageSize -ErrorAction Stop
                    foreach ($identityProvider in $this.IdentityProviders)
                    {
                        $matchingIdentityProvider = $availableIdentityProviders |
                            Where-Object -FilterScript { $_.id -eq $identityProvider -or $_.displayName -eq $identityProvider } |
                            Select-Object -First 1
                        if ($null -eq $matchingIdentityProvider)
                        {
                            Write-Warning -Message "Could not find the identity provider {$identityProvider} for the Entra External ID User Flow {$($this.DisplayName)}. It will be skipped."
                            continue
                        }
                        $identityProviderIds += $matchingIdentityProvider.id
                    }

                    if ($identityProviderIds.Count -eq 0)
                    {
                        throw "The Entra External ID User Flow {$($this.DisplayName)} needs at least one existing identity provider."
                    }
                }

                if ($null -ne $this.Attributes)
                {
                    $userFlowAttributes = Get-MgBetaIdentityUserFlowAttribute -All -ErrorAction Stop
                    foreach ($attributeInput in $boundParameters.attributes)
                    {
                        $matchingAttribute = $userFlowAttributes | Where-Object -Property id -EQ $attributeInput.attribute
                        if ($null -eq $matchingAttribute)
                        {
                            $matchingAttribute = $userFlowAttributes | Where-Object -Property displayName -EQ $attributeInput.attribute | Select-Object -First 1
                        }

                        if ($null -eq $matchingAttribute)
                        {
                            Write-Warning -Message "Could not find the user attribute {$($attributeInput.attribute)} for the Entra External ID User Flow {$($this.DisplayName)}. It will be skipped."
                            continue
                        }
                        $attributeInput.attribute = $matchingAttribute.id
                        $attributeInputs += $attributeInput
                    }
                }
            }

            $flowParameters = @{
                '@odata.type' = '#microsoft.graph.externalUsersSelfServiceSignUpEventsFlow'
                displayName   = $this.DisplayName
            }
            if ($boundParameters.ContainsKey('Description'))
            {
                $flowParameters.description = $this.Description
            }
            if ($null -ne $this.IsSignUpAllowed)
            {
                $flowParameters.onInteractiveAuthFlowStart = @{
                    '@odata.type'   = '#microsoft.graph.onInteractiveAuthFlowStartExternalUsersSelfServiceSignUp'
                    isSignUpAllowed = $this.IsSignUpAllowed
                }
            }
            $attributePage = @{}
            if ($null -ne $this.Attributes)
            {
                $attributePage.inputs = $attributeInputs
            }
            if ($boundParameters.ContainsKey('PageDescription'))
            {
                $attributePage.description = $this.PageDescription
            }
            if ($boundParameters.ContainsKey('PageTitle'))
            {
                $attributePage.title = $this.PageTitle
            }
            if ($attributePage.Count -gt 0)
            {
                $flowParameters.onAttributeCollection = @{
                    '@odata.type'           = '#microsoft.graph.onAttributeCollectionExternalUsersSelfServiceSignUp'
                    attributeCollectionPage = @{
                        views = @($attributePage)
                    }
                }
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Entra External ID User Flow with Id {$($this.Id)}"

                $flowParameters.onAuthenticationMethodLoadStart = @{
                    '@odata.type'     = '#microsoft.graph.onAuthenticationMethodLoadStartExternalUsersSelfServiceSignUp'
                    identityProviders = @($identityProviderIds | ForEach-Object -Process { @{ id = $_ } })
                }
                if ($applicationIds.Count -gt 0)
                {
                    $flowParameters.conditions = @{
                        applications = @{
                            includeApplications = @($applicationIds | ForEach-Object -Process { @{ appId = $_ } })
                        }
                    }
                }
                if ($attributeInputs.Count -gt 0)
                {
                    $flowParameters.onAttributeCollection.attributes = @($attributeInputs | ForEach-Object -Process { @{ id = $_.attribute } })
                }

                New-MgBetaIdentityAuthenticationEventFlow -BodyParameter $flowParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Entra External ID User Flow with Id {$($this.Id)}"

                $flowId = $currentInstance.Id
                $currentFlow = Get-MgBetaIdentityAuthenticationEventFlow -AuthenticationEventsFlowId $flowId -ErrorAction Stop
                $graphUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl

                if ($null -ne $this.Applications)
                {
                    $currentApplicationIds = $currentFlow.conditions.applications.includeApplications.appId
                    foreach ($applicationId in $applicationIds)
                    {
                        if ($applicationId -in $currentApplicationIds)
                        {
                            continue
                        }

                        Write-Verbose -Message "Adding application {$applicationId} to user flow {$($this.DisplayName)}"
                        New-MgBetaIdentityAuthenticationEventFlowIncludeApplication -AuthenticationEventsFlowId $flowId -BodyParameter @{ appId = $applicationId } | Out-Null
                    }
                    foreach ($applicationId in $currentApplicationIds)
                    {
                        if ($applicationId -in $applicationIds)
                        {
                            continue
                        }

                        Write-Verbose -Message "Removing application {$applicationId} from user flow {$($this.DisplayName)}"
                        Remove-MgBetaIdentityAuthenticationEventFlowIncludeApplication -AuthenticationEventsFlowId $flowId -AuthenticationConditionApplicationAppId $applicationId | Out-Null
                    }
                }

                if ($null -ne $this.IdentityProviders)
                {
                    # A user flow needs at least one identity provider at any time.
                    $currentIdentityProviderIds = $currentFlow.onAuthenticationMethodLoadStart.identityProviders.id
                    foreach ($identityProviderId in $identityProviderIds)
                    {
                        if ($identityProviderId -in $currentIdentityProviderIds)
                        {
                            continue
                        }

                        Write-Verbose -Message "Adding identity provider {$identityProviderId} to user flow {$($this.DisplayName)}"
                        New-MgBetaIdentityAuthenticationEventFlowAsOnAuthenticationMethodLoadStartExternalUserSelfServiceSignUpIdentityProviderByRef -AuthenticationEventsFlowId $flowId -BodyParameter @{ '@odata.id' = "$($graphUrl)beta/identity/identityProviders/$identityProviderId" } | Out-Null
                    }
                    foreach ($identityProviderId in $currentIdentityProviderIds)
                    {
                        if ($identityProviderId -in $identityProviderIds)
                        {
                            continue
                        }

                        Write-Verbose -Message "Removing identity provider {$identityProviderId} from user flow {$($this.DisplayName)}"
                        Remove-MgBetaIdentityAuthenticationEventFlowAsOnAuthenticationMethodLoadStartExternalUserSelfServiceSignUpIdentityProviderBaseByRef -AuthenticationEventsFlowId $flowId -IdentityProviderBaseId $identityProviderId | Out-Null
                    }
                }

                if ($null -ne $this.Attributes)
                {
                    $attributeIds = $attributeInputs.attribute
                    $currentAttributeIds = $currentFlow.onAttributeCollection.attributes.id
                    foreach ($attributeId in $attributeIds)
                    {
                        if ($attributeId -in $currentAttributeIds)
                        {
                            continue
                        }

                        Write-Verbose -Message "Adding attribute {$attributeId} to user flow {$($this.DisplayName)}"
                        New-MgBetaIdentityAuthenticationEventFlowAsOnGraphAPretributeCollectionExternalUserSelfServiceSignUpAttributeByRef -AuthenticationEventsFlowId $flowId -BodyParameter @{ '@odata.id' = "$($graphUrl)beta/identity/userFlowAttributes/$attributeId" } | Out-Null
                    }
                    foreach ($attributeId in $currentAttributeIds)
                    {
                        if ($attributeId -in $attributeIds)
                        {
                            continue
                        }

                        Write-Verbose -Message "Removing attribute {$attributeId} from user flow {$($this.DisplayName)}"
                        Remove-MgBetaIdentityAuthenticationEventFlowAsOnGraphAPretributeCollectionExternalUserSelfServiceSignUpAttributeIdentityUserFlowAttributeByRef -AuthenticationEventsFlowId $flowId -IdentityUserFlowAttributeId $attributeId | Out-Null
                    }
                }

                if ($attributePage.Count -gt 0)
                {
                    # An update replaces the whole page.
                    $currentAttributePage = $currentFlow.onAttributeCollection.attributeCollectionPage.views | Select-Object -First 1
                    foreach ($propertyName in @('inputs', 'description', 'title'))
                    {
                        if (-not $attributePage.ContainsKey($propertyName))
                        {
                            $attributePage.$propertyName = $currentAttributePage.$propertyName
                        }
                    }
                }

                Update-MgBetaIdentityAuthenticationEventFlow -AuthenticationEventsFlowId $flowId -BodyParameter $flowParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Entra External ID User Flow with Id {$($this.Id)}"

                Remove-MgBetaIdentityAuthenticationEventFlow -AuthenticationEventsFlowId $currentInstance.Id | Out-Null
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

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            PostProcessing = {
                param($DesiredValues, $CurrentValues, $ValuesToCheck, $PostProcessingArgs)
                if ([M365DSCResourceBase]::IsReportContext($PostProcessingArgs) -or
                    $null -eq $DesiredValues.Attributes)
                {
                    return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
                }

                # The comparison of lists ignores the order, which is the order on the page.
                $DesiredValues.AttributeOrder = $DesiredValues.Attributes.Attribute -join ', '
                $CurrentValues.AttributeOrder = $CurrentValues.Attributes.Attribute -join ', '
                $ValuesToCheck.AttributeOrder = $DesiredValues.AttributeOrder

                return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
            }
        }
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        $baseFilter = "isof('microsoft.graph.externalUsersSelfServiceSignUpEventsFlow')"
        $mergedFilter = $baseFilter
        if (-not [System.String]::IsNullOrEmpty($this.Filter))
        {
            $mergedFilter = "($baseFilter) and ($($this.Filter))"
        }
        return Get-MgBetaIdentityAuthenticationEventFlow -All -Filter $mergedFilter -NoPageSize -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Id          = $Instance.Id
            DisplayName = $Instance.DisplayName
        }
    }
}

class MSFT_MicrosoftGraphAuthenticationAttributeCollectionOptionConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('The label of the option that will be displayed to user, unless overridden.')]
    [System.String] $Label

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The value of the option that will be stored.')]
    [System.String] $Value
}

class MSFT_MicrosoftGraphAuthenticationAttributeCollectionInputConfiguration
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The built-in or custom attribute for which a value is being collected.')]
    [System.String] $Attribute

    [DscProperty()]
    [System.ComponentModel.Description('The default value of the attribute displayed to the end user. The capability to set the default value isn''t available through the Microsoft Entra admin center.')]
    [System.String] $DefaultValue

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether the attribute is editable by the end user.')]
    [System.Nullable[System.Boolean]] $Editable

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether the attribute is displayed to the end user. The capability to hide isn''t available through the Microsoft Entra admin center.')]
    [System.Nullable[System.Boolean]] $Hidden

    [DscProperty()]
    [System.ComponentModel.Description('The type of input field. The possible values are: text, radioSingleSelect, checkboxMultiSelect, boolean.')]
    [ValidateSet('text', 'radioSingleSelect', 'checkboxMultiSelect', 'boolean')]
    [System.String] $InputType

    [DscProperty()]
    [System.ComponentModel.Description('The label of the attribute field that''s displayed to end user, unless overridden.')]
    [System.String] $Label

    [DscProperty()]
    [System.ComponentModel.Description('The option values for certain multiple-option input types.')]
    [MSFT_MicrosoftGraphAuthenticationAttributeCollectionOptionConfiguration[]] $Options

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether the field is required.')]
    [System.Nullable[System.Boolean]] $Required

    [DscProperty()]
    [System.ComponentModel.Description('The regex for the value of the field. For more information about the supported regexes, see validationRegEx values for inputType objects. To understand how to specify regexes, see the Regular expressions cheat sheet.')]
    [System.String] $ValidationRegEx

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether Microsoft Entra ID stores the value that it collects.')]
    [System.Nullable[System.Boolean]] $WriteToDirectory
}
