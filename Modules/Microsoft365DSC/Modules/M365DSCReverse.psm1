#region Push Notifications
$Global:M365DSCPushNotificationsURI = $null
$Global:M365DSCPushNotificationsHeaders = $null
$Global:M365DSCPushNotificationsBody = $null
#endregion

$Script:ConnectionMode = $null
$Script:M365DSCExportComponentNames = $null

<#
.SYNOPSIS
    Orchestrates a reverse extraction of Microsoft 365 tenant configuration.

.DESCRIPTION
    Coordinates the end-to-end reverse DSC export flow, including authentication validation, workload/resource selection, configuration data generation, and resource export execution.
    This function is the bridge between export entry points and the ReverseDSC extraction pipeline.

.PARAMETER Credential
    Specifies the credential used for delegated authentication.

.PARAMETER Components
    Specifies resource component names to export.

.PARAMETER ExcludeComponents
    Specifies resource component names to exclude from export.

.PARAMETER AllComponents
    Indicates that all components should be considered for export.

.PARAMETER Path
    Specifies the destination path for generated files.

.PARAMETER FileName
    Specifies the output file name for the generated configuration.

.PARAMETER ConfigurationName
    Specifies the DSC configuration name to generate.

.PARAMETER Workloads
    Specifies workload names used to derive exportable components.

.PARAMETER Mode
    Specifies the export mode.

.PARAMETER GenerateInfo
    Indicates whether additional resource information should be generated.

.PARAMETER Filters
    Specifies resource-level filters used to limit exported instances. A value is one filter string
    or a list of filter strings, and the resource exports once per list entry.

.PARAMETER ApplicationId
    Specifies the application id used for app-based authentication.

.PARAMETER ApplicationSecret
    Specifies the application secret used for app-based authentication.

.PARAMETER TenantId
    Specifies the tenant id or tenant domain used for authentication.

.PARAMETER CertificateThumbprint
    Specifies the certificate thumbprint used for app-based authentication.

.PARAMETER CertificatePath
    Specifies the certificate file path used for app-based authentication.

.PARAMETER CertificatePassword
    Specifies the certificate password used to read the certificate file.

.PARAMETER ManagedIdentity
    Indicates that managed identity authentication should be used.

.PARAMETER AccessTokens
    Specifies one or more pre-acquired access tokens to use.

.PARAMETER SubscriptionId
    Specifies the Azure subscription id used by Azure-backed resources.

.PARAMETER Validate
    Indicates whether extracted configuration should be validated.

.PARAMETER Parallel
    Indicates whether resource extraction should run in parallel.

.PARAMETER ThrottleLimit
    Specifies the number of parallel workers. Default: 3.

.PARAMETER ResourceSettings
    Specifies resource settings metadata used during extraction.

.PARAMETER WithStatistics
    Indicates whether extraction statistics should be collected and emitted.

.PARAMETER IncludeDependencies
    Indicates whether dependency relationships should be included in output.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable
#>
function Start-M365DSCConfigurationExtract
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param(
        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential,

        [Parameter()]
        [System.String[]]
        $Components,

        [Parameter()]
        [System.String[]]
        $ExcludeComponents,

        [Parameter()]
        [Switch]
        $AllComponents,

        [Parameter()]
        [System.String]
        $Path,

        [Parameter()]
        [System.String]
        $FileName,

        [Parameter()]
        [System.String]
        $ConfigurationName = 'M365TenantConfig',

        [Parameter()]
        [ValidateSet('AAD', 'ADO', 'AZURE', 'COMMERCE', 'DEFENDER', 'EXO', 'FABRIC', 'INTUNE', 'O365', 'OD', 'PLACES', 'PLANNER', 'PP', 'SC', 'SENTINEL', 'SH', 'SPO', 'TEAMS', 'VIVA')]
        [System.String[]]
        $Workloads,

        [Parameter()]
        [ValidateSet('Default', 'Full')]
        [System.String]
        $Mode = 'Default',

        [Parameter()]
        [System.Boolean]
        $GenerateInfo = $false,

        [Parameter()]
        [System.Collections.Hashtable]
        $Filters,

        [Parameter()]
        [System.String]
        $ApplicationId,

        # TODO: Change to PSCredential during next breaking change
        [Parameter()]
        [System.String]
        $ApplicationSecret,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.String]
        $CertificateThumbprint,

        [Parameter()]
        [System.String]
        $CertificatePath,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $CertificatePassword,

        [Parameter()]
        [Switch]
        $ManagedIdentity,

        [Parameter()]
        [System.String[]]
        $AccessTokens,

        [Parameter()]
        [System.String]
        $SubscriptionId,

        [Parameter()]
        [Switch]
        $Validate,

        [Parameter()]
        [Switch]
        $Parallel,

        [Parameter()]
        [ValidateRange(1, [System.Int32]::MaxValue)]
        [System.Int32]
        $ThrottleLimit = 3,

        [Parameter()]
        [System.Collections.Generic.Dictionary[System.String, System.Object]]
        $ResourceSettings,

        [Parameter()]
        [Switch]
        $WithStatistics,

        [Parameter()]
        [Switch]
        $IncludeDependencies
    )

    # Start by checking to see if a new version of the tool is available in the PowerShell Gallery
    try
    {
        Write-Verbose -Message 'Testing Module Validity'
        Test-M365DSCModuleValidity
    }
    catch
    {
        Add-M365DSCEvent -Message $_ -Source 'M365DSCReverse::Test-M365DSCModuleValidity'
    }

    $pushedLocation = $false
    $Global:PartialExportFileName = $null
    try
    {
        $shouldOpenOutputDirectory = $false
        #region Prompt the user for a location to save the extract and generate the files
        if ([System.String]::IsNullOrEmpty($Path))
        {
            $shouldOpenOutputDirectory = $true
            $OutputDSCPath = Read-Host "`r`nDestination Path"
        }
        else
        {
            $OutputDSCPath = $Path
        }

        if ([System.String]::IsNullOrEmpty($OutputDSCPath))
        {
            $OutputDSCPath = '.'
        }

        while ((Test-Path -LiteralPath $OutputDSCPath -PathType Container -ErrorAction SilentlyContinue) -eq $false)
        {
            try
            {
                Write-M365DSCHost -Message "Directory `"$OutputDSCPath`" doesn't exist; creating..."
                $null = New-Item -Path $OutputDSCPath -ItemType Directory -ErrorAction Stop
                break
            }
            catch
            {
                # Prompts again only for a destination that was entered interactively
                if (-not $shouldOpenOutputDirectory)
                {
                    throw "Could not create the output folder {$OutputDSCPath}. $($_.Exception.Message)"
                }
                Write-Warning "$($_.Exception.Message)"
                Write-Warning "Could not create folder $OutputDSCPath!"
            }
            $OutputDSCPath = Read-Host 'Please Provide Output Folder for DSC Configuration (will be created as necessary)'
        }
        $OutputDSCPath = (Resolve-Path -LiteralPath $OutputDSCPath).ProviderPath
        <## Ensures the path we specify ends with a Slash, in order to make sure the resulting file path is properly structured. #>
        if (-not $OutputDSCPath.EndsWith('\') -and -not $OutputDSCPath.EndsWith('/'))
        {
            $OutputDSCPath += [System.IO.Path]::DirectorySeparatorChar
        }
        Push-Location -LiteralPath $OutputDSCPath -ErrorAction Stop
        $pushedLocation = $true
        #endregion

        $Global:PartialExportFileName = "$(New-Guid).partial.ps1"

        # Telemetry parameters initialization
        $Global:M365DSCExportResourceTypes = @()
        $Global:M365DSCExportResourceInstancesCount = 0

        $M365DSCExportStartTime = [System.DateTime]::Now

        if ($null -ne $Workloads)
        {
            $Workloads = $Workloads | Select-Object -Unique
        }
        $allResources = Get-M365DSCAllResources
        $selection = Resolve-M365DSCExportComponent -AllResources $allResources -Components $Components `
            -Workloads $Workloads -Mode $Mode -ExcludeComponents $ExcludeComponents
        if ($null -eq $selection)
        {
            return
        }
        $resourcesToSkip = $selection.ResourcesToSkip
        $notExportedResources = $selection.InvalidComponents

        # Check to validate that based on the received authentication parameters
        # we are allowed to export the selected components.
        $AuthMethods = @()

        Write-M365DSCHost -Message ' '
        Write-M365DSCHost -Message 'Authentication methods specified:'
        if ($null -ne $Credential -and `
                [System.String]::IsNullOrEmpty($ApplicationId) )
        {
            Write-M365DSCHost -Message '- Credentials'
            $AuthMethods += 'Credentials'
        }
        if ($null -ne $Credential -and `
                [System.String]::IsNullOrEmpty($ApplicationId) -and `
                -not [System.String]::IsNullOrEmpty($TenantId))
        {
            Write-M365DSCHost -Message '- Credentials with Tenant Id'
            $AuthMethods += 'CredentialsWithTenantId'
        }
        if ($null -ne $Credential -and `
                -not [System.String]::IsNullOrEmpty($ApplicationId))
        {
            Write-M365DSCHost -Message '- CredentialsWithApplicationId'
            $AuthMethods += 'CredentialsWithApplicationId'
        }
        if (-not [System.String]::IsNullOrEmpty($CertificateThumbprint))
        {
            Write-M365DSCHost -Message '- Service Principal with Certificate Thumbprint'
            $AuthMethods += 'CertificateThumbprint'
        }

        if (-not [System.String]::IsNullOrEmpty($CertificatePath))
        {
            Write-M365DSCHost -Message '- Service Principal with Certificate Path'
            $AuthMethods += 'CertificatePath'
        }

        if (-not [System.String]::IsNullOrEmpty($ApplicationSecret))
        {
            Write-M365DSCHost -Message '- Service Principal with Application Secret'
            $AuthMethods += 'ApplicationWithSecret'
        }

        if ($ManagedIdentity.IsPresent)
        {
            Write-M365DSCHost -Message '- Managed Identity'
            $AuthMethods += 'ManagedIdentity'
        }

        if ($null -ne $AccessTokens)
        {
            Write-M365DSCHost -Message '- Access Tokens'
            $AuthMethods += 'AccessTokens'
        }

        Write-M365DSCHost -Message ' '

        Write-Verbose -Message 'Based on provided parameters, retrieving the most secure authentication method to use.'
        $supportedResources = Get-M365DSCComponentsWithMostSecureAuthenticationType -AuthenticationMethod $AuthMethods `
            -Resources $selection.SelectedResources
        $authMethodByResource = @{}
        foreach ($supportedResource in $supportedResources)
        {
            $authMethodByResource[$supportedResource.Resource] = $supportedResource.AuthMethod
        }

        $authenticationParameters = @{
            AuthenticationMethods = @($authMethodByResource.Values | Select-Object -Unique)
            Credential            = $Credential
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            ApplicationSecret     = $ApplicationSecret
            CertificateThumbprint = $CertificateThumbprint
            CertificatePath       = $CertificatePath
            CertificatePassword   = $CertificatePassword
            ManagedIdentity       = $ManagedIdentity
            AccessTokens          = $AccessTokens
        }
        $authParametersByMethod = Get-M365DSCExportAuthenticationParameter @authenticationParameters

        $resourcesNotSupported = @()
        foreach ($resource in $selection.SelectedResources)
        {
            if (-not $authMethodByResource.ContainsKey($resource))
            {
                $resourcesNotSupported += $resource
            }
        }
        if ($resourcesNotSupported.Count -gt 0)
        {
            Write-Warning -Message "Based on the provided Authentication parameters, the following resources cannot be extracted: $($resourcesNotSupported -join ',')"
            $resourcesToSkip += $resourcesNotSupported
            $notExportedResources += $resourcesNotSupported

            # If no selected resource is left to export (excluded, invalid or unsupported), simply return.
            if (@($selection.SelectedResources | Where-Object -FilterScript { $resourcesToSkip -notcontains $_ }).Count -eq 0)
            {
                return
            }
        }

        # Get Tenant Info
        $organization = ''
        if ($AuthMethods -contains 'CertificateThumbprint' -or `
                $AuthMethods -contains 'CertificatePath' -or `
                $AuthMethods -contains 'ApplicationWithSecret')
        {
            $organization = $TenantId
        }
        elseif ($AuthMethods -contains 'Credentials' -or `
                $AuthMethods -contains 'CredentialsWithApplicationId')
        {
            if ($null -ne $Credential -and $Credential.UserName.Contains('@'))
            {
                Write-Verbose -Message 'Retrieving organization name based on provided credentials.'
                $organization = $Credential.UserName.Split('@')[1]
            }
        }
        elseif ($AuthMethods -contains 'AccessTokens' -or `
                $AuthMethods -contains 'ManagedIdentity')
        {
            $organization = $TenantId
        }

        $headerParameters = @{
            AuthenticationMethods = $AuthMethods
            Organization          = $organization
            FileName              = $FileName
            ConfigurationName     = $ConfigurationName
            ApplicationId         = $ApplicationId
            TenantId              = $TenantId
            ApplicationSecret     = $ApplicationSecret
            CertificateThumbprint = $CertificateThumbprint
            CertificatePath       = $CertificatePath
            AccessTokens          = $AccessTokens
        }
        $header = New-M365DSCExportScriptHeader @headerParameters
        $DSCContent = [System.Text.StringBuilder]::new($header.Content)

        $resourceNames = @()
        Initialize-M365DSCResourcesDictionary

        $containsConfigurationPolicies = $false
        $configurationPolicyAuthMethod = $null
        $requestedConfigurationPolicyTemplateIds = @()
        $intuneTemplateRegistry = Get-Content -Path (Join-Path -Path $PSScriptRoot -ChildPath '../IntuneTemplateRegistry.json') -Raw | ConvertFrom-Json -AsHashtable

        foreach ($resourceModule in $allResources)
        {
            try
            {
                if (($AllComponents -or $selection.SelectedResources -contains $resourceModule) -and
                    $resourcesToSkip -notcontains $resourceModule -and
                    -not $resourceModule.StartsWith('M365DSC'))
                {
                    $resourceDefinition = Get-M365DSCResourceDefinition -ResourceName $resourceModule
                    if ($null -ne $resourceDefinition)
                    {
                        $resourceNames += $resourceDefinition.Name
                    }
                    else
                    {
                        Write-Warning -Message "Resource {$resourceModule} was not found in the resource dictionary and will be skipped."
                        $notExportedResources += $resourceModule
                    }

                    if ($intuneTemplateRegistry.ContainsKey($resourceModule))
                    {
                        $requestedConfigurationPolicyTemplateIds += $intuneTemplateRegistry.$resourceModule
                        if (-not $containsConfigurationPolicies)
                        {
                            $configurationPolicyAuthMethod = $authMethodByResource[$resourceModule]
                        }
                        $containsConfigurationPolicies = $true
                    }
                }
            }
            catch
            {
                New-M365DSCLogEntry -Message $resourceModule `
                    -Exception $_ `
                    -Source "[M365DSCReverse]$resourceModule"
            }
        }
        $resourceNames = @($resourceNames | Sort-Object)
        Register-M365DSCExportCollectionConsumers -ResourceNames $resourceNames

        # If the tenant id is not a GUID, retrieve it based on the organization name
        # Only implemented for public cloud tenants
        if (-not ($TenantId -match ('^(\{){0,1}[0-9a-fA-F]{8}\-[0-9a-fA-F]{4}\-[0-9a-fA-F]{4}\-[0-9a-fA-F]{4}\-[0-9a-fA-F]{12}(\}){0,1}$')))
        {
            try
            {
                Write-Verbose -Message 'Retrieving Tenant Id based on provided organization name.'
                $tenantGuid = (Invoke-RestMethod -Uri "https://login.microsoftonline.com/$organization/.well-known/openid-configuration" -Method Get).authorization_endpoint.Split('/')[3]
                $currentStringReplacementMap = Get-M365DSCStringReplacementMap
                if (-not $currentStringReplacementMap.ContainsKey($tenantGuid))
                {
                    $currentStringReplacementMap.Add($tenantGuid, 'TenantGuid')
                    Set-M365DSCStringReplacementMap -Map $currentStringReplacementMap
                }
            }
            catch
            {
                Write-Warning -Message "Failed to resolve current tenant id from organization name '$organization'. Not replacing tenant id in exported configuration.
         If you want to have your tenant id replaced in the export, use the -TokenReplacement parameter of Export-M365DSCConfiguration."
            }
        }

        Confirm-M365DSCDependencies

        if ($containsConfigurationPolicies -and -not [System.String]::IsNullOrEmpty($configurationPolicyAuthMethod))
        {
            try
            {
                $null = New-M365DSCConnection -Workload MicrosoftGraph -InboundParameters $authParametersByMethod[$configurationPolicyAuthMethod].Clone()

                $allRequestedConfigurationPolicies = Get-M365DSCArrayFromProperty -PropertyValue (Get-MgBetaDeviceManagementConfigurationPolicy -All `
                    -Filter "templateReference/templateFamily ne 'none'" -Property creationSource, description, templateReference, name, technologies, id, roleScopeTagIds, platforms `
                    -ExpandProperty 'assignments' -ErrorAction Stop | Where-Object -FilterScript {
                        $_.templateReference.templateId -in $requestedConfigurationPolicyTemplateIds
                    }
                )
                $policiesById = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
                $batchRequests = @()
                foreach ($policy in $allRequestedConfigurationPolicies)
                {
                    $policiesById[[System.String]$policy.id] = $policy
                    $batchRequests += @{
                        Id     = $policy.id
                        Method = 'GET'
                        Url    = "/deviceManagement/configurationPolicies/$($policy.id)/settings?`$expand=settingDefinitions&`$top=1000"
                    }
                }
                $batchResponses = Invoke-M365DSCGraphBatchRequest -Requests $batchRequests
                foreach ($policySettings in $batchResponses)
                {
                    $policy = $null
                    if ($policiesById.TryGetValue([System.String]$policySettings.id, [ref] $policy))
                    {
                        $policy.settings = $policySettings.body.value
                    }
                }
                [Microsoft365DSC.Intune.ConfigurationPolicyCache]::Populate($allRequestedConfigurationPolicies, [System.Func[System.Object, System.String]]{ param($policy) $policy.templateReference.templateId })
            }
            catch
            {
                Write-Warning -Message "Could not prefetch the Intune configuration policies: $_"
            }
        }

        $queueParameters = @{
            ResourceNames                  = $resourceNames
            AuthenticationMethodByResource = $authMethodByResource
            AuthenticationParameters       = $authParametersByMethod
            Filters                        = $Filters
            SubscriptionId                 = $SubscriptionId
            GenerateInfo                   = $GenerateInfo
            Workloads                      = $Workloads
            Parallel                       = $Parallel
            ThrottleLimit                  = $ThrottleLimit
            StopOnError                    = $ErrorActionPreference -eq 'Stop'
        }
        $exportResults = @(Invoke-M365DSCExportQueue @queueParameters | Sort-Object -Property Name)

        $successfulResults = @($exportResults | Where-Object -Property Status -EQ 'Succeeded')
        $partialResults = @($exportResults | Where-Object -Property Status -EQ 'PartiallySucceeded')
        $failedResults = @($exportResults | Where-Object -Property Status -EQ 'Failed')
        $skippedResults = @($exportResults | Where-Object -Property Status -EQ 'Skipped')

        $Global:M365DSCExportResourceInstancesCount = [System.Int32]($exportResults | Measure-Object -Property InstanceCount -Sum).Sum
        $instanceErrors = @()
        foreach ($exportResult in $exportResults)
        {
            $Global:M365DSCExportResourceTypes += $exportResult.Name
            $instanceErrors += $exportResult.InstanceErrors
            [void]$DSCContent.Append($exportResult.Content)
            $exportResult.Content = $null
        }
        foreach ($skippedResult in $skippedResults)
        {
            $notExportedResources += $skippedResult.Name
        }

        # Post-process: inject DependsOn declarations and generate stub blocks
        if ($IncludeDependencies.IsPresent)
        {
            $processedContent = Add-M365DSCExportDependsOn -DSCContent $DSCContent.ToString() -ConnectionMode $Script:ConnectionMode
            $DSCContent = [System.Text.StringBuilder]::new()
            $DSCContent.Append($processedContent) | Out-Null
        }

        foreach ($pair in (Get-M365DSCStringReplacementMap).GetEnumerator())
        {
            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key $pair.Value `
                -Value $pair.Key `
                -Description "Placeholder for sensitive data - $($pair.Value)"
        }

        # Close the Node and Configuration declarations
        $DSCContent.Append("    }`r`n") | Out-Null
        $DSCContent.Append("}`r`n") | Out-Null

        # Azure Automation Check
        $AzureAutomation = $false
        if ($env:AZUREPS_HOST_ENVIRONMENT -like 'AzureAutomation*')
        {
            $AzureAutomation = $true
        }

        $launchCommand = "$($header.ConfigurationName) -ConfigurationData .\ConfigurationData.psd1"
        foreach ($credentialParameter in $header.CredentialParameters)
        {
            $launchCommand += " -$($credentialParameter.Name) `$$($credentialParameter.Name)"
        }

        $DSCContent.Append("`r`n") | Out-Null
        $DSCContent.Append("$launchCommand") | Out-Null

        if (-not [System.String]::IsNullOrEmpty($FileName))
        {
            $outputDSCFile = $FileName
        }
        else
        {
            $outputDSCFile = 'M365TenantConfig.ps1'
        }

        # Clean empty lines with semi-colons, normally generated from CIMInstances convertions to String
        $DSCContent = $DSCContent.Replace("`r`n;`r`n", ";`r`n")

        # Windows PowerShell reads a script without byte order mark in the ANSI code page.
        [System.IO.File]::WriteAllText($ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($outputDSCFile),
            $DSCContent.ToString(), [System.Text.UTF8Encoding]::new($true))

        $Global:M365DSCExportContentSize = $DSCContent.Length

        #region Benchmarks
        $M365DSCExportEndTime = [System.DateTime]::Now
        $timeTaken = $M365DSCExportEndTime.Subtract($M365DSCExportStartTime)
        Write-M365DSCHost -Message "$($Global:M365DSCEmojiHourglass) Export took {" -DeferWrite
        Write-M365DSCHost -Message "$([System.Math]::Round($timeTaken.TotalSeconds, 2)) seconds" -DeferWrite -ForegroundColor Cyan
        Write-M365DSCHost -Message '} for {' -DeferWrite
        Write-M365DSCHost -Message "$($Global:M365DSCExportResourceInstancesCount) instances" -DeferWrite -ForegroundColor Magenta
        Write-M365DSCHost -Message '}' -CommitWrite
        Write-M365DSCHost -Message "Successful exports: {$($successfulResults.Count)}"
        Write-M365DSCHost -Message "Partially successful exports: {$($partialResults.Count)}"
        Write-M365DSCHost -Message "Failed exports: {$($failedResults.Count)}"
        Write-M365DSCHost -Message "Resources not exported: {$($notExportedResources.Count)}"
        if ($failedResults.Count -gt 0 -or $instanceErrors.Count -gt 0)
        {
            $Message = "$($Global:M365DSCEmojiRedX) Export completed with errors."
            Write-M365DSCHost -Message $Message -ForegroundColor Red
        }
        elseif ($notExportedResources.Count -gt 0)
        {
            $Message = "$($Global:M365DSCEmojiWarningSign) Export completed, some resources were not exported."
            Write-M365DSCHost -Message $Message -ForegroundColor Yellow
        }
        else
        {
            $Message = "$($Global:M365DSCEmojiGreenCheckmark) Export completed successfully."
            Write-M365DSCHost -Message $Message -ForegroundColor Green
        }
        Send-M365DSCPushNotification -Body $Message
        #endregion

        $sessions = Get-PSSession | Where-Object -FilterScript { $_.Name -like 'SfBPowerShellSessionViaTeamsModule_*' -or `
                $_.Name -like 'ExchangeOnlineInternalSession*' }
        foreach ($session in $sessions)
        {
            try
            {
                Write-Verbose -Message "Closing PSSession {$($session.Name)}"
                Remove-PSSession $session | Out-Null
            }
            catch
            {
                Write-Verbose -Message $_
            }
        }

        # Check if configuration validation needs to be performed
        if ($Validate.IsPresent)
        {
            Write-M365DSCHost -Message "$($Global:M365DSCMagnifyingGlass) Starting configuration validation..."
            try
            {
                [Array]$results = Get-M365DSCConfigurationConflict -ConfigurationContent $DSCContent.ToString()
                Write-M365DSCHost -Message 'Results:'
                if ($results.Count -gt 0)
                {
                    $errorMessage = ''
                    foreach ($issue in $results)
                    {
                        $errorMessage += "    - [$($issue.Reason)]: $($issue.InstanceName)`r`n"
                    }
                    Write-Error -Message $errorMessage -ErrorAction Continue
                }
                else
                {
                    Write-M365DSCHost -Message 'No conflicts detected'
                }
            }
            catch
            {
                Write-Warning -Message "Configuration validation failed: $($_.Exception.Message)"
            }
        }

        #region Copy Downloaded files back into output folder
        $spoAppResult = $exportResults | Where-Object -Property Name -EQ 'SPOApp'
        if ($spoAppResult.Status -in @('Succeeded', 'PartiallySucceeded'))
        {
            try
            {
                $packageAuthenticationParameters = $authParametersByMethod[$authMethodByResource['SPOApp']]
                $filesToDownload = Get-AllSPOPackages @packageAuthenticationParameters
                if ($filesToDownload.Count -gt 0 -and -not [System.String]::IsNullOrEmpty($env:TEMP))
                {
                    foreach ($fileToCopy in $filesToDownload)
                    {
                        if ($fileToCopy.IsStoreApp)
                        {
                            continue
                        }
                        $filePath = Join-Path -Path $env:TEMP -ChildPath $fileToCopy.Name
                        if (Test-Path -LiteralPath $filePath)
                        {
                            $destPath = Join-Path -Path $OutputDSCPath -ChildPath $fileToCopy.Name
                            Copy-Item -LiteralPath $filePath -Destination $destPath -Force
                        }
                        else
                        {
                            Write-Warning -Message "SharePoint app package '$($fileToCopy.Name)' was not found in '$($env:TEMP)' and was not copied."
                        }
                    }
                }
            }
            catch
            {
                Write-Warning -Message "Could not copy the SharePoint app packages to the output folder: $($_.Exception.Message)"
            }
        }
        #endregion

        if (-not $AzureAutomation -and -not $ManagedIdentity.IsPresent)
        {
            Export-M365DSCLCMCertificate -Path $OutputDSCPath -TenantId $TenantId -Credential $Credential
        }
        $outputConfigurationData = '.\ConfigurationData.psd1'
        New-ConfigurationDataDocument -Path $outputConfigurationData
        if ($shouldOpenOutputDirectory)
        {
            try
            {
                Invoke-Item -LiteralPath $OutputDSCPath
            }
            catch
            {
                Write-Verbose -Message $_
            }
        }

        # Only remove the partial export file if no resources failed
        $removePartialFile = $failedResults.Count -eq 0
        Close-M365DSCPartialExport -FileName $Global:PartialExportFileName -RemoveFile:$removePartialFile

        if ($WithStatistics)
        {
            $failedResources = @()
            foreach ($failedResult in $failedResults)
            {
                $failedResources += @{
                    ResourceName = $failedResult.Name
                    Message      = $failedResult.ErrorRecord.Exception.Message
                }
            }
            $failedResources += $instanceErrors

            $skippedResources = @()
            foreach ($skippedResult in $skippedResults)
            {
                $skippedResources += @{
                    ResourceName = $skippedResult.Name
                    Message      = $skippedResult.SkipMessage
                    Reason       = $skippedResult.SkipReason
                }
            }

            @{
                ExportDurationInSeconds        = $timeTaken.TotalSeconds
                ExportedResourceCount          = $successfulResults.Count
                PartiallyExportedResourceCount = $partialResults.Count
                FailedResourceCount            = $failedResults.Count
                SkippedResourceCount           = $skippedResources.Count
                TotalResourceCount             = $exportResults.Count
                FailedResources                = @($failedResources | Sort-Object -Property { $_.ResourceName }, { $_.InstanceName })
                SkippedResources               = @($skippedResources | Sort-Object -Property { $_.ResourceName })
            }
        }
    }
    catch
    {
        if (-not [System.String]::IsNullOrEmpty($Global:PartialExportFileName))
        {
            Close-M365DSCPartialExport -FileName $Global:PartialExportFileName
        }

        throw
    }
    finally
    {
        if ($pushedLocation)
        {
            Pop-Location
        }
    }
}

<#
.SYNOPSIS
    Resolves which resources an export contains.

.DESCRIPTION
    Resolves workloads, wildcards and excluded components to resource names and writes a warning for every
    component that is not exported. Doesn't return anything when no valid resource was specified.

.PARAMETER AllResources
    Specifies the names of all resources of the module.

.PARAMETER Components
    Specifies the names of the resources to export, with or without wildcards.

.PARAMETER Workloads
    Specifies the workloads to export.

.PARAMETER Mode
    Specifies whether the resources of the Full mode are exported too.

.PARAMETER ExcludeComponents
    Specifies the names of the resources that are not exported.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Resolve-M365DSCExportComponent
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String[]]
        $AllResources,

        [Parameter()]
        [System.String[]]
        $Components,

        [Parameter()]
        [System.String[]]
        $Workloads,

        [Parameter()]
        [System.String]
        $Mode,

        [Parameter()]
        [System.String[]]
        $ExcludeComponents
    )

    if ($null -ne $Workloads)
    {
        Write-Verbose -Message 'Retrieving the resources to export by workloads'
        $Components = @(Get-M365DSCResourcesByWorkloads -Workloads $Workloads -Mode $Mode)
    }

    $resourcesToSkip = @()
    if ($Mode -eq 'Default' -and $null -eq $Components)
    {
        $resourcesToSkip += Get-M365DSCResourcesByExportMode -Mode 'Full' -ExcludeConfigurationResources
    }
    if ($null -ne $ExcludeComponents)
    {
        $resourcesToSkip += $ExcludeComponents
    }

    if ($null -eq $Components)
    {
        Write-Verbose -Message 'Retrieving all resources'
        return [PSCustomObject]@{
            SelectedResources = @($AllResources | Where-Object -FilterScript { $resourcesToSkip -notcontains $_ })
            ResourcesToSkip   = $resourcesToSkip
            InvalidComponents = @()
        }
    }

    $requestedComponents = @()
    foreach ($component in $Components)
    {
        if (-not $component.Contains('*'))
        {
            $requestedComponents += $component
            continue
        }

        $matchingResources = @($AllResources -like $component)
        if ($matchingResources.Count -eq 0)
        {
            Write-Warning -Message "The component filter '$component' did not match any resources and will be ignored."
            continue
        }
        Write-Verbose -Message "The component filter '$component' matched the following resources: $($matchingResources -join ',')"
        $requestedComponents += $matchingResources | Where-Object -FilterScript { $resourcesToSkip -notcontains $_ }
    }
    $requestedComponents = @($requestedComponents | Select-Object -Unique)
    if ($requestedComponents.Count -eq 0)
    {
        Write-Warning -Message 'None of the specified components matched an exportable resource. Nothing will be exported.'
        return
    }

    $selectedResources = @()
    $invalidComponents = @()
    foreach ($component in $requestedComponents)
    {
        if ($resourcesToSkip -contains $component)
        {
            Write-Warning -Message "The component '$component' was specified in both -Components and -ExcludeComponents parameters. It will be excluded from the export."
        }

        if ($AllResources -contains $component)
        {
            $selectedResources += $component
        }
        else
        {
            Write-Warning -Message "The component '$component' is not a valid Microsoft365DSC resource and will be ignored."
            $invalidComponents += $component
        }
    }
    if ($selectedResources.Count -eq 0)
    {
        Write-Warning -Message 'None of the specified components is a valid Microsoft365DSC resource. Nothing will be exported.'
        return
    }

    return [PSCustomObject]@{
        SelectedResources = $selectedResources
        ResourcesToSkip   = $resourcesToSkip
        InvalidComponents = $invalidComponents
    }
}

<#
.SYNOPSIS
    Returns the authentication parameters of the resources by authentication method.

.DESCRIPTION
    Returns a hashtable with one entry per authentication method. The value contains the parameters that a
    resource needs to connect with this method.

.PARAMETER AuthenticationMethods
    Specifies the authentication methods in use.

.PARAMETER Credential
    Specifies the credential of the user.

.PARAMETER ApplicationId
    Specifies the application id.

.PARAMETER TenantId
    Specifies the tenant id or the tenant name.

.PARAMETER ApplicationSecret
    Specifies the application secret.

.PARAMETER CertificateThumbprint
    Specifies the thumbprint of the certificate.

.PARAMETER CertificatePath
    Specifies the path of the certificate file.

.PARAMETER CertificatePassword
    Specifies the password of the certificate file.

.PARAMETER ManagedIdentity
    Indicates that a managed identity is used.

.PARAMETER AccessTokens
    Specifies the access tokens.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Collections.Hashtable
#>
function Get-M365DSCExportAuthenticationParameter
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingConvertToSecureStringWithPlainText', '', Justification = 'Conversion for credential creation')]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.String[]]
        $AuthenticationMethods,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential,

        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.String]
        $ApplicationSecret,

        [Parameter()]
        [System.String]
        $CertificateThumbprint,

        [Parameter()]
        [System.String]
        $CertificatePath,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $CertificatePassword,

        [Parameter()]
        [Switch]
        $ManagedIdentity,

        [Parameter()]
        [System.String[]]
        $AccessTokens
    )

    $parametersByMethod = @{}
    foreach ($authMethod in $AuthenticationMethods)
    {
        $parameters = @{}
        switch ($authMethod)
        {
            { $_ -in 'CertificateThumbprint', 'CertificatePath', 'ApplicationSecret' }
            {
                $parameters.Add('ApplicationId', $ApplicationId)
                $parameters.Add('TenantId', $TenantId)
            }
            'CertificateThumbprint'
            {
                $parameters.Add('CertificateThumbprint', $CertificateThumbprint)
            }
            'CertificatePath'
            {
                $parameters.Add('CertificatePath', $CertificatePath)
                $parameters.Add('CertificatePassword', $CertificatePassword)
            }
            'ApplicationSecret'
            {
                # TODO: Update during next breaking change, when ApplicationSecret is changed to PSCredential
                $applicationSecretValue = New-Object System.Management.Automation.PSCredential ('ApplicationSecret', (ConvertTo-SecureString $ApplicationSecret -AsPlainText -Force))
                $parameters.Add('ApplicationSecret', $applicationSecretValue)
            }
            { $_ -in 'Credentials', 'CredentialsWithApplicationId' }
            {
                if (-not [System.String]::IsNullOrEmpty($ApplicationId))
                {
                    $parameters.Add('ApplicationId', $ApplicationId)
                }
                $parameters.Add('Credential', $Credential)
            }
            'CredentialsWithTenantId'
            {
                $parameters.Add('Credential', $Credential)
                $parameters.Add('TenantId', $TenantId)
            }
            'ManagedIdentity'
            {
                $parameters.Add('ManagedIdentity', $ManagedIdentity)
                $parameters.Add('TenantId', $TenantId)
            }
            'AccessTokens'
            {
                $parameters.Add('AccessTokens', $AccessTokens)
                $parameters.Add('TenantId', $TenantId)
            }
        }
        $parametersByMethod[$authMethod] = $parameters
    }

    return $parametersByMethod
}

<#
.SYNOPSIS
    Returns the beginning of the exported script.

.DESCRIPTION
    Creates the text from the first line to the opening of the node, with the parameters that the
    authentication methods need. Adds the values of the authentication to the configuration data.

.PARAMETER AuthenticationMethods
    Specifies the authentication methods of the export.

.PARAMETER Organization
    Specifies the name of the organization.

.PARAMETER FileName
    Specifies the name of the exported file.

.PARAMETER ConfigurationName
    Specifies the name of the configuration. The file name is used when it is empty.

.PARAMETER ApplicationId
    Specifies the application id.

.PARAMETER TenantId
    Specifies the tenant id or the tenant name.

.PARAMETER ApplicationSecret
    Specifies the application secret.

.PARAMETER CertificateThumbprint
    Specifies the thumbprint of the certificate.

.PARAMETER CertificatePath
    Specifies the path of the certificate file.

.PARAMETER AccessTokens
    Specifies the access tokens.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function New-M365DSCExportScriptHeader
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.String[]]
        $AuthenticationMethods,

        [Parameter()]
        [System.String]
        $Organization,

        [Parameter()]
        [System.String]
        $FileName,

        [Parameter()]
        [System.String]
        $ConfigurationName,

        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.String]
        $ApplicationSecret,

        [Parameter()]
        [System.String]
        $CertificateThumbprint,

        [Parameter()]
        [System.String]
        $CertificatePath,

        [Parameter()]
        [System.String[]]
        $AccessTokens
    )

    $version = @(Get-Module -Name 'Microsoft365DSC')[0].Version
    $content = [System.Text.StringBuilder]::new()
    $content.Append("# Generated with Microsoft365DSC version $version`r`n") | Out-Null
    $content.Append("# For additional information on how to use Microsoft365DSC, please visit https://aka.ms/M365DSC`r`n") | Out-Null
    $content.Append("param (`r`n") | Out-Null

    # PSCredential parameters of the generated script and configuration, in the order of $AuthenticationMethods
    $credentialParameters = @()
    foreach ($authMethod in $AuthenticationMethods)
    {
        if ($authMethod -eq 'CertificatePath')
        {
            $credentialParameters += @{
                Name   = 'CertificatePassword'
                Prompt = 'Certificate Password'
            }
        }
        elseif ($authMethod -in @('Credentials', 'CredentialsWithApplicationId', 'CredentialsWithTenantId') -and `
                $credentialParameters.Name -notcontains 'Credential')
        {
            $credentialParameters += @{
                Name   = 'Credential'
                Prompt = 'Credentials'
            }
        }
    }

    # Add script parameters, only add PSCredential parameters. All other information
    # is placed in the Configuration Data file.
    $scriptParameters = @()
    foreach ($credentialParameter in $credentialParameters)
    {
        $scriptParameters += "    [Parameter()]`r`n    [System.Management.Automation.PSCredential]`r`n    `$$($credentialParameter.Name)"
    }
    $content.Append($scriptParameters -join ",`r`n`r`n") | Out-Null
    if ($scriptParameters.Count -gt 0)
    {
        $content.Append("`r`n") | Out-Null
    }
    $content.Append(")`r`n`r`n") | Out-Null

    # Create Configuration section
    if (-not [System.String]::IsNullOrEmpty($FileName))
    {
        $FileParts = $FileName.Split('.')

        if ([System.String]::IsNullOrEmpty($ConfigurationName))
        {
            $ConfigurationName = $FileName.Replace('.' + $FileParts[$FileParts.Length - 1], '').Replace(' ', '_')
        }
    }
    if ([System.String]::IsNullOrEmpty($ConfigurationName))
    {
        $ConfigurationName = 'M365TenantConfig'
    }
    $content.Append("Configuration $ConfigurationName`r`n{`r`n") | Out-Null

    # Adding Parameter section
    $content.Append("    param (`r`n") | Out-Null

    $newline = $false
    $credentialParameterAdded = $false
    $postParamContent = [System.Text.StringBuilder]::new()
    switch ($AuthenticationMethods)
    {
        { $_ -in 'CertificateThumbprint', 'CertificatePath', 'ApplicationWithSecret' }
        {
            $postParamContent.Append("    `$OrganizationName = `$ConfigurationData.NonNodeData.OrganizationName`r`n") | Out-Null

            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'OrganizationName' `
                -Value $Organization `
                -Description "Tenant's default verified domain name"
            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'ApplicationId' `
                -Value $ApplicationId `
                -Description 'Azure AD Application Id for Authentication'
            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'TenantId' `
                -Value $TenantId `
                -Description 'The Id or Name of the tenant to authenticate against'
        }
        'CertificateThumbprint'
        {
            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'CertificateThumbprint' `
                -Value $CertificateThumbprint `
                -Description 'Thumbprint of the certificate to use for authentication'
        }
        'CertificatePath'
        {
            Add-M365DSCExportCredentialParameter -Parameters $content -PostParameters $postParamContent `
                -Name 'CertificatePassword' -Prompt 'Certificate Password' -AddSeparator $newline

            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'CertificatePath' `
                -Value $CertificatePath `
                -Description 'Local path to the .pfx certificate to use for authentication'

            $newline = $true
        }
        'ApplicationWithSecret'
        {
            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'ApplicationSecret' `
                -Value $ApplicationSecret `
                -Description 'Azure AD Application Secret for Authentication'
        }
        'AccessTokens'
        {
            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'AccessTokens' `
                -Value $AccessTokens `
                -Description 'Access tokens to use for authentication'

            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'TenantId' `
                -Value $TenantId `
                -Description 'The Id or Name of the tenant to authenticate against'

            Set-M365DSCStringReplacementMap -Map @{ $TenantId = 'TenantId' }
        }
        { $_ -in 'Credentials', 'CredentialsWithApplicationId', 'CredentialsWithTenantId' }
        {
            # Credentials and CredentialsWithTenantId are both present when a TenantId is passed.
            if ($credentialParameterAdded)
            {
                continue
            }
            $credentialParameterAdded = $true
            Add-M365DSCExportCredentialParameter -Parameters $content -PostParameters $postParamContent `
                -Name 'Credential' -Prompt 'Credentials' -AddSeparator $newline
            $postParamContent.Append("    `$OrganizationName = `$CredsCredential.UserName.Split('@')[1]`r`n") | Out-Null

            $newline = $true
        }
        'ManagedIdentity'
        {
            $postParamContent.Append("    `$OrganizationName = `$ConfigurationData.NonNodeData.OrganizationName`r`n") | Out-Null

            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'OrganizationName' `
                -Value $Organization `
                -Description "Tenant's default verified domain name"

            Add-ConfigurationDataEntry -Node 'NonNodeData' `
                -Key 'TenantId' `
                -Value $TenantId `
                -Description 'The Id or Name of the tenant to authenticate against'

            Set-M365DSCStringReplacementMap -Map @{ $TenantId = 'TenantId' }
        }
    }
    if ($newline)
    {
        $content.Append("`r`n") | Out-Null
    }

    $content.Append("    )`r`n`r`n") | Out-Null
    $content.Append($postParamContent.ToString()) | Out-Null
    $content.Append("`r`n") | Out-Null

    # Create Node section
    $content.Append("    Import-DscResource -ModuleName 'Microsoft365DSC' -ModuleVersion '$version'`r`n`r`n") | Out-Null
    $content.Append("    Node localhost`r`n") | Out-Null
    $content.Append("    {`r`n") | Out-Null

    Write-Verbose -Message 'Adding initial entry in the ConfigurationData file.'
    Add-ConfigurationDataEntry -Node 'localhost' `
        -Key 'ServerNumber' `
        -Value '0' `
        -Description 'Default Value Used to Ensure a Configuration Data File is Generated'

    return [PSCustomObject]@{
        Content              = $content.ToString()
        ConfigurationName    = $ConfigurationName
        CredentialParameters = $credentialParameters
    }
}

<#
.SYNOPSIS
    Exports one resource and returns the result.

.DESCRIPTION
    Runs the export of a resource once per filter and returns an object with the status, the content and the errors.
    The status is Succeeded, PartiallySucceeded, Skipped or Failed. An error of the resource is part of the result and is not thrown.

.PARAMETER ResourceName
    Specifies the name of the resource.

.PARAMETER AuthenticationMethod
    Specifies the name of the authentication method that is shown in the progress line.

.PARAMETER AuthenticationParameters
    Specifies the authentication parameters of the resource.

.PARAMETER Filters
    Specifies the filters of the export by resource name.

.PARAMETER SubscriptionId
    Specifies the Azure subscription for resources that support it.

.PARAMETER GenerateInfo
    Specifies whether a link to the documentation is written above the resource.

.PARAMETER Position
    Specifies the position of the resource in the export.

.PARAMETER Total
    Specifies the number of resources in the export.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Management.Automation.PSCustomObject
#>
function Export-M365DSCResource
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourceName,

        [Parameter()]
        [System.String]
        $AuthenticationMethod,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $AuthenticationParameters,

        [Parameter()]
        [System.Collections.Hashtable]
        $Filters,

        [Parameter()]
        [System.String]
        $SubscriptionId,

        [Parameter()]
        [System.Boolean]
        $GenerateInfo,

        [Parameter(Mandatory = $true)]
        [System.Int32]
        $Position,

        [Parameter(Mandatory = $true)]
        [System.Int32]
        $Total
    )

    Write-M365DSCHost -Message "[$Position/$Total] Extracting [" -DeferWrite
    Write-M365DSCHost -Message $ResourceName -ForegroundColor Green -DeferWrite
    Write-M365DSCHost -Message '] using {' -DeferWrite
    Write-M365DSCHost -Message $AuthenticationMethod -ForegroundColor Cyan -DeferWrite
    Write-M365DSCHost -Message '}...' -DeferWrite

    $content = [System.Text.StringBuilder]::new()
    if ($GenerateInfo)
    {
        [void]$content.Append("`r`n        # For information on how to use this resource, please refer to:`r`n")
        [void]$content.Append("        # https://github.com/microsoft/Microsoft365DSC/wiki/$ResourceName`r`n")
    }

    $resourceFilters = @($null)
    if ($null -ne $Filters -and $null -ne $Filters[$ResourceName])
    {
        if (-not (Test-M365DSCResourceProperty -ResourceName $ResourceName -PropertyName 'Filter'))
        {
            Write-M365DSCHost -Message "    `r`n$($Global:M365DSCEmojiYellowCircle) You specified a filter for resource {$ResourceName} but it doesn't support filters. Filter will be ignored and all instances of the resource will be captured." -ForegroundColor DarkYellow -CommitWrite
        }
        elseif (@($Filters[$ResourceName]).Count -gt 0)
        {
            $resourceFilters = @($Filters[$ResourceName])
        }
    }

    $parameters = $AuthenticationParameters.Clone()
    if (-not [System.String]::IsNullOrEmpty($SubscriptionId) -and
        (Test-M365DSCResourceProperty -ResourceName $ResourceName -PropertyName 'SubscriptionId'))
    {
        $parameters.Add('SubscriptionId', $SubscriptionId)
    }

    $result = [PSCustomObject]@{
        Name           = $ResourceName
        Status         = 'Succeeded'
        Content        = $null
        ErrorRecord    = $null
        SkipMessage    = $null
        SkipReason     = $null
        InstanceCount  = 0
        InstanceErrors = @()
    }

    # The resource classes report their instances, errors and skips in these global variables
    $Global:M365DSCExportInstanceTally = 0
    $Global:M365DSCExportInstanceErrors = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
    $Global:M365DSCExportResourceSkipMessage = $null
    $Global:M365DSCExportResourceSkipReason = $null
    $previousErrorActionPreference = $Global:ErrorActionPreference
    try
    {
        # The resource classes only see the global preference
        $Global:ErrorActionPreference = 'Stop'
        foreach ($resourceFilter in $resourceFilters)
        {
            $exportParameters = $parameters.Clone()
            if ($null -ne $resourceFilter)
            {
                $exportParameters['Filter'] = [System.String] $resourceFilter
            }
            $exportOutput = Invoke-M365DSCResourceMethod -ResourceName $ResourceName -MethodName 'Export' -Parameters $exportParameters
            [void]$content.Append($exportOutput)
        }
        $result.Content = $content.ToString()

        if ($null -ne $Global:M365DSCExportResourceSkipMessage)
        {
            $result.Status = 'Skipped'
            $result.SkipMessage = $Global:M365DSCExportResourceSkipMessage
            $result.SkipReason = $Global:M365DSCExportResourceSkipReason
            if ([System.String]::IsNullOrEmpty($result.SkipReason))
            {
                $result.SkipReason = Get-M365DSCExportSkipReason -Message $result.SkipMessage
            }
        }
        elseif ($Global:M365DSCExportInstanceErrors.Count -gt 0)
        {
            $result.Status = 'PartiallySucceeded'
        }
    }
    catch
    {
        Write-M365DSCHost -Message "$($Global:M365DSCEmojiRedX)`r`n    An error occurred while exporting resource {$ResourceName}: $($_.Exception.Message)" -ForegroundColor Red -CommitWrite
        $result.Status = 'Failed'
        $result.ErrorRecord = $_
    }
    finally
    {
        $Global:ErrorActionPreference = $previousErrorActionPreference
        $result.InstanceCount = $Global:M365DSCExportInstanceTally
        $result.InstanceErrors = $Global:M365DSCExportInstanceErrors.ToArray()
        $Global:M365DSCExportInstanceTally = $null
        $Global:M365DSCExportInstanceErrors = $null
        $Global:M365DSCExportInstanceFailureMessage = $null
        $Global:M365DSCExportResourceSkipMessage = $null
        $Global:M365DSCExportResourceSkipReason = $null
        $null = Complete-M365DSCHostLine
        $null = Complete-M365DSCExportCollectionConsumer -ResourceName $ResourceName
    }

    return $result
}

<#
.SYNOPSIS
    Exports a list of resources one after the other or in parallel.

.DESCRIPTION
    Returns one result of Export-M365DSCResource per resource. In parallel mode, every worker imports the
    module once and processes resources of all workloads.

.PARAMETER ResourceNames
    Specifies the names of the resources to export.

.PARAMETER AuthenticationMethodByResource
    Specifies the authentication method of every resource.

.PARAMETER AuthenticationParameters
    Specifies the authentication parameters of every authentication method.

.PARAMETER Filters
    Specifies the filters of the export by resource name.

.PARAMETER SubscriptionId
    Specifies the Azure subscription for resources that support it.

.PARAMETER GenerateInfo
    Specifies whether a link to the documentation is written above every resource.

.PARAMETER Workloads
    Specifies the workloads in the order in which they are exported in parallel mode.

.PARAMETER Parallel
    Specifies whether the resources are exported in parallel.

.PARAMETER ThrottleLimit
    Specifies the maximum number of workers in parallel mode.

.PARAMETER StopOnError
    Specifies whether the error of the first failed resource is thrown.

.FUNCTIONALITY
    Private

.OUTPUTS
    System.Management.Automation.PSCustomObject[]
#>
function Invoke-M365DSCExportQueue
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.PSCustomObject[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.String[]]
        $ResourceNames,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $AuthenticationMethodByResource,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $AuthenticationParameters,

        [Parameter()]
        [System.Collections.Hashtable]
        $Filters,

        [Parameter()]
        [System.String]
        $SubscriptionId,

        [Parameter()]
        [System.Boolean]
        $GenerateInfo,

        [Parameter()]
        [System.String[]]
        $Workloads,

        [Parameter()]
        [System.Boolean]
        $Parallel,

        [Parameter()]
        [System.Int32]
        $ThrottleLimit,

        [Parameter()]
        [System.Boolean]
        $StopOnError
    )

    $orderedNames = [System.Collections.Generic.List[System.String]]::new()
    if ($Parallel)
    {
        if ($Workloads.Count -eq 0 -and $ResourceNames.Count -gt 0)
        {
            $Workloads = Get-M365DSCWorkloadForResource -ResourceName $ResourceNames
        }
        foreach ($workload in $Workloads)
        {
            foreach ($resourceName in $ResourceNames)
            {
                if ($resourceName -like "$workload*" -and -not $orderedNames.Contains($resourceName))
                {
                    $orderedNames.Add($resourceName)
                }
            }
        }
    }
    foreach ($resourceName in $ResourceNames)
    {
        if (-not $orderedNames.Contains($resourceName))
        {
            $orderedNames.Add($resourceName)
        }
    }

    $workQueue = [System.Collections.Concurrent.ConcurrentQueue[System.Collections.Hashtable]]::new()
    foreach ($resourceName in $orderedNames)
    {
        $workItem = @{
            ResourceName             = $resourceName
            AuthenticationMethod     = $AuthenticationMethodByResource[$resourceName]
            AuthenticationParameters = @{}
            Filters                  = $Filters
            SubscriptionId           = $SubscriptionId
            GenerateInfo             = $GenerateInfo
            Position                 = $workQueue.Count + 1
            Total                    = $orderedNames.Count
        }
        if (-not [System.String]::IsNullOrEmpty($workItem.AuthenticationMethod))
        {
            $workItem.AuthenticationParameters = $AuthenticationParameters[$workItem.AuthenticationMethod]
        }
        $workQueue.Enqueue($workItem)
    }

    $results = [System.Collections.Concurrent.ConcurrentQueue[System.Object]]::new()
    if (-not $Parallel)
    {
        Write-M365DSCHost -Message 'Starting export in sequential mode...'
        $workItem = $null
        while ($workQueue.TryDequeue([ref] $workItem))
        {
            $result = Export-M365DSCResource @workItem
            $results.Enqueue($result)
            if ($StopOnError -and $result.Status -eq 'Failed')
            {
                throw $result.ErrorRecord
            }
        }
        return $results.ToArray()
    }

    $modulePath = (Get-Module -Name 'Microsoft365DSC').Path
    $partialExportFileName = $Global:PartialExportFileName
    $resourceDictionary = Get-M365DSCResourcesDictionary
    $stringReplacementMap = Get-M365DSCStringReplacementMap
    $telemetryContext = Get-M365DSCTelemetryContext
    $sharedState = [System.Collections.Hashtable]::Synchronized(@{ BusyWorkers = 0 })
    $workerScriptBlock = {
        if ($null -eq (Get-Module -Name 'Microsoft365DSC'))
        {
            Import-Module -Name $using:modulePath -DisableNameChecking -ErrorAction Stop
        }
        $Global:PartialExportFileName = $using:partialExportFileName
        $Global:M365DSCSkipDependenciesValidation = $true
        $Global:M365DSCHostBufferOutput = $true
        $Global:M365DSCExportInProgress = $true
        Set-M365DSCStringReplacementMap -Map $using:stringReplacementMap
        Set-M365DSCResourcesDictionary -DscResourceDictionary $using:resourceDictionary
        Set-M365DSCTelemetryContext -Context $using:telemetryContext
        $VerbosePreference = $using:VerbosePreference
        $workQueue = $using:workQueue
        $results = $using:results
        $sharedState = $using:sharedState

        [System.Threading.Monitor]::Enter($sharedState.SyncRoot)
        try
        {
            $sharedState.BusyWorkers++
        }
        finally
        {
            [System.Threading.Monitor]::Exit($sharedState.SyncRoot)
        }
        try
        {
            $workItem = $null
            while ($workQueue.TryDequeue([ref] $workItem))
            {
                $result = Export-M365DSCResource @workItem
                $results.Enqueue($result)
                if ($using:StopOnError -and $result.Status -eq 'Failed')
                {
                    throw $result.ErrorRecord
                }
            }
        }
        finally
        {
            [System.Threading.Monitor]::Enter($sharedState.SyncRoot)
            try
            {
                $sharedState.BusyWorkers--
            }
            finally
            {
                [System.Threading.Monitor]::Exit($sharedState.SyncRoot)
            }
        }

        # ExchangeOnlineManagement references each connection's runspace until it is disconnected.
        # Disconnecting while another worker runs Exchange cmdlets breaks that worker.
        if ($null -ne (Get-Module -Name 'ExchangeOnlineManagement'))
        {
            while ($sharedState.BusyWorkers -gt 0)
            {
                Start-Sleep -Milliseconds 250
            }
            $loadedModuleFolders = @(Get-Module).ModuleBase
            $ownConnections = @(Get-ConnectionInformation -ErrorAction SilentlyContinue | Where-Object -FilterScript { $loadedModuleFolders -contains $_.ModuleName })
            foreach ($connection in $ownConnections)
            {
                Disconnect-ExchangeOnline -ConnectionId $connection.ConnectionId -Confirm:$false -ErrorAction SilentlyContinue -WarningAction SilentlyContinue
            }
        }
    }

    $workerCount = [System.Math]::Max(1, [System.Math]::Min($ThrottleLimit, $workQueue.Count))
    Write-M365DSCHost -Message "Starting export in parallel mode for workloads {$($Workloads -join ', ')} with $workerCount workers. Initialization may take a while..."
    $null = 1..$workerCount | Invoke-Parallel -ScriptBlock $workerScriptBlock -ThrottleLimit $workerCount

    return $results.ToArray()
}

<#
.SYNOPSIS
    Exports the certificate of the Local Configuration Manager.

.DESCRIPTION
    Writes the certificate that encrypts credentials to M365DSC.cer and adds the file to the configuration
    data. Administrative privileges are required, otherwise no certificate is exported.

.PARAMETER Path
    Specifies the output folder with a trailing separator.

.PARAMETER TenantId
    Specifies the tenant id for the log entry.

.PARAMETER Credential
    Specifies the credential for the log entry.

.FUNCTIONALITY
    Private
#>
function Export-M365DSCLCMCertificate
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Path,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential
    )

    try
    {
        if (Test-M365DSCCurrentUserIsAdministrator)
        {
            $LCMConfig = Get-M365DSCLCMConfiguration
            if ($null -ne $LCMConfig.CertificateID)
            {
                try
                {
                    # Export the certificate assigned to the LCM
                    $certPath = $Path + 'M365DSC.cer'
                    if (Test-Path -LiteralPath $certPath)
                    {
                        Remove-Item -LiteralPath $certPath -Force
                    }
                    Export-Certificate -FilePath $certPath `
                        -Cert "cert:\LocalMachine\my\$($LCMConfig.CertificateID)" `
                        -Type CERT `
                        -NoClobber `
                        -ErrorAction Stop | Out-Null

                    Add-ConfigurationDataEntry -Node 'localhost' `
                        -Key 'CertificateFile' `
                        -Value 'M365DSC.cer' `
                        -Description 'Path of the certificate used to encrypt credentials in the file.'
                }
                catch
                {
                    New-M365DSCLogEntry -Message 'Error while exporting the DSC certificate:' `
                        -Exception $_ `
                        -Source $($MyInvocation.MyCommand.Source) `
                        -TenantId $TenantId `
                        -Credential $Credential
                }
            }
        }
        else
        {
            Write-Verbose -Message "Cannot export Local Configuration Manager settings. This process isn't executed with Administrative Privileges."
        }
    }
    catch
    {
        Write-Verbose -Message 'Could not retrieve current Windows Principal. This may be due to the fact that the current OS is not Windows.'
    }
}

<#
.SYNOPSIS
    Resets everything that is kept for the duration of an export.

.DESCRIPTION
    Runs before and after an export so that no data of one tenant is used in the export of another one.

.FUNCTIONALITY
    Private
#>
function Reset-M365DSCExportState
{
    [CmdletBinding()]
    param()

    [Microsoft365DSC.Relations.ExportInstanceNames]::Reset()
    [Microsoft365DSC.Relations.ExportRelationSession]::Reset()
    Reset-M365DSCExportCollectionCache
    Reset-M365DSCConnectionFailureCache
    Set-M365DSCStringReplacementMap -Clear
}

<#
.SYNOPSIS
    Adds a PSCredential parameter to the generated configuration.

.DESCRIPTION
    Appends the parameter declaration to the configuration parameter block and a block that prompts
    for the credential when the parameter is not passed. The value is available as $Creds<Name>.

.PARAMETER Parameters
    Specifies the content with the configuration parameter block.

.PARAMETER PostParameters
    Specifies the content that follows the configuration parameter block.

.PARAMETER Name
    Specifies the parameter name.

.PARAMETER Prompt
    Specifies the message of the credential prompt.

.PARAMETER AddSeparator
    Specifies whether a parameter was already added before this one.

.FUNCTIONALITY
    Private
#>
function Add-M365DSCExportCredentialParameter
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Text.StringBuilder]
        $Parameters,

        [Parameter(Mandatory = $true)]
        [System.Text.StringBuilder]
        $PostParameters,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Name,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Prompt,

        [Parameter()]
        [System.Boolean]
        $AddSeparator
    )

    if ($AddSeparator)
    {
        [void]$Parameters.Append(",`r`n`r`n")
        [void]$PostParameters.Append("`r`n")
    }
    [void]$Parameters.Append("        [Parameter()]`r`n")
    [void]$Parameters.Append("        [System.Management.Automation.PSCredential]`r`n")
    [void]$Parameters.Append("        `$$Name")

    [void]$PostParameters.Append("    if (`$null -eq `$$Name)`r`n")
    [void]$PostParameters.Append("    {`r`n")
    [void]$PostParameters.Append("        <# Credentials #>`r`n")
    [void]$PostParameters.Append("        `$Creds$Name = Get-Credential -Message `"$Prompt`"`r`n")
    [void]$PostParameters.Append("    }`r`n")
    [void]$PostParameters.Append("    else`r`n")
    [void]$PostParameters.Append("    {`r`n")
    [void]$PostParameters.Append("        `$Creds$Name = `$$Name`r`n")
    [void]$PostParameters.Append("    }`r`n`r`n")
}

<#
.DESCRIPTION
    This function gets all resources for the specified workloads

.FUNCTIONALITY
    Internal, Hidden
#>
function Get-M365DSCResourcesByWorkloads
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param(
        [Parameter(Mandatory = $true)]
        [System.String[]]
        $Workloads,

        [Parameter()]
        [ValidateSet('Default', 'Full')]
        [System.String]
        $Mode = 'Default'
    )

    $fullComponents = @()
    if ($Mode -eq 'Default')
    {
        $fullComponents = Get-M365DSCResourcesByExportMode -Mode 'Full' -ExcludeConfigurationResources
    }

    $allResources = Get-M365DSCAllResources
    $components = @()
    foreach ($Workload in $Workloads)
    {
        Write-M365DSCHost -Message "Finding all resources for workload {$Workload} and Mode {$Mode}" -ForegroundColor Gray

        foreach ($resource in $allResources)
        {
            if ($resource.StartsWith($Workload, 'CurrentCultureIgnoreCase') -and $fullComponents -notcontains $resource)
            {
                $components += $resource
            }
        }
    }

    return [System.String[]]$components
}

<#
.SYNOPSIS
    Returns the resource names offered by the Components argument completer.

.DESCRIPTION
    Resolved on first completion rather than at import, because the manifest reader lives in a
    module that loads after this one.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.String[]
#>
function Get-M365DSCExportComponentName
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param()

    if ($null -ne $Script:M365DSCExportComponentNames)
    {
        return $Script:M365DSCExportComponentNames
    }

    $names = @()
    $dscResourcesFolder = Join-Path -Path $PSScriptRoot -ChildPath '../DscResources/'
    if (Test-Path -Path $dscResourcesFolder)
    {
        $names = @(Get-ChildItem -Path $dscResourcesFolder -Recurse -Filter 'MSFT_*.psm1' -File | ForEach-Object {
            $_.Name -replace 'MSFT_', '' -replace '.psm1', ''
        })
    }

    if ($names.Count -eq 0)
    {
        $manifestPath = Join-Path -Path $PSScriptRoot -ChildPath '../Microsoft365DSC.psd1'
        if (Test-Path -Path $manifestPath)
        {
            $names = @((Import-PowerShellDataFile -Path $manifestPath).DscResourcesToExport)
        }
    }

    $Script:M365DSCExportComponentNames = [System.String[]] $names
    return $Script:M365DSCExportComponentNames
}

Register-ArgumentCompleter -CommandName Export-M365DSCConfiguration -ParameterName Components -ScriptBlock {
    param($commandName, $parameterName, $wordToComplete, $commandAst, $fakeBoundParameters)
    $resources = (Get-M365DSCExportComponentName) -like "$wordToComplete*"
    foreach ($resource in $resources)
    {
        [System.Management.Automation.CompletionResult]::new($resource, $resource, 'ParameterValue', $resource)
    }
}

<#
.SYNOPSIS
    Exports tenant configuration to Microsoft365DSC configuration content.

.DESCRIPTION
    Entry point for ReverseDSC export.
    Validates authentication inputs, resolves target resources and executes extraction. The generated configuration is written
    to Path and FileName. Nothing is returned unless WithStatistics is specified.

.PARAMETER LaunchWebUI
    Indicates that the export Web UI should be launched.

.PARAMETER Path
    Specifies the output path for exported configuration files.

.PARAMETER FileName
    Specifies the output configuration file name.

.PARAMETER ConfigurationName
    Specifies the generated DSC configuration name.

.PARAMETER Components
    Specifies component names to export.

.PARAMETER ExcludeComponents
    Specifies component names to exclude.

.PARAMETER Workloads
    Specifies workloads used to derive components.

.PARAMETER Mode
    Specifies the export mode.

.PARAMETER GenerateInfo
    Indicates whether informational metadata should be generated in export output.

.PARAMETER Filters
    Specifies resource-level filters used during export. A value is one filter string or a list of
    filter strings, and the resource exports once per list entry.

.PARAMETER ApplicationId
    Specifies the application id used for app-based authentication.

.PARAMETER TenantId
    Specifies the tenant name used for authentication, for example contoso.onmicrosoft.com or contoso.onsovcloud.com.
    A tenant GUID is not accepted.

.PARAMETER ApplicationSecret
    Specifies the application secret used for app-based authentication.

.PARAMETER CertificateThumbprint
    Specifies the certificate thumbprint used for app-based authentication.

.PARAMETER Credential
    Specifies delegated credentials used for authentication.

.PARAMETER CertificatePassword
    Specifies the password used to read the certificate file.

.PARAMETER CertificatePath
    Specifies the certificate file path used for app-based authentication.

.PARAMETER ManagedIdentity
    Indicates that managed identity authentication should be used.

.PARAMETER AccessTokens
    Specifies one or more pre-acquired access tokens.

.PARAMETER SubscriptionId
    Specifies the Azure subscription id used by Azure resources.

.PARAMETER Validate
    Indicates whether the exported configuration should be validated.

.PARAMETER Parallel
    Indicates whether export should execute in parallel.

.PARAMETER ThrottleLimit
    Specifies the number of parallel workers. Requires Parallel. Default: 3.

.PARAMETER TokenReplacement
    Specifies token replacement mappings applied to exported content.

.PARAMETER WithStatistics
    Indicates whether export statistics should be collected.

.PARAMETER IncludeDependencies
    Indicates whether dependency extraction and DependsOn generation should run.

.EXAMPLE
    PS> Export-M365DSCConfiguration -Components @("AADApplication", "AADConditionalAccessPolicy", "AADGroupsSettings") -Credential $Credential

.EXAMPLE
    PS> Export-M365DSCConfiguration -Mode 'Default' -ApplicationId '2560bb7c-bc85-415f-a799-841e10ec4f9a' -TenantId 'contoso.onmicrosoft.com' -ApplicationSecret 'abcdefghijkl'

.EXAMPLE
    PS> Export-M365DSCConfiguration -Components @("AADApplication", "AADConditionalAccessPolicy", "AADGroupsSettings") -Credential $Credential -Path 'C:\DSC' -FileName 'MyConfig.ps1'

.EXAMPLE
    PS> Export-M365DSCConfiguration -Credential $Credential -Filters @{AADApplication = "DisplayName eq 'MyApp'"} -TokenReplacement @{ 'alternate-email.onmicrosoft.com' = 'AlternateEmail' }

.EXAMPLE
    PS> Export-M365DSCConfiguration -Workloads @("SPO") -ExcludeComponents @("SPOPropertyBag") -Credential $Credential

.EXAMPLE
    PS> Export-M365DSCConfiguration -Workloads @("SPO") -ApplicationId $clientId -TenantId $tenantName -CertificateThumbprint $certThumbprint -IncludeDependencies

.EXAMPLE
    PS> Export-M365DSCConfiguration -Workloads @("SPO") -ApplicationId $clientId -TenantId $tenantName -CertificateThumbprint $certThumbprint -IncludeDependencies -Parallel -ThrottleLimit 2

.FUNCTIONALITY
    Public
#>
function Export-M365DSCConfiguration
{
    [CmdletBinding(DefaultParameterSetName = 'Export')]
    param
    (
        [Parameter(ParameterSetName = 'WebUI')]
        [Switch]
        $LaunchWebUI,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $Path,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $FileName,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $ConfigurationName,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String[]]
        $Components,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String[]]
        $ExcludeComponents,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [ValidateSet('AAD', 'ADO', 'AZURE', 'COMMERCE', 'DEFENDER', 'EXO', 'FABRIC', 'INTUNE', 'O365', 'OD', 'PLACES', 'PLANNER', 'PP', 'SC', 'SENTINEL', 'SH', 'SPO', 'TEAMS', 'VIVA')]
        [System.String[]]
        $Workloads,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [ValidateSet('Default', 'Full')]
        [System.String]
        $Mode = 'Default',

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.Boolean]
        $GenerateInfo = $false,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.Collections.Hashtable]
        $Filters,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $ApplicationId,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [ValidateScript({
                $invalid = $false
                if ([System.Guid]::TryParse($_, [ref][System.Guid]::Empty))
                {
                    throw 'Please provide the tenant name (e.g., contoso.onmicrosoft.com or contoso.onsovcloud.com for sovereign tenants) for TenantId instead of its GUID.'
                }
                $invalid = $_ -notmatch '.onmicrosoft.' -and $_ -notmatch '.onsovcloud.'
                if ($invalid)
                {
                    Write-Warning -Message 'We recommend providing the TenantId property in the format of <tenant>.onmicrosoft.* or <tenant>.onsovcloud.* for sovereign tenants.'
                }
                return $true
            })]
        [System.String]
        $TenantId,

        # TODO: Change to PSCredential during next breaking change
        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $ApplicationSecret,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $CertificateThumbprint,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.Management.Automation.PSCredential]
        $Credential,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.Management.Automation.PSCredential]
        $CertificatePassword,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $CertificatePath,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [Switch]
        $ManagedIdentity,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String[]]
        $AccessTokens,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.String]
        $SubscriptionId,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [Switch]
        $Validate,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel', Mandatory = $true)]
        [Switch]
        $Parallel,

        [Parameter(ParameterSetName = 'ExportParallel')]
        [ValidateRange(1, [System.Int32]::MaxValue)]
        [System.Int32]
        $ThrottleLimit = 3,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [System.Collections.Hashtable]
        $TokenReplacement,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [Switch]
        $WithStatistics,

        [Parameter(ParameterSetName = 'Export')]
        [Parameter(ParameterSetName = 'ExportParallel')]
        [Switch]
        $IncludeDependencies
    )

    # LaunchWebUI specified, launching that now
    if ($LaunchWebUI)
    {
        Write-M365DSCHost -Message "Launching web page 'https://export.microsoft365dsc.com'"
        Start-Process -FilePath 'https://export.microsoft365dsc.com'
        return
    }

    if ($IncludeDependencies.IsPresent)
    {
        Write-Warning -Message "The -IncludeDependencies parameter is currently in preview. Please review the generated configuration to ensure it captures the dependencies as expected.
         If you encounter any issues or have feedback, please report it at https://github.com/Microsoft365DSC/Microsoft365DSC."
    }

    # Check ErrorActionPreference - Azure DevOps and other Pipeline environments set it to 'Stop' by default
    if ($ErrorActionPreference -eq 'Stop' -and -not $PSBoundParameters.ContainsKey('ErrorAction'))
    {
        $ErrorActionPreference = 'Continue'
    }

    ##### FIRST CHECK AUTH PARAMETERS
    if ($PSBoundParameters.ContainsKey('Credential') -eq $true -and `
            -not [System.String]::IsNullOrEmpty($Credential))
    {
        if ($Credential.Username -notmatch '.onmicrosoft.' -and $Credential.Username -notmatch '.onsovcloud.')
        {
            Write-Warning -Message 'We recommend providing the username in the format of <tenant>.onmicrosoft.* (or <tenant>.onsovcloud.* for sovereign tenants) for the Credential property.'
        }
    }

    if ($PSBoundParameters.ContainsKey('CertificatePath') -eq $true -and `
            $PSBoundParameters.ContainsKey('CertificatePassword') -eq $false)
    {
        throw 'You have to specify CertificatePassword when you specify CertificatePath'
    }

    if ($PSBoundParameters.ContainsKey('CertificatePassword') -eq $true -and `
            $PSBoundParameters.ContainsKey('CertificatePath') -eq $false)
    {
        throw 'You have to specify CertificatePath when you specify CertificatePassword'
    }

    if ($PSBoundParameters.ContainsKey('ApplicationId') -eq $true -and `
            $PSBoundParameters.ContainsKey('Credential') -eq $false -and `
            $PSBoundParameters.ContainsKey('TenantId') -eq $false)
    {
        throw 'You have to specify TenantId when you specify ApplicationId'
    }

    if ($PSBoundParameters.ContainsKey('ApplicationId') -eq $true -and `
            $PSBoundParameters.ContainsKey('TenantId') -eq $true -and `
            $PSBoundParameters.ContainsKey('Credential') -eq $false -and `
        ($PSBoundParameters.ContainsKey('CertificateThumbprint') -eq $false -and `
                $PSBoundParameters.ContainsKey('ApplicationSecret') -eq $false -and `
                $PSBoundParameters.ContainsKey('CertificatePath') -eq $false))
    {
        throw 'You have to specify ApplicationSecret, CertificateThumbprint or CertificatePath when you specify ApplicationId/TenantId'
    }

    if (($PSBoundParameters.ContainsKey('ApplicationId') -eq $false -or `
                $PSBoundParameters.ContainsKey('TenantId') -eq $false) -and `
        ($PSBoundParameters.ContainsKey('CertificateThumbprint') -eq $true -or `
                $PSBoundParameters.ContainsKey('ApplicationSecret') -eq $true -or `
                $PSBoundParameters.ContainsKey('CertificatePath') -eq $true))
    {
        throw 'You have to specify ApplicationId and TenantId when you specify ApplicationSecret, CertificateThumbprint or CertificatePath'
    }

    # Default to Credential if no authentication mechanism were provided
    if ($PSBoundParameters.ContainsKey('Credential') -eq $false -and `
            $ManagedIdentity.IsPresent -eq $false -and `
            $PSBoundParameters.ContainsKey('ApplicationId') -eq $false -and `
            $PSBoundParameters.ContainsKey('AccessTokens') -eq $false)
    {
        $Credential = Get-Credential
        $PSBoundParameters['Credential'] = $Credential
    }

    $currentStartDateTime = [System.DateTime]::Now

    Clear-M365DSCHostMessageCache

    # Initialize the relation assembly and reset its state for this export session
    Initialize-M365DSCDllLoader -ErrorAction Stop
    Reset-M365DSCExportState
    Initialize-M365DSCExportCollectionCache
    Clear-ConfigurationDataContent

    # Track cross-resource relations only when the caller asked for DependsOn output.
    if ($IncludeDependencies.IsPresent)
    {
        $null = New-M365DSCExportRelationSession
    }

    $previousProgressPreference = $Global:ProgressPreference
    $Global:M365DSCExportInProgress = $true
    try
    {
        # Suppress Progress overlays
        $Global:ProgressPreference = 'SilentlyContinue'

        #region Telemetry
        $data = [System.Collections.Generic.Dictionary[[System.String], [System.Object]]]::new()

        $data.Add('Path', -not [System.String]::IsNullOrEmpty($Path))
        $data.Add('FileName', -not [System.String]::IsNullOrEmpty($FileName))
        $data.Add('Components', $Components)
        $data.Add('Workloads', $Workloads)
        #endregion

        Confirm-M365DSCDependencies

        # Make sure we are not connected to Microsoft Graph on another tenant
        # except if connected through MSCloudLoginAssistant - it will handle the connection
        try
        {
            Confirm-M365DSCLoadedModule -ModuleName 'Microsoft.Graph.Authentication'
            $currentConnectionProfile = Get-MSCloudLoginConnectionProfile -Workload 'MicrosoftGraph'
            if ($null -ne (Get-MgContext) -and -not $currentConnectionProfile.Connected)
            {
                Disconnect-MgGraph -ErrorAction Stop | Out-Null
                Reset-MSCloudLoginConnectionProfileContext -Workload 'MicrosoftGraph'
            }
        }
        catch
        {
            Write-Verbose -Message 'No existing connections to Microsoft Graph'
        }

        $Tenant = Get-M365DSCTenantNameFromParameterSet -ParameterSet $PSBoundParameters
        $Script:ConnectionMode = Get-M365DSCAuthenticationMode $PSBoundParameters
        $data.Add('Tenant', $Tenant)
        $currentExportID = (New-Guid).ToString()
        $data.Add('M365DSCExportId', $currentExportID)
        $data.Add('ConnectionMode', $Script:ConnectionMode)

        # Define connection to Graph parameters because it is required by the telemetry.
        $telemetryParams = @{}
        foreach ($parameterName in @('Credential', 'ApplicationId', 'TenantId', 'ApplicationSecret', 'CertificateThumbprint', 'CertificatePath', 'AccessTokens'))
        {
            if ($PSBoundParameters.ContainsKey($parameterName) -and -not [System.String]::IsNullOrEmpty($PSBoundParameters[$parameterName]))
            {
                $telemetryParams[$parameterName] = $PSBoundParameters[$parameterName]
            }
        }
        if ($null -ne $CertificatePassword)
        {
            $telemetryParams['CertificatePassword'] = $CertificatePassword.Password
        }
        if ($ManagedIdentity.IsPresent)
        {
            $telemetryParams['Identity'] = $true
        }
        Set-M365DSCTelemetryConnectionParameter -Parameters $telemetryParams

        Add-M365DSCTelemetryEvent -Type 'ExportInitiated' -Data $data
        Initialize-M365DSCResourcesDictionary
        if ($PSBoundParameters.ContainsKey('TokenReplacement'))
        {
            Set-M365DSCStringReplacementMap -Map $TokenReplacement
        }

        $extractParams = @{
            Credential            = $Credential
            ExcludeComponents     = $ExcludeComponents
            Mode                  = $Mode
            Path                  = $Path
            FileName              = $FileName
            ConfigurationName     = $ConfigurationName
            ApplicationId         = $ApplicationId
            ApplicationSecret     = $ApplicationSecret
            TenantId              = $TenantId
            CertificateThumbprint = $CertificateThumbprint
            CertificatePath       = $CertificatePath
            CertificatePassword   = $CertificatePassword
            ManagedIdentity       = $ManagedIdentity.IsPresent
            AccessTokens          = $AccessTokens
            SubscriptionId        = $SubscriptionId
            GenerateInfo          = $GenerateInfo
            Filters               = $Filters
            Validate              = $Validate.IsPresent
            Parallel              = $Parallel.IsPresent
            ThrottleLimit         = $ThrottleLimit
            ErrorAction           = $ErrorActionPreference
            WithStatistics        = $WithStatistics.IsPresent
            IncludeDependencies   = $IncludeDependencies.IsPresent
        }

        if ($null -ne $Workloads)
        {
            Write-M365DSCHost -Message "Exporting Microsoft 365 configuration for Workloads: $($Workloads -join ', ')"
            $extractParams.Workloads = $Workloads
        }
        elseif ($null -ne $Components)
        {
            Write-M365DSCHost -Message "Exporting Microsoft 365 configuration for Components: $($Components -join ', ')"
            $extractParams.Components = $Components
        }
        else
        {
            Write-M365DSCHost -Message "Exporting Microsoft 365 configuration for Mode: $Mode"
            $extractParams.AllComponents = $true
        }
        Start-M365DSCConfigurationExtract @extractParams

        if ($IncludeDependencies.IsPresent)
        {
            $relationSession = [Microsoft365DSC.Relations.ExportRelationSession]::Current
            if ($null -eq $relationSession -or $relationSession.InstanceCount -eq 0)
            {
                Write-Warning -Message ('No resource instances were recorded for dependency tracking, so no DependsOn ' + `
                    'statements were generated. Please report this at https://github.com/Microsoft365DSC/Microsoft365DSC.')
            }
        }
    }
    finally
    {
        Reset-M365DSCExportState
        $Global:M365DSCExportInProgress = $false
        $Global:ProgressPreference = $previousProgressPreference
    }

    $data = [System.Collections.Generic.Dictionary[[System.String], [System.Object]]]::new()
    if ([System.String]::IsNullOrEmpty($Tenant) -and -not [System.String]::IsNullOrEmpty($TenantId))
    {
        $data.Add('Tenant', $TenantId)
    }
    else
    {
        $data.Add('Tenant', $Tenant)
    }
    $data.Add('M365DSCExportId', $currentExportID)
    $data.Add('ConnectionMode', $Script:ConnectionMode)
    $timeTaken = [System.DateTime]::Now.Subtract($currentStartDateTime)
    $data.Add('TotalSeconds', $timeTaken.TotalSeconds)
    Add-M365DSCTelemetryEvent -Type 'ExportCompleted' -Data $data
}

<#
.SYNOPSIS
    Retrieves package files from the SharePoint tenant app catalog.

.DESCRIPTION
    Connects to SharePoint Online, enumerates app catalog package files, and returns package metadata used by export and validation routines.
    Doesn't return anything when the tenant has no app catalog.

.PARAMETER Credential
    Specifies delegated credentials used for SharePoint connection.

.PARAMETER ApplicationId
    Specifies the application id used for app-based authentication.

.PARAMETER TenantId
    Specifies the tenant id or tenant domain used for authentication.

.PARAMETER ApplicationSecret
    Specifies the application secret used for app-based authentication.

.PARAMETER CertificatePath
    Specifies the certificate path used for app-based authentication.

.PARAMETER CertificatePassword
    Specifies the certificate password used for app-based authentication.

.PARAMETER CertificateThumbprint
    Specifies the certificate thumbprint used for app-based authentication.

.PARAMETER ManagedIdentity
    Indicates that managed identity authentication should be used.

.PARAMETER AccessTokens
    Specifies the access tokens used for authentication.

.FUNCTIONALITY
    Internal

.OUTPUTS
    System.Collections.Hashtable[]
#>
function Get-AllSPOPackages
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param
    (
        [Parameter()]
        [System.Management.Automation.PSCredential]
        $Credential,

        [Parameter()]
        [System.String]
        $ApplicationId,

        [Parameter()]
        [System.String]
        $TenantId,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $ApplicationSecret,

        [Parameter()]
        [System.String]
        $CertificatePath,

        [Parameter()]
        [System.Management.Automation.PSCredential]
        $CertificatePassword,

        [Parameter()]
        [System.String]
        $CertificateThumbprint,

        [Parameter()]
        [Switch]
        $ManagedIdentity,

        [Parameter()]
        [System.String[]]
        $AccessTokens
    )

    $null = New-M365DSCConnection -Workload 'PnP' `
        -InboundParameters $PSBoundParameters

    $tenantAppCatalogUrl = Get-PnPTenantAppCatalogUrl -ErrorAction Stop
    if ([System.String]::IsNullOrEmpty($tenantAppCatalogUrl))
    {
        return
    }

    $null = New-M365DSCConnection -Workload 'PnP' `
        -InboundParameters $PSBoundParameters `
        -Url $tenantAppCatalogUrl

    [System.Array]$spfxFiles = @(Find-PnPFile -List 'AppCatalog' -Match '*.sppkg' -ErrorAction Stop)
    [System.Array]$appFiles = @(Find-PnPFile -List 'AppCatalog' -Match '*.app' -ErrorAction Stop)
    [System.Array]$catalogApps = @(Get-PnPApp -ErrorAction SilentlyContinue)

    $filesToDownload = @()
    $matchedAppTitles = @()
    foreach ($file in ($spfxFiles + $appFiles))
    {
        $filesToDownload += @{
            Name  = $file.Name
            Site  = $tenantAppCatalogUrl
            Title = $file.Title
        }

        $identityValue = $file.Name.ToLower().Replace('.app', '').Replace('.sppkg', '')
        $app = $catalogApps | Where-Object -Property Title -EQ $identityValue | Select-Object -First 1
        if ($null -eq $app)
        {
            $app = $catalogApps | Where-Object -Property Title -EQ $file.Title | Select-Object -First 1
        }
        if ($null -ne $app)
        {
            $matchedAppTitles += $app.Title
        }
    }

    foreach ($app in $catalogApps)
    {
        if (-not [System.String]::IsNullOrEmpty($app.Title) -and $app.Title -notin $matchedAppTitles)
        {
            $filesToDownload += @{
                Name       = $null
                Site       = $tenantAppCatalogUrl
                Title      = $app.Title
                IsStoreApp = $true
            }
        }
    }

    return $filesToDownload
}

<#
.SYNOPSIS
    Detects duplicate primary-key resource instances in configuration content.

.DESCRIPTION
    Parses configuration content, computes each resource primary identity, and returns conflicts where duplicate primary keys are found.

.PARAMETER ConfigurationContent
    Specifies DSC configuration content to analyze.

.EXAMPLE
    PS> Get-M365DSCConfigurationConflict -ConfigurationContent "content"

.FUNCTIONALITY
    Public

.OUTPUTS
    Array
#>
function Get-M365DSCConfigurationConflict
{
    [CmdletBinding()]
    [OutputType([System.Array])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ConfigurationContent
    )

    $results = @()
    Write-Verbose -Message "Converting configuration's content into a PowerShell Object using DSCParser"
    $schemaCachePath = Join-Path -Path $PSScriptRoot -ChildPath '../DscSchemaCache.json'
    $parsedContent = ConvertTo-DSCObject -Content $ConfigurationContent -SchemaCachePath $schemaCachePath

    $seenIdentities = @{}
    $keyPropertiesByResource = @{}
    foreach ($component in $parsedContent)
    {
        if (-not $keyPropertiesByResource.ContainsKey($component.ResourceName))
        {
            $resourceDefinition = Get-M365DSCResourceDefinition -ResourceName $component.ResourceName
            if ($null -eq $resourceDefinition)
            {
                $keyPropertiesByResource[$component.ResourceName] = $null
            }
            else
            {
                $keyPropertiesByResource[$component.ResourceName] = @(($resourceDefinition.Properties | Where-Object -Property Option -EQ 'Key').Name)
            }
        }

        $keyProperties = $keyPropertiesByResource[$component.ResourceName]
        if ($null -eq $keyProperties)
        {
            Write-Verbose -Message "Unknown resource {$($component.ResourceName)}, skipping conflict check for {$($component.ResourceInstanceName)}"
            continue
        }

        $primaryKeyValues = ''
        foreach ($keyProperty in $keyProperties)
        {
            $primaryKeyValues += "$($component.$keyProperty)|"
        }
        $entryValue = "[$($component.ResourceName)]$primaryKeyValues"
        if ($seenIdentities.ContainsKey($entryValue))
        {
            Write-Verbose -Message "Found primary key conflict in resource {$($component.ResourceInstanceName)}"
            $currentEntry = @{
                ResourceName         = $component.ResourceName
                InstanceName         = $component.ResourceInstanceName
                AdditionalProperties = @{}
                Reason               = 'DuplicatePrimaryKey'
            }

            foreach ($keyProperty in $keyProperties)
            {
                $currentEntry.AdditionalProperties.Add($keyProperty, $component.$keyProperty)
            }
            $results += $currentEntry
        }
        else
        {
            $seenIdentities[$entryValue] = $true
        }
    }
    return $results
}

<#
.SYNOPSIS
    Sends a push notification using configured global endpoint settings.

.DESCRIPTION
    Sends a POST request to the configured push notification endpoint with optional global body and header overrides.

.PARAMETER Body
    Specifies the request body sent to the endpoint.

.EXAMPLE
    PS> Send-M365DSCPushNotification -Body "This is a test"

.FUNCTIONALITY
    Internal

.OUTPUTS
    $null
#>
function Send-M365DSCPushNotification
{
    [CmdletBinding()]
    [OutputType($null)]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Body
    )

    if (-not [System.String]::IsNullOrEmpty($Global:M365DSCPushNotificationsURI))
    {
        if (-not [System.String]::IsNullOrEmpty($Global:M365DSCPushNotificationsBody))
        {
            $Body = $Global:M365DSCPushNotificationsBody
        }
        $postRequest = @{
            Method      = "Post"
            URI         = $Global:M365DSCPushNotificationsURI
            Body        = $Body
            ErrorAction = "SilentlyContinue"
        }
        if (-not [System.String]::IsNullOrEmpty($Global:M365DSCPushNotificationsHeaders))
        {
            $postRequest.Add("Headers", $Global:M365DSCPushNotificationsHeaders)
        }
        $null = Invoke-RestMethod @postRequest
    }
}

Export-ModuleMember -Function @(
    'Start-M365DSCConfigurationExtract',
    'Export-M365DSCConfiguration',
    'Export-M365DSCResource',
    'Get-AllSPOPackages',
    'Get-M365DSCConfigurationConflict',
    'Send-M365DSCPushNotification'
)
