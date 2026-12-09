using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADGSAPrivateAccessApplication : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the Private Access application.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The type of private application.')]
    [ValidateSet('nonwebapp', 'quickaccessapp')]
    [System.String] $ApplicationType

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether the application is accessible via the Zero Trust Network Access client.')]
    [System.Nullable[System.Boolean]] $IsAccessibleViaZTNAClient

    [DscProperty()]
    [System.ComponentModel.Description('The name of the connector group assigned to this application.')]
    [System.String] $ConnectorGroupName

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether private DNS resolution is enabled. Applicable to Quick Access apps only.')]
    [System.Nullable[System.Boolean]] $IsDnsResolutionEnabled

    [DscProperty()]
    [System.ComponentModel.Description('List of application segments defining the private network destinations.')]
    [MSFT_AADGSAPrivateAccessApplicationSegment[]] $Segments

    [DscProperty()]
    [System.ComponentModel.Description('The object ID of the underlying Azure AD application. Used for efficient lookups after initial creation.')]
    [System.String] $ObjectId

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the workload''s Admin.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory tenant used for authentication.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Azure Active Directory application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword.')]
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

    # Export-only. Not part of the resource schema.
    [System.String] $Filter

    hidden static [System.String] $PrivateAccessTemplateId = '8adf8e6e-67b2-4cf2-a259-e3dc5476c621'

    [AADGSAPrivateAccessApplication] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADGSAPrivateAccessApplication]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of AAD GSA Private Access Application {$($this.DisplayName)}"

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            $baseUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl

            $getValue = $null
            if (-not $this.ExportedInstance -or $this.ExportedInstance.displayName -ne $this.DisplayName)
            {
                $getValue = $this.ResolvePrivateAccessApplication($baseUrl)
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "Could not find AAD GSA Private Access Application {$($this.DisplayName)}"
                return $this.AsResult($nullResult)
            }

            $appId = [System.String] $getValue.id
            $onPremPub = $getValue.onPremisesPublishing

            $navigationCache = $this.ResourceCache['NavigationCache']
            $cachedNavigation = $null
            if ($null -ne $navigationCache -and $navigationCache.ContainsKey($appId))
            {
                $cachedNavigation = $navigationCache[$appId]
            }

            if ($null -ne $cachedNavigation)
            {
                # Export() already resolved onPremisesPublishing, the connector group and the segments for this
                # application through batched requests, so no further Graph calls are needed here.
                if ($null -eq $onPremPub)
                {
                    $onPremPub = $cachedNavigation.OnPremisesPublishing
                }
                $resolvedConnectorGroupName = $cachedNavigation.ConnectorGroupName
                $complexSegments = $cachedNavigation.Segments
            }
            else
            {
                $navigationData = $this.GetConnectorGroupAndSegments($appId, $baseUrl)
                $resolvedConnectorGroupName = $navigationData.ConnectorGroupName
                $complexSegments = $navigationData.Segments
            }

            $results = @{
                DisplayName               = $getValue.displayName
                ApplicationType           = $onPremPub.applicationType
                IsAccessibleViaZTNAClient = $onPremPub.isAccessibleViaZTNAClient
                ConnectorGroupName        = $resolvedConnectorGroupName
                IsDnsResolutionEnabled    = $onPremPub.isDnsResolutionEnabled
                Segments                  = [Array] $complexSegments
                ObjectId                  = $appId
                Ensure                    = 'Present'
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

        Write-Verbose -Message "Setting configuration of AAD GSA Private Access Application {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('MicrosoftGraph')

        $currentInstance = $this.Get().ToHashtable()
        $baseUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating AAD GSA Private Access Application {$($this.DisplayName)}"

            $newApp = Invoke-MgBetaInstantiateApplicationTemplate `
                -ApplicationTemplateId $([AADGSAPrivateAccessApplication]::PrivateAccessTemplateId) `
                -DisplayName $this.DisplayName

            # The beta instantiate response exposes the application's id as 'objectId', not 'id' like v1.0 does.
            $appId = $newApp.application.objectId
            if ([System.String]::IsNullOrEmpty($appId))
            {
                $appId = $newApp.application.id
            }

            $onPremPublishingBody = @{
                applicationType           = $this.ApplicationType
                isAccessibleViaZTNAClient = $this.IsAccessibleViaZTNAClient
                trafficRoutingMethod      = 'none'
            }
            $null = $this.UpdateOnPremisesPublishingWithRetry($appId, $onPremPublishingBody, $true)

            if (-not [System.String]::IsNullOrEmpty($this.ConnectorGroupName))
            {
                $this.SetConnectorGroup($appId, $this.ConnectorGroupName, $baseUrl)
            }

            if ($null -ne $this.Segments -and $this.Segments.Count -gt 0)
            {
                foreach ($segment in $this.Segments)
                {
                    $this.AddSegment($appId, $segment, $baseUrl)
                }
            }

            if ($this.IsDnsResolutionEnabled)
            {
                $dnsBody = @{
                    isDnsResolutionEnabled = $true
                }
                $null = $this.UpdateOnPremisesPublishingWithRetry($appId, $dnsBody, $false)
            }
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            $appId = $currentInstance.ObjectId
            Write-Verbose -Message "Updating AAD GSA Private Access Application {$($this.DisplayName)} with Id {$appId}"

            $onPremBody = @{}
            $onPremUpdated = $false

            if ($this.GetBoundParameters().ContainsKey('ApplicationType') -and $this.ApplicationType -ne $currentInstance.ApplicationType)
            {
                $onPremBody.applicationType = $this.ApplicationType
                $onPremUpdated = $true
            }
            if ($this.GetBoundParameters().ContainsKey('IsAccessibleViaZTNAClient') -and $this.IsAccessibleViaZTNAClient -ne $currentInstance.IsAccessibleViaZTNAClient)
            {
                $onPremBody.isAccessibleViaZTNAClient = $this.IsAccessibleViaZTNAClient
                $onPremUpdated = $true
            }
            if ($this.GetBoundParameters().ContainsKey('IsDnsResolutionEnabled') -and $this.IsDnsResolutionEnabled -ne $currentInstance.IsDnsResolutionEnabled)
            {
                $onPremBody.isDnsResolutionEnabled = $this.IsDnsResolutionEnabled
                $onPremUpdated = $true
            }

            if ($onPremUpdated)
            {
                $null = $this.UpdateOnPremisesPublishingWithRetry($appId, $onPremBody, $false)
            }

            if ($this.GetBoundParameters().ContainsKey('ConnectorGroupName') -and $this.ConnectorGroupName -ne $currentInstance.ConnectorGroupName)
            {
                $this.SetConnectorGroup($appId, $this.ConnectorGroupName, $baseUrl)
            }

            if ($this.GetBoundParameters().ContainsKey('Segments'))
            {
                $currentSegments = @()
                if ($null -ne $currentInstance.Segments)
                {
                    $currentSegments = $currentInstance.Segments
                }
                $this.SyncSegments($appId, $this.Segments, $currentSegments, $baseUrl)
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            $appId = $currentInstance.ObjectId
            Write-Verbose -Message "Removing AAD GSA Private Access Application {$($this.DisplayName)} with Id {$appId}"
            Remove-MgBetaApplication -ApplicationId $appId | Out-Null
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            CompareRules = @(
                @{ Type = 'IgnoreNested'; Paths = @('Segments[].Id') }
            )
        }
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
            $baseUrl = (Get-MSCloudLoginConnectionProfile -Workload MicrosoftGraph).ResourceUrl
            $filterQuery = "applicationTemplateId eq '$([AADGSAPrivateAccessApplication]::PrivateAccessTemplateId)'"
            if (-not [System.String]::IsNullOrEmpty($this.Filter))
            {
                $filterQuery = "$filterQuery and $($this.Filter)"
            }
            # Graph rejects $select combined with $filter for onPremisesPublishing on this collection, so each
            # candidate's onPremisesPublishing, connector group and segments are resolved in a batch below.
            [array] $candidates = Get-MgBetaApplication -Filter $filterQuery -Property @('id', 'appId', 'displayName') -All

            $navigationCache = $this.BuildNavigationCache($candidates, $baseUrl)
            $this.ResourceCache['NavigationCache'] = $navigationCache
            # applicationTemplateId matches every custom (non-gallery) application in the tenant, so only the
            # candidates confirmed as Private Access apps by the navigation cache are exported.
            [array] $exportedInstances = $candidates | Where-Object -FilterScript { $navigationCache.ContainsKey([System.String] $_.id) }

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($config in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                $displayedKey = $config.displayName
                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $displayedKey" -DeferWrite
                $Params = @{
                    DisplayName = $config.displayName
                    ObjectId    = $config.id
                }

                # Get() resolves onPremisesPublishing, the connector group and the segments from the navigation
                # cache built above, so no further per-application Graph calls happen here.
                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)

                if ($null -ne $Results.Segments -and $Results.Segments.Count -gt 0)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.Segments `
                        -CIMInstanceName 'AADGSAPrivateAccessApplicationSegment'

                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.Segments = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('Segments') | Out-Null
                    }
                }

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('Segments')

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

    hidden [System.Collections.Hashtable] BuildNavigationCache([System.Object[]] $Candidates, [System.String] $BaseUrl)
    {
        $cache = @{}
        if ($null -eq $Candidates -or $Candidates.Count -eq 0)
        {
            return $cache
        }

        $onPremRequests = @()
        foreach ($candidate in $Candidates)
        {
            $onPremRequests += @{
                id     = [System.String] $candidate.id
                method = 'GET'
                url    = "/applications/$($candidate.id)?`$select=id,appId,displayName,onPremisesPublishing"
            }
        }
        $onPremResponses = Invoke-M365DSCGraphBatchRequest -Requests $onPremRequests

        # A non-200 status (most commonly 404) here means the application has no onPremisesPublishing
        # configured at all, which is expected for the many non-Private-Access custom applications that
        # also carry this generic template id.
        $privateAccessAppIds = @()
        $onPremisesPublishingById = @{}
        foreach ($onPremResponse in $onPremResponses)
        {
            if ($onPremResponse.status -ne 200)
            {
                continue
            }
            $candidateApplicationType = $onPremResponse.body.onPremisesPublishing.applicationType
            if (-not [AADGSAPrivateAccessApplication]::IsPrivateAccessApplicationType($candidateApplicationType))
            {
                continue
            }
            $privateAccessAppIds += $onPremResponse.id
            $onPremisesPublishingById[$onPremResponse.id] = $onPremResponse.body.onPremisesPublishing
        }

        foreach ($appId in $privateAccessAppIds)
        {
            $cache[$appId] = @{
                OnPremisesPublishing = $onPremisesPublishingById[$appId]
                ConnectorGroupName   = $null
                Segments             = @()
            }
        }

        if ($privateAccessAppIds.Count -eq 0)
        {
            return $cache
        }

        $navigationRequests = @()
        foreach ($appId in $privateAccessAppIds)
        {
            $navigationRequests += @{
                id     = "$appId|connectorGroup"
                method = 'GET'
                url    = "/applications/$appId/connectorGroup"
            }
            $navigationRequests += @{
                id     = "$appId|segments"
                method = 'GET'
                url    = "/applications/$appId/onPremisesPublishing/segmentsConfiguration/microsoft.graph.ipSegmentConfiguration/applicationSegments"
            }
        }
        $navigationResponses = Invoke-M365DSCGraphBatchRequest -Requests $navigationRequests

        foreach ($navigationResponse in $navigationResponses)
        {
            $responseId = [System.String] $navigationResponse.id
            $separator = $responseId.LastIndexOf('|')
            if ($separator -lt 0 -or $navigationResponse.status -ne 200)
            {
                continue
            }
            $appId = $responseId.Substring(0, $separator)
            $kind = $responseId.Substring($separator + 1)
            if (-not $cache.ContainsKey($appId))
            {
                continue
            }

            if ($kind -eq 'connectorGroup' -and -not [System.String]::IsNullOrEmpty($navigationResponse.body.name))
            {
                $cache[$appId].ConnectorGroupName = $navigationResponse.body.name
            }
            elseif ($kind -eq 'segments' -and $null -ne $navigationResponse.body.value)
            {
                $segmentValues = @()
                foreach ($seg in $navigationResponse.body.value)
                {
                    $segmentValues += @{
                        Id              = $seg.id
                        DestinationHost = $seg.destinationHost
                        DestinationType = [AADGSAPrivateAccessApplication]::ConvertFromDestinationTypeGraphValue($seg.destinationType)
                        Ports           = [System.String[]] $seg.ports
                        Protocol        = $seg.protocol
                    }
                }
                $cache[$appId].Segments = [Array] $segmentValues
            }
        }

        return $cache
    }

    hidden [System.Object] ResolvePrivateAccessApplication([System.String] $BaseUrl)
    {
        if (-not [System.String]::IsNullOrEmpty($this.ObjectId))
        {
            $candidate = $this.GetApplicationIfPrivateAccess($this.ObjectId, $BaseUrl)
            if ($null -ne $candidate)
            {
                return $candidate
            }
        }

        # applicationTemplateId identifies every custom (non-gallery) application in the tenant, not only
        # Private Access ones, and Graph rejects $select of onPremisesPublishing together with $filter on this
        # collection. The candidates are listed without it, then each is confirmed individually.
        $filterQuery = "applicationTemplateId eq '$([AADGSAPrivateAccessApplication]::PrivateAccessTemplateId)' and displayName eq '$($this.DisplayName -replace "'", "''")'"
        $candidateSummaries = Get-MgBetaApplication -Filter $filterQuery -Property @('id', 'appId', 'displayName') -All
        foreach ($candidateSummary in $candidateSummaries)
        {
            $candidate = $this.GetApplicationIfPrivateAccess([System.String] $candidateSummary.id, $BaseUrl)
            if ($null -ne $candidate)
            {
                return $candidate
            }
        }

        return $null
    }

    hidden [System.Object] GetApplicationIfPrivateAccess([System.String] $AppId, [System.String] $BaseUrl)
    {
        # A 404 here means the application has no onPremisesPublishing configured at all, which is expected
        # for the many non-Private-Access custom applications that also carry this generic template id.
        $candidate = Invoke-M365DSCCommand -SuppressNotFoundError -ScriptBlock {
            Get-MgBetaApplication -ApplicationId $AppId -Property @('id', 'appId', 'displayName', 'onPremisesPublishing') -ErrorAction Stop
        }
        if ($null -ne $candidate -and [AADGSAPrivateAccessApplication]::IsPrivateAccessApplicationType($candidate.onPremisesPublishing.applicationType))
        {
            return $candidate
        }
        return $null
    }

    hidden static [System.Boolean] IsPrivateAccessApplicationType([System.String] $ApplicationType)
    {
        return $ApplicationType -eq 'nonwebapp' -or $ApplicationType -eq 'quickaccessapp'
    }

    hidden [System.Collections.Hashtable] GetConnectorGroupAndSegments([System.String] $AppId, [System.String] $BaseUrl)
    {
        $resolvedConnectorGroupName = $null
        # An application with no connector group assigned returns a 404 here, which is expected.
        $connectorGroupResponse = Invoke-M365DSCCommand -SuppressNotFoundError -ScriptBlock {
            Get-MgBetaApplicationConnectorGroup -ApplicationId $AppId -ErrorAction Stop
        }
        if ($null -ne $connectorGroupResponse -and -not [System.String]::IsNullOrEmpty($connectorGroupResponse.name))
        {
            $resolvedConnectorGroupName = $connectorGroupResponse.name
        }

        $complexSegments = @()
        # An application with no segments configured returns a 404 here, which is expected.
        $segmentsResponse = Invoke-M365DSCCommand -SuppressNotFoundError -ScriptBlock {
            Invoke-M365DSCGraphRequest -Uri ($BaseUrl + "beta/applications/$AppId/onPremisesPublishing/segmentsConfiguration/microsoft.graph.ipSegmentConfiguration/applicationSegments") -All -ErrorAction Stop
        }
        if ($null -ne $segmentsResponse -and $null -ne $segmentsResponse.value)
        {
            foreach ($seg in $segmentsResponse.value)
            {
                $complexSegments += @{
                    Id              = $seg.id
                    DestinationHost = $seg.destinationHost
                    DestinationType = [AADGSAPrivateAccessApplication]::ConvertFromDestinationTypeGraphValue($seg.destinationType)
                    Ports           = [System.String[]]$seg.ports
                    Protocol        = $seg.protocol
                }
            }
        }

        return @{
            ConnectorGroupName = $resolvedConnectorGroupName
            Segments           = [Array] $complexSegments
        }
    }

    hidden [System.Object] InvokeGraphRequestWithRetry([System.String] $Method, [System.String] $Uri, [System.Collections.Hashtable] $Body, [System.String] $PrimeGetUri)
    {
        if (-not [System.String]::IsNullOrEmpty($PrimeGetUri))
        {
            # The application proxy backend needs the application to have been read at least once before it accepts writes to onPremisesPublishing, matching the GSA portal's own request pattern.
            $null = Invoke-MgGraphRequest -Method GET -Uri $PrimeGetUri -ErrorAction SilentlyContinue
        }

        # A newly instantiated application's onPremisesPublishing sub-resource is not immediately available and returns transient or not-found errors until provisioning completes.
        return Invoke-M365DSCCommand -RetryOnNotFoundError -ScriptBlock {
            $requestParams = @{
                Method      = $Method
                Uri         = $Uri
                ErrorAction = 'Stop'
            }
            if ($null -ne $Body)
            {
                $requestParams.Body = $Body
            }
            Invoke-MgGraphRequest @requestParams
        }
    }

    hidden [System.Object] UpdateOnPremisesPublishingWithRetry([System.String] $AppId, [System.Collections.Hashtable] $OnPremisesPublishingBody, [System.Boolean] $PrimeGet)
    {
        if ($PrimeGet)
        {
            # The application proxy backend needs the application to have been read at least once before it accepts writes to onPremisesPublishing, matching the GSA portal's own request pattern.
            $null = Get-MgBetaApplication -ApplicationId $AppId -ErrorAction SilentlyContinue
        }

        # A newly instantiated application's onPremisesPublishing sub-resource is not immediately available and returns transient or not-found errors until provisioning completes.
        return Invoke-M365DSCCommand -RetryOnNotFoundError -ScriptBlock {
            Update-MgBetaApplication -ApplicationId $AppId -OnPremisesPublishing $OnPremisesPublishingBody -ErrorAction Stop
        }
    }

    hidden [void] SetConnectorGroup([System.String] $AppId, [System.String] $GroupName, [System.String] $BaseUrl)
    {
        $matchedGroups = Get-MgBetaOnPremisePublishingProfileConnectorGroup `
            -OnPremisesPublishingProfileId 'applicationProxy' `
            -Filter "name eq '$($GroupName -replace "'", "''")'" `
            -ErrorAction Stop

        if ($null -eq $matchedGroups -or @($matchedGroups).Count -eq 0)
        {
            throw "Could not find connector group with name: $GroupName"
        }

        $connectorGroupId = @($matchedGroups)[0].id
        $odataId = $BaseUrl + "beta/onPremisesPublishingProfiles/applicationproxy/connectorGroups/$connectorGroupId"
        $null = Invoke-M365DSCCommand -RetryOnNotFoundError -ScriptBlock {
            Set-MgBetaApplicationConnectorGroupByRef -ApplicationId $AppId -OdataId $odataId -ErrorAction Stop
        }
    }

    # TODO: revisit if Microsoft.Graph.Beta.Applications adds a cmdlet for the applications/{id}/onPremisesPublishing
    # segmentsConfiguration sub-resource. As of SDK 2.41.2 only the unrelated, tenant-wide
    # onPremisesPublishingProfiles/{id}/applicationSegments collection has one, so AddSegment and SyncSegments below
    # still call Invoke-MgGraphRequest and Invoke-M365DSCGraphRequest directly.
    hidden [void] AddSegment([System.String] $AppId, [System.Object] $Segment, [System.String] $BaseUrl)
    {
        $segmentBody = @{
            destinationHost = $Segment.DestinationHost
            destinationType = [AADGSAPrivateAccessApplication]::ConvertToDestinationTypeGraphValue($Segment.DestinationType)
        }
        if ($null -ne $Segment.Ports -and $Segment.Ports.Count -gt 0)
        {
            $segmentBody.ports = [System.Collections.ArrayList]@($Segment.Ports)
        }
        if (-not [System.String]::IsNullOrEmpty($Segment.Protocol))
        {
            $segmentBody.protocol = $Segment.Protocol
        }

        $null = $this.InvokeGraphRequestWithRetry('POST', ($BaseUrl + "beta/applications/$AppId/onPremisesPublishing/segmentsConfiguration/microsoft.graph.ipSegmentConfiguration/applicationSegments"), $segmentBody, $null)
    }

    hidden [void] SyncSegments([System.String] $AppId, [System.Object[]] $DesiredSegments, [System.Object[]] $CurrentSegments, [System.String] $BaseUrl)
    {
        $matchedCurrentIds = @()

        foreach ($desired in $DesiredSegments)
        {
            $desiredHost = $desired.DestinationHost
            $desiredType = $desired.DestinationType
            $matchFound = $false

            foreach ($current in $CurrentSegments)
            {
                if ($current.Id -notin $matchedCurrentIds -and
                    $current.DestinationHost -eq $desiredHost -and
                    $current.DestinationType -eq $desiredType)
                {
                    $matchedCurrentIds += $current.Id
                    $matchFound = $true

                    $updateBody = @{}
                    if ($null -ne $desired.Ports -and $desired.Ports.Count -gt 0)
                    {
                        $updateBody.ports = [System.Collections.ArrayList]@($desired.Ports)
                    }
                    if (-not [System.String]::IsNullOrEmpty($desired.Protocol))
                    {
                        $updateBody.protocol = $desired.Protocol
                    }
                    if ($updateBody.Count -gt 0)
                    {
                        Invoke-MgGraphRequest -Method PATCH `
                            -Uri ($BaseUrl + "beta/applications/$AppId/onPremisesPublishing/segmentsConfiguration/microsoft.graph.ipSegmentConfiguration/applicationSegments/$($current.Id)") `
                            -Body $updateBody | Out-Null
                    }
                    break
                }
            }

            if (-not $matchFound)
            {
                $this.AddSegment($AppId, $desired, $BaseUrl)
            }
        }

        foreach ($current in $CurrentSegments)
        {
            if ($current.Id -notin $matchedCurrentIds)
            {
                Invoke-MgGraphRequest -Method DELETE `
                    -Uri ($BaseUrl + "beta/applications/$AppId/onPremisesPublishing/segmentsConfiguration/microsoft.graph.ipSegmentConfiguration/applicationSegments/$($current.Id)") | Out-Null
            }
        }
    }

    hidden static [System.String] ConvertToDestinationTypeGraphValue([System.String] $DestinationType)
    {
        # The Global Secure Access API accepts 'ip' on the wire for the documented 'ipAddress' value.
        if ($DestinationType -eq 'ipAddress')
        {
            return 'ip'
        }
        return $DestinationType
    }

    hidden static [System.String] ConvertFromDestinationTypeGraphValue([System.String] $DestinationType)
    {
        if ($DestinationType -eq 'ip')
        {
            return 'ipAddress'
        }
        return $DestinationType
    }
}

class MSFT_AADGSAPrivateAccessApplicationSegment
{
    [DscProperty()]
    [System.ComponentModel.Description('The destination host for the segment, such as an FQDN or IP address.')]
    [System.String] $DestinationHost

    [DscProperty()]
    [System.ComponentModel.Description('The destination type for the segment.')]
    [ValidateSet('ipAddress', 'ipRange', 'ipRangeCidr', 'fqdn', 'dnsSuffix')]
    [System.String] $DestinationType

    [DscProperty()]
    [System.ComponentModel.Description('List of port ranges for the segment (e.g., ''445-445'', ''3389-3389'').')]
    [System.String[]] $Ports

    [DscProperty()]
    [System.ComponentModel.Description('The protocol for the segment.')]
    [ValidateSet('tcp', 'udp', 'tcp,udp')]
    [System.String] $Protocol

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier of the segment. Read-only.')]
    [System.String] $Id
}
