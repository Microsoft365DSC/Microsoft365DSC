$Script:M365DSCMgxBatchCommand = $null
$Script:M365DSCMgxBatchCommandResolved = $false

<#
.SYNOPSIS
    Returns the Mgx batch cmdlet when it can be used, otherwise $null.

.DESCRIPTION
    Resolves Invoke-MgxBatchRequest once per session and caches the CommandInfo. Returns $null on
    PowerShell versions below 7.6, when M365DSC.mgx is not installed, or when the installed version
    predates FollowNextLink, so callers fall back to the Microsoft Graph SDK. Resolving by name on
    every call would pay command discovery each time.

.OUTPUTS
    System.Management.Automation.CommandInfo
#>
function Get-M365DSCMgxBatchCommand
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.CommandInfo])]
    param ()

    if (-not $Script:M365DSCMgxBatchCommandResolved)
    {
        $Script:M365DSCMgxBatchCommandResolved = $true
        if ($PSVersionTable.PSVersion -ge [Version] '7.6')
        {
            $command = Get-Command -Name 'Invoke-MgxBatchRequest' -ErrorAction SilentlyContinue
            if ($null -ne $command -and $command.Parameters.ContainsKey('FollowNextLink'))
            {
                $Script:M365DSCMgxBatchCommand = $command
            }
        }
    }

    return $Script:M365DSCMgxBatchCommand
}

<#
.SYNOPSIS
    Merges every page of a batch sub-response into its value collection.

.DESCRIPTION
    A sub-response to a list request has only the first page. Follows '@odata.nextLink' until the
    collection is complete and replaces the value array in place. Neither the Graph $batch endpoint nor
    Invoke-MgxBatchRequest pages sub-responses.

.PARAMETER Response
    Specifies the batch sub-response. Left untyped so the value collection is replaced on the caller's
    own object rather than on a coerced copy.
#>
function Resolve-M365DSCBatchResponsePaging
{
    [CmdletBinding()]
    param (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Response
    )

    if ($null -eq $Response -or $null -eq $Response.body -or $null -eq $Response.body.'@odata.nextLink')
    {
        return
    }

    $value = @()
    if ($null -ne $Response.body.value)
    {
        $value += @($Response.body.value)
    }
    $nextLink = $Response.body.'@odata.nextLink'
    while ($nextLink)
    {
        Write-Verbose -Message "Fetching next page of results from $nextLink..."
        try
        {
            $nextPageResponse = Invoke-MgGraphRequest -Method GET -Uri $nextLink -ErrorAction Stop
        }
        catch
        {
            # Keep the already read pages and flag the collection as partial like Mgx does
            Write-Warning -Message "Paging stopped at $nextLink. The exported data for this sub-request is partial. Error: $($_.Exception.Message)"
            $Response.pagingIncomplete = $true
            break
        }
        if ($null -ne $nextPageResponse.value)
        {
            $value += @($nextPageResponse.value)
        }
        $nextLink = $nextPageResponse.'@odata.nextLink'
    }

    $Response.body.value = $value
}

<#
.SYNOPSIS
    Sends Graph batch requests through the Mgx batch cmdlet.

.DESCRIPTION
    Pipes every request into a single Invoke-MgxBatchRequest call, which chunks them, retries each item
    on throttling and transient failures, echoes the caller's id back on every row, and follows
    '@odata.nextLink' so a sub-request against a collection returns all of it rather than its first
    page. A collection Mgx could not drain in full is reported through pagingIncomplete.

.PARAMETER Requests
    Specifies the requests, as hashtables with id, method and url members.

.PARAMETER BatchCommand
    Specifies the resolved Invoke-MgxBatchRequest command.

.OUTPUTS
    System.Collections.Generic.List[System.Collections.Hashtable]
#>
function Invoke-M365DSCMgxBatchRequest
{
    [CmdletBinding()]
    [OutputType([System.Collections.Generic.List[System.Collections.Hashtable]])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.Hashtable[]]
        $Requests,

        [Parameter(Mandatory = $true)]
        [System.Management.Automation.CommandInfo]
        $BatchCommand
    )

    $batchResponses = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
    if ($Requests.Count -eq 0)
    {
        return , $batchResponses
    }

    $items = @()
    foreach ($request in $Requests)
    {
        $item = @{
            Id     = $request.id
            Url    = $request.url
            Method = if ([System.String]::IsNullOrEmpty($request.method)) { 'GET' } else { $request.method }
        }
        if ($null -ne $request.body)
        {
            $item.Body = $request.body
        }
        $items += $item
    }

    Write-Verbose -Message "Sending BATCH Request with $($Requests.Count) sub-requests through Mgx..."
    $batchErrors = @()
    $results = @($items | & $BatchCommand -ApiVersion 'beta' -FollowNextLink -ErrorAction SilentlyContinue -ErrorVariable batchErrors -WarningAction SilentlyContinue)

    $perItemErrorIds = @('BatchItemError', 'BatchItemNotSent', 'BatchNextLinkRefused', 'BatchPagingFailed', 'BatchPagingTruncated')
    foreach ($batchError in $batchErrors)
    {
        $errorId = ([System.String] $batchError.FullyQualifiedErrorId).Split(',')[0]
        if ($perItemErrorIds -contains $errorId)
        {
            continue
        }
        Write-Warning -Message "Batch request failed: $($batchError.Exception.Message)"
    }

    if ($results.Count -lt $Requests.Count)
    {
        $returnedIds = @($results.Id)
        $missingIds = @(($Requests | Where-Object -FilterScript { $returnedIds -notcontains [System.String] $_.id }).id)
        Write-Verbose -Message "Batch sub-requests without a response: $($missingIds -join ', ')"
    }

    foreach ($result in $results)
    {
        $response = @{
            id     = $result.Id
            status = $result.Status
            body   = $result.Body
        }

        if ($result.PagingIncomplete)
        {
            $response.pagingIncomplete = $true
            Write-Warning -Message "Batch sub-request '$($result.Id)' returned an incomplete collection for $($result.Url). The exported data for it is partial."
        }

        $batchResponses.Add($response)
    }

    return , $batchResponses
}

<#
.SYNOPSIS
    Reads the Retry-After header of a throttled batch sub-response.

.PARAMETER Response
    Specifies the batch sub-response.

.OUTPUTS
    System.Int32. The delay in seconds, or 0 when the header is missing or not a number of seconds.
#>
function Get-M365DSCBatchResponseRetryAfter
{
    [CmdletBinding()]
    [OutputType([System.Int32])]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowNull()]
        [System.Object]
        $Response
    )

    $headers = $Response.headers
    if ($headers -isnot [System.Collections.IDictionary])
    {
        return 0
    }

    foreach ($headerName in @($headers.Keys))
    {
        $seconds = 0
        if ($headerName -eq 'Retry-After' -and [System.Int32]::TryParse([System.String] $headers[$headerName], [ref] $seconds) -and $seconds -gt 0)
        {
            return $seconds
        }
    }

    return 0
}

<#
.SYNOPSIS
    Sends Graph batch requests through the Microsoft Graph SDK.

.DESCRIPTION
    Splits requests into batch payloads and sends them to Graph. Throttled sub-requests are retried up
    to five times with Retry-After or exponential backoff. Rows still throttled after the last retry are
    returned with status 429. Used when the Mgx batch cmdlet is unavailable.

.PARAMETER Requests
    Specifies the requests, as hashtables with id, method and url members.

.PARAMETER ThrottlingDelayInSeconds
    Specifies delay before retrying throttled batches.

.PARAMETER BatchRequestSize
    Specifies maximum number of sub-requests per batch call.

.OUTPUTS
    System.Collections.Generic.List[System.Collections.Hashtable]
#>
function Invoke-M365DSCLegacyBatchRequest
{
    [CmdletBinding()]
    [OutputType([System.Collections.Generic.List[System.Collections.Hashtable]])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.Hashtable[]]
        $Requests,

        [Parameter()]
        [System.Int32]
        $ThrottlingDelayInSeconds = 5,

        [Parameter()]
        [System.Int32]
        $BatchRequestSize = 20
    )

    $batchResponses = [System.Collections.Generic.List[System.Collections.Hashtable]]::new()
    $halfBatchSize = [System.Math]::Ceiling($BatchRequestSize / 2)
    $maxRetryCount = 5
    $i = 0
    while ($i -lt $Requests.Count)
    {
        $pendingRequests = @($Requests[$i..([System.Math]::Min($i + $BatchRequestSize - 1, $Requests.Count - 1))])
        $windowSize = $pendingRequests.Count
        $retryCount = 0
        $throttledResponses = @()

        while ($pendingRequests.Count -gt 0)
        {
            $request = @{
                requests = $pendingRequests
            }

            Write-Verbose -Message "Sending BATCH Request with $($pendingRequests.Count) sub-requests (starting at index $i)..."
            $apiResponse = $null
            $failureReason = 'returned no responses'
            try
            {
                $apiResponse = Invoke-MgGraphRequest -Method POST `
                    -Uri 'beta/$batch' `
                    -Body ($request | ConvertTo-Json -Depth 10) `
                    -ErrorAction Stop
            }
            catch
            {
                $failureReason = "failed: $($_.Exception.Message)"
            }

            if ($null -eq $apiResponse.responses)
            {
                Write-Verbose -Message "Batch request starting at index $i $failureReason."
                if ($retryCount -gt 0)
                {
                    $throttledIds = @($throttledResponses.id)
                    Write-Warning -Message "Batch retry $failureReason. Giving up on batch sub-requests: $($throttledIds -join ', ')."
                    foreach ($throttledResponse in $throttledResponses)
                    {
                        $batchResponses.Add($throttledResponse)
                    }
                }
                else
                {
                    Write-Warning -Message "Batch request $failureReason. Skipping batch sub-requests: $(@($pendingRequests.id) -join ', ')."
                }
                break
            }

            $throttledResponses = @()
            $retryAfterInSeconds = 0
            foreach ($response in $apiResponse.responses)
            {
                if ($response.status -eq 429)
                {
                    $throttledResponses += $response
                    $retryAfterInSeconds = [System.Math]::Max($retryAfterInSeconds, (Get-M365DSCBatchResponseRetryAfter -Response $response))
                    continue
                }

                if ($response.status -eq 200)
                {
                    Resolve-M365DSCBatchResponsePaging -Response $response
                }
                $batchResponses.Add($response)
            }

            if ($throttledResponses.Count -eq 0)
            {
                break
            }

            $throttledIds = @($throttledResponses.id)
            if ($retryCount -ge $maxRetryCount)
            {
                Write-Warning -Message "Throttling persisted after $maxRetryCount retries. Giving up on batch sub-requests: $($throttledIds -join ', ')."
                foreach ($throttledResponse in $throttledResponses)
                {
                    $batchResponses.Add($throttledResponse)
                }
                break
            }

            $delayInSeconds = $retryAfterInSeconds
            if ($delayInSeconds -le 0)
            {
                $delayInSeconds = $ThrottlingDelayInSeconds * [System.Math]::Pow(2, $retryCount)
            }
            $retryCount++

            Write-Warning -Message "Throttling encountered, pausing $delayInSeconds seconds and repeating $($throttledIds.Count) sub-requests..."
            Start-Sleep -Seconds $delayInSeconds
            $BatchRequestSize = [System.Math]::Max($halfBatchSize, [System.Math]::Floor($BatchRequestSize / 2))
            $pendingRequests = @($pendingRequests | Where-Object -FilterScript { $throttledIds -contains $_.id })
            if ($pendingRequests.Count -eq 0)
            {
                foreach ($throttledResponse in $throttledResponses)
                {
                    $batchResponses.Add($throttledResponse)
                }
            }
        }

        $i += $windowSize
    }

    return , $batchResponses
}

<#
.SYNOPSIS
    Normalizes a Graph request URI to the leading-slash, version-prefixed form.

.DESCRIPTION
    Resources build Graph URIs two ways: an absolute URL, usually by concatenating the connection
    profile's ResourceUrl with 'beta/...', or a relative '/beta/...' path. This function normalizes
    both forms to the latter in order for the batch request to be built consistently.

.PARAMETER Uri
    The URI to normalize.

.OUTPUTS
    System.String
#>
function ConvertTo-M365DSCGraphRelativeUri
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri
    )

    $relative = $Uri
    if ($relative -match '^[a-z][a-z0-9+.-]*://')
    {
        $parsed = $null
        if ([System.Uri]::TryCreate($relative, [System.UriKind]::Absolute, [ref] $parsed))
        {
            $relative = $parsed.PathAndQuery
        }
    }

    if (-not $relative.StartsWith('/'))
    {
        $relative = '/' + $relative
    }

    return $relative
}

<#
.SYNOPSIS
    Resolves Invoke-MgxRequest once per session and caches the CommandInfo.

.DESCRIPTION
    Returns $null on PowerShell versions below 7.6 and when M365DSC.mgx is not installed for callers
    to fall back to the Microsoft Graph SDK.

.OUTPUTS
    System.Management.Automation.CommandInfo
#>
function Get-M365DSCMgxRequestCommand
{
    [CmdletBinding()]
    [OutputType([System.Management.Automation.CommandInfo])]
    param ()

    if (-not $Script:M365DSCMgxRequestCommandResolved)
    {
        $Script:M365DSCMgxRequestCommandResolved = $true
        if ($PSVersionTable.PSVersion -ge [Version] '7.6')
        {
            $Script:M365DSCMgxRequestCommand = Get-Command -Name 'Invoke-MgxRequest' -ErrorAction SilentlyContinue
        }
    }

    return $Script:M365DSCMgxRequestCommand
}

<#
.SYNOPSIS
    Sends a single Microsoft Graph request through Mgx when it is available.

.DESCRIPTION
    Normalizes the URI, then sends the request through Mgx on PowerShell 7.6 or later and through
    the Microsoft Graph SDK otherwise.

.PARAMETER Method
    The HTTP method to use.

.PARAMETER Uri
    The request URI, absolute or relative.

.PARAMETER Body
    The request body. Serialized to JSON for Mgx unless it is already a string.

.PARAMETER Headers
    Additional request headers.

.PARAMETER ContentType
    The request content type. Mgx exposes no content type parameter, so supplying this sends the
    request through the Microsoft Graph SDK.

.PARAMETER SkipHttpErrorCheck
    Returns the response for an error status instead of throwing. Mgx exposes no equivalent that
    preserves the error body, so supplying this sends the request through the Microsoft Graph SDK.

.PARAMETER SingleItem
    Indicates that the request reads one object by id. A malformed id then counts as a missing object.

.PARAMETER All
    Follows '@odata.nextLink' until the collection is complete and returns the first page with its
    value replaced by every item.

.NOTES
    Mgx returns the items of a collection directly while the Microsoft Graph SDK returns them under a
    'value' key. A collection from Mgx is wrapped so that both paths hand callers the same shape.

.OUTPUTS
    System.Object
#>
function Invoke-M365DSCGraphRequest
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter()]
        [ValidateSet('GET', 'POST', 'PATCH', 'PUT', 'DELETE')]
        [System.String]
        $Method = 'GET',

        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri,

        [Parameter()]
        [System.Object]
        $Body,

        [Parameter()]
        [System.Collections.IDictionary]
        $Headers,

        [Parameter()]
        [System.String]
        $ContentType,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $SkipHttpErrorCheck,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $SingleItem,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $All
    )

    # SilentlyContinue only hides that the object does not exist
    if ($ErrorActionPreference -eq 'SilentlyContinue' -and -not $SkipHttpErrorCheck)
    {
        $ErrorActionPreference = 'Stop'
        $PSBoundParameters['ErrorAction'] = 'Stop'
        try
        {
            return Invoke-M365DSCGraphRequest @PSBoundParameters
        }
        catch
        {
            if ((Test-M365DSCNotFoundError -ErrorRecord $_) -or
                ($SingleItem -and (Get-M365DSCErrorStatusCode -ErrorRecord $_) -eq 400))
            {
                return $null
            }
            throw
        }
    }

    $relativeUri = ConvertTo-M365DSCGraphRelativeUri -Uri $Uri
    $mgxCommand = Get-M365DSCMgxRequestCommand
    $useMgx = $null -ne $mgxCommand -and
        -not $PSBoundParameters.ContainsKey('ContentType') -and
        -not $SkipHttpErrorCheck

    $firstPage = $null
    $items = $null
    $currentUri = $relativeUri

    while ($true)
    {
        if ($useMgx)
        {
            # Mgx reads a literal {id} as a placeholder for pipeline input
            $invokeParams = @{
                ApiVersion  = if ($currentUri -match '^/beta') { 'beta' } else { 'v1.0' }
                Method      = $Method
                Uri         = [regex]::Replace($currentUri, '^/beta|^/v1.0', '') -replace '\{id\}', '%7Bid%7D'
                ErrorAction = 'Stop'
            }

            if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body)
            {
                $invokeParams['Body'] = if ($Body -is [System.String]) { $Body } else { $Body | ConvertTo-Json -Depth 99 -Compress }
            }
            if ($PSBoundParameters.ContainsKey('Headers') -and $null -ne $Headers -and $Headers.Keys.Count -gt 0)
            {
                $invokeParams['Headers'] = $Headers
            }

            if ($All)
            {
                $invokeParams['All'] = $true
            }
            elseif ($mgxCommand.Parameters.ContainsKey('Envelope'))
            {
                $invokeParams['Envelope'] = $true
            }

            $response = & $mgxCommand @invokeParams

            if ($All)
            {
                return @{ value = @($response) }
            }
        }
        else
        {
            $invokeParams = @{
                Method      = $Method
                Uri         = $currentUri
                ErrorAction = 'Stop'
            }

            if ($PSBoundParameters.ContainsKey('Body') -and $null -ne $Body)
            {
                $invokeParams['Body'] = $Body
            }
            if ($PSBoundParameters.ContainsKey('Headers') -and $null -ne $Headers -and $Headers.Keys.Count -gt 0)
            {
                $invokeParams['Headers'] = $Headers
            }
            if ($PSBoundParameters.ContainsKey('ContentType'))
            {
                $invokeParams['ContentType'] = $ContentType
            }
            if ($SkipHttpErrorCheck)
            {
                $invokeParams['SkipHttpErrorCheck'] = $true
            }

            $response = Invoke-MgGraphRequest @invokeParams
        }

        if (-not $All)
        {
            if ($useMgx -and $null -ne $response -and $response -isnot [System.Collections.IDictionary] -and $response -is [System.Collections.IEnumerable] -and $response -isnot [System.String])
            {
                return @{ value = @($response) }
            }

            return $response
        }

        if ($null -eq $response)
        {
            break
        }

        if ($null -eq $items)
        {
            $items = @()
        }

        $isDictionary = $response -is [System.Collections.IDictionary]
        if ($null -eq $firstPage -and $isDictionary)
        {
            $firstPage = $response
        }

        $page = if ($isDictionary -and $response.Contains('value')) { $response['value'] } elseif ($isDictionary) { $null } else { $response }
        foreach ($item in $page)
        {
            $items += $item
        }

        $nextLink = if ($isDictionary -and $response.Contains('@odata.nextLink')) { $response['@odata.nextLink'] } else { $null }
        if ([System.String]::IsNullOrEmpty($nextLink))
        {
            break
        }

        $currentUri = ConvertTo-M365DSCGraphRelativeUri -Uri $nextLink
    }

    if ($null -eq $items)
    {
        return $null
    }

    $result = @{}
    if ($null -ne $firstPage)
    {
        foreach ($key in $firstPage.Keys)
        {
            if ($key -ne 'value' -and $key -ne '@odata.nextLink')
            {
                $result[$key] = $firstPage[$key]
            }
        }
    }
    $result['value'] = $items

    return $result
}

<#
.SYNOPSIS
    Sends Microsoft Graph batch requests with throttling backoff handling.

.DESCRIPTION
    Splits requests into batch payloads, sends them to Graph, detects throttling responses, and retries with reduced batch size when needed.
    Throws when a request has no response or failed with another status than 404.

.PARAMETER Requests
    An array of hashtables representing the requests to be sent in the batch.
    A request hashtable should contain the following keys:
    - id: A unique identifier for the request.
    - method: The HTTP method to use (e.g., GET, POST).
    - url: The API endpoint URL.

.PARAMETER AsList
    Indicates that results should be returned as a generic list.

.PARAMETER ThrottlingDelayInSeconds
    Specifies delay before retrying throttled batches.

.PARAMETER BatchRequestSize
    Specifies maximum number of sub-requests per batch call.

.PARAMETER SkipErrorCheckForUrl
    Specifies a wildcard pattern for the request URLs that write a warning instead of throwing.

.PARAMETER SkipErrorCheck
    Returns all failed requests with their status instead of throwing.

.EXAMPLE
    $requests = @(
        @{
            id = '1'
            method = 'GET'
            url = '/users'
        }
    )
    Invoke-M365DSCGraphBatchRequest -Requests $requests

.OUTPUTS
    System.Collections.Hashtable[]
#>
function Invoke-M365DSCGraphBatchRequest
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable[]])]
    param (
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [System.Collections.Hashtable[]]
        $Requests,

        [Parameter()]
        [switch]
        $AsList,

        [Parameter()]
        [System.Int32]
        $ThrottlingDelayInSeconds = 5,

        [Parameter()]
        [System.Int32]
        $BatchRequestSize = 20,

        [Parameter()]
        [System.String]
        $SkipErrorCheckForUrl,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $SkipErrorCheck
    )

    $mgxBatchCommand = Get-M365DSCMgxBatchCommand
    if ($null -ne $mgxBatchCommand)
    {
        $batchResponses = Invoke-M365DSCMgxBatchRequest -Requests $Requests -BatchCommand $mgxBatchCommand
    }
    else
    {
        $batchResponses = Invoke-M365DSCLegacyBatchRequest -Requests $Requests `
            -ThrottlingDelayInSeconds $ThrottlingDelayInSeconds `
            -BatchRequestSize $BatchRequestSize
    }

    if (-not $SkipErrorCheck)
    {
        $responsesById = @{}
        foreach ($response in $batchResponses)
        {
            $responsesById[[System.String] $response.id] = $response
        }

        $skippedErrors = @()
        foreach ($request in $Requests)
        {
            $errorMessage = ''
            $response = $responsesById[[System.String] $request.id]
            if ($null -eq $response)
            {
                $errorMessage = "didn't return any response."
            }
            elseif ($response.status -ne 404 -and ($response.status -lt 200 -or $response.status -ge 400))
            {
                $errorMessage = "failed with status '$($response.status)'. $($response.body.error.message)"
            }

            if ([System.String]::IsNullOrEmpty($errorMessage))
            {
                continue
            }
            if ($request.url -notlike $SkipErrorCheckForUrl)
            {
                throw "The batch request '$($request.url)' $errorMessage"
            }
            $skippedErrors += $errorMessage
        }

        if ($skippedErrors.Count -gt 0)
        {
            Write-Warning -Message "Could not read '$SkipErrorCheckForUrl' for $($skippedErrors.Count) object(s). The first request $($skippedErrors[0])"
        }
    }

    if ($AsList)
    {
        return $batchResponses
    }
    return $batchResponses.ToArray()
}

Export-ModuleMember -Function @(
    'Invoke-M365DSCGraphBatchRequest',
    'Invoke-M365DSCGraphRequest'
)
