<#
.SYNOPSIS
    Saves the already exported configuration to a temporary file to prevent data loss
    in case of an error during export.

.DESCRIPTION
    This function stores the already exported configuration to file, so this
    information isn't lost when the export encounters an issue

.PARAMETER Content
    The content to save to the temporary file.

.PARAMETER FileName
    The name of the temporary file to save the content to.

.FUNCTIONALITY
    Internal
#>
function Save-M365DSCPartialExport
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [AllowEmptyString()]
        [System.String]
        $Content,

        [Parameter(Mandatory = $true)]
        [System.String]
        $FileName
    )

    if ([System.String]::IsNullOrEmpty($Content))
    {
        return
    }

    if (-not [System.String]::IsNullOrEmpty($env:TEMP))
    {
        $tempPath = Join-Path -Path $env:TEMP -ChildPath $FileName
        try
        {
            [Microsoft365DSC.Cache.PartialExportWriter]::Append($tempPath, $Content)
        }
        catch
        {
            # Only show the warning once per failed partial export file
            if ($Script:FailedPartialExportFileName -ne $FileName)
            {
                $Script:FailedPartialExportFileName = $FileName
                Write-Warning -Message "Could not write to the partial export file {$tempPath}. The file is incomplete. $($_.Exception.Message)"
            }
        }
    }
}

<#
.DESCRIPTION
    Releases the lock used by Save-M365DSCPartialExport. Call at export completion or on error.

.PARAMETER FileName
    Specifies the name of the partial export file in the temp folder.

.PARAMETER RemoveFile
    Indicates that the partial export file is deleted.

.FUNCTIONALITY
    Internal
#>
function Close-M365DSCPartialExport
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $FileName,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $RemoveFile
    )

    if ([System.String]::IsNullOrEmpty($env:TEMP))
    {
        return
    }

    $partialPath = Join-Path -Path $env:TEMP -ChildPath $FileName
    [Microsoft365DSC.Cache.PartialExportWriter]::Release($partialPath)
    if (-not (Test-Path -LiteralPath $partialPath))
    {
        return
    }

    if ($RemoveFile)
    {
        Remove-Item -LiteralPath $partialPath -Force
    }
    else
    {
        Write-M365DSCHost -Message "Partial Export file was saved at: $partialPath"
    }
}

<#
.SYNOPSIS
    Returns the HTTP status code of an error record.

.DESCRIPTION
    Reads the status code from the response of the exception or from the exception itself.
    The Graph cmdlets use the first form up to PowerShell 7.5 and the second form from 7.6.

.PARAMETER ErrorRecord
    The PowerShell ErrorRecord to inspect.

.OUTPUTS
    [System.Int32] The HTTP status code, or 0 when the error has none.

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCErrorStatusCode
{
    [CmdletBinding()]
    [OutputType([System.Int32])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord
    )

    foreach ($source in @($ErrorRecord.Exception.Response, $ErrorRecord.Exception))
    {
        $statusCode = $source.StatusCode -as [System.Int32]
        if ($statusCode -gt 0)
        {
            return $statusCode
        }
    }

    # The Microsoft Teams module returns the status code in its own exception type
    if ($ErrorRecord.Exception.GetType().Name -eq 'ApiException')
    {
        return ($ErrorRecord.Exception.ErrorCode -as [System.Int32])
    }

    return 0
}

<#
.SYNOPSIS
    Determines whether an error record represents a transient (retriable) error
    such as timeouts, HTTP 5XX, throttling (429), or network failures.

.DESCRIPTION
    Inspects the exception message, HTTP status code, and error details of a
    PowerShell ErrorRecord to classify it as transient or permanent. This is used
    by Invoke-M365DSCCommand to decide whether to retry a failed operation.

.PARAMETER ErrorRecord
    The PowerShell ErrorRecord to inspect.

.OUTPUTS
    [System.Boolean] $true if the error is transient (should be retried), $false otherwise.

.FUNCTIONALITY
    Internal
#>
function Test-M365DSCTransientError
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord
    )

    $message = $ErrorRecord.Exception.Message
    $transientStatusCodes = @(429, 500, 502, 503, 504)

    $statusCode = Get-M365DSCErrorStatusCode -ErrorRecord $ErrorRecord
    if ($statusCode -gt 0)
    {
        return ($statusCode -in $transientStatusCodes)
    }

    # Status codes in the message count only where the message reports a status, e.g. 'Status: 503',
    # '(503)', 'does not indicate success: 503' or '429 (Too Many Requests)'
    $codes = $transientStatusCodes -join '|'
    $statusCodePatterns = @(
        "(?i)\bstatus(\s*code)?\s*[:=]?\s*($codes)\b",
        "\(\s*($codes)\s*\)",
        "(?i)does not indicate success:\s*($codes)\b",
        "\b($codes)\s*\("
    )
    foreach ($pattern in $statusCodePatterns)
    {
        if ($message -match $pattern)
        {
            return $true
        }
    }

    # Common transient error message patterns across all workloads
    $transientPatterns = @(
        '*timed out*',
        '*Too Many Requests*',
        '*throttled*',
        '*Service Unavailable*',
        '*Bad Gateway*',
        '*Gateway Timeout*',
        '*Internal Server Error*',
        '*server side error has occurred*',
        '*connection was closed*',
        '*connection reset*',
        '*Unable to connect*',
        '*Could not establish trust*',
        '*The underlying connection*',
        '*A connection attempt failed*',
        '*An existing connection was forcibly closed*',
        '*request was canceled due to*',
        '*task was canceled*',
        '*Transient*'
    )
    foreach ($pattern in $transientPatterns)
    {
        if ($message -like $pattern)
        {
            return $true
        }
    }

    # match 'timeout' as a whole word
    if ($message -match '(?i)\btime\s?outs?\b')
    {
        return $true
    }

    # Check ErrorDetails.Message for JSON error bodies (common in Graph/Intune)
    if ($null -ne $ErrorRecord.ErrorDetails -and -not [System.String]::IsNullOrEmpty($ErrorRecord.ErrorDetails.Message))
    {
        $detailsMessage = $ErrorRecord.ErrorDetails.Message
        foreach ($pattern in $transientPatterns)
        {
            if ($detailsMessage -like $pattern)
            {
                return $true
            }
        }

        if ($detailsMessage -match '(?i)\btime\s?outs?\b')
        {
            return $true
        }
    }

    return $false
}

<#
.SYNOPSIS
    Determines whether an error record represents a "resource not found" error,
    which is expected during resource lookups by Id.

.DESCRIPTION
    Inspects the exception message, HTTP status code, and error details of a
    PowerShell ErrorRecord to determine if the error indicates that the requested
    resource does not exist. This covers patterns from Microsoft Graph, Exchange
    Online, Teams, SharePoint/PnP, and Security & Compliance workloads.

.PARAMETER ErrorRecord
    The PowerShell ErrorRecord to inspect.

.OUTPUTS
    [System.Boolean] $true if the error indicates the resource was not found, $false otherwise.

.FUNCTIONALITY
    Internal
#>
function Test-M365DSCNotFoundError
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord
    )

    # If it's a missing cmdlet, it could be missing RBAC roles in EXO/SCC
    if (Test-M365DSCAccessError -ErrorRecord $ErrorRecord)
    {
        return $false
    }

    $statusCode = Get-M365DSCErrorStatusCode -ErrorRecord $ErrorRecord
    if ($statusCode -notin @(0, 400))
    {
        return ($statusCode -eq 404)
    }

    if ($ErrorRecord.Exception -is [System.Management.Automation.ParameterBindingException] -or
        $ErrorRecord.Exception -is [System.Management.Automation.ItemNotFoundException])
    {
        return $false
    }

    $messages = @($ErrorRecord.Exception.Message)
    if ($null -ne $ErrorRecord.ErrorDetails -and -not [System.String]::IsNullOrEmpty($ErrorRecord.ErrorDetails.Message))
    {
        # JSON error bodies (common in Graph/Intune)
        $messages += $ErrorRecord.ErrorDetails.Message
    }

    # Remote sessions return binding and validation errors as plain messages
    $otherErrorPatterns = @(
        '*A parameter cannot be found that matches parameter name*',
        '*does not exist as a declared property*'
    )
    foreach ($pattern in $otherErrorPatterns)
    {
        if ($messages -like $pattern)
        {
            return $false
        }
    }

    # Common "not found" patterns across all workloads
    $notFoundPatterns = @(
        '*ResourceNotFound*',
        '*Resource * does not exist*',
        '*resource * not found*',
        '*does not exist*',
        '*doesn''t exist*',
        '*was not found*',
        '*wasn''t found*',
        '*could not be found*',
        '*couldn''t be found*',
        '*cannot be found*',
        '*can''t be found*',
        '*Couldn''t find * as a recipient*',
        '*There isn''t a calendar folder that matches*',
        '*Could not resolve user identity*',
        '*Cannot get site http*',
        '*No keyword dictionary file found*',
        '*NotFound in * endpoint*',
        '*Item not found*',
        '*File Not Found*',
        '*Not Found*',
        '*PlaceNotFound*',
        '*Cannot find*'
    )
    if ($statusCode -eq 400)
    {
        # Graph answers 400 for some missing objects and for every invalid request
        $notFoundPatterns = @(
            '*ResourceNotFound*',
            '*does not exist*',
            '*does not reference a valid application object*',
            '*cannot be found, is missing license*'
        )
    }

    foreach ($currentMessage in $messages)
    {
        foreach ($pattern in $notFoundPatterns)
        {
            if ($currentMessage -like $pattern)
            {
                return $true
            }
        }

        if ($statusCode -eq 0 -and $currentMessage -match '\b404\b')
        {
            return $true
        }
    }

    return $false
}

<#
.SYNOPSIS
    Returns the reason category of a resource the export skipped.

.DESCRIPTION
    Returns AccessDenied for a failed sign-in or a missing permission and NotAvailable for any
    other reason, such as a missing license or a feature the tenant does not offer.

.PARAMETER ErrorRecord
    The error that made the export skip the resource.

.PARAMETER Message
    The message the export skipped the resource with.

.OUTPUTS
    [System.String] AccessDenied or NotAvailable.

.FUNCTIONALITY
    Internal
#>
function Get-M365DSCExportSkipReason
{
    [CmdletBinding(DefaultParameterSetName = 'Message')]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true, ParameterSetName = 'ErrorRecord')]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord,

        [Parameter(Mandatory = $true, ParameterSetName = 'Message')]
        [AllowEmptyString()]
        [System.String]
        $Message
    )

    $messages = @($Message)
    if ($PSCmdlet.ParameterSetName -eq 'ErrorRecord')
    {
        if ((Get-M365DSCErrorStatusCode -ErrorRecord $ErrorRecord) -in @(401, 403))
        {
            return 'AccessDenied'
        }

        $messages = @($ErrorRecord.Exception.Message)
        if ($null -ne $ErrorRecord.ErrorDetails -and -not [System.String]::IsNullOrEmpty($ErrorRecord.ErrorDetails.Message))
        {
            $messages += $ErrorRecord.ErrorDetails.Message
        }
    }

    $accessPatterns = @(
        '*Unauthorized*',
        '*Forbidden*',
        '*Authorization_RequestDenied*',
        '*Insufficient privileges*',
        '*Access denied*',
        '*AccessDenied*',
        '*Access is denied*',
        '*AADSTS*',
        '*permission*'
    )

    foreach ($text in $messages)
    {
        foreach ($pattern in $accessPatterns)
        {
            if ($text -like $pattern)
            {
                return 'AccessDenied'
            }
        }
    }

    return 'NotAvailable'
}

<#
.SYNOPSIS
    Determines whether an error record represents an authentication or authorization error.

.DESCRIPTION
    Inspects the HTTP status code, the exception message and the error details of a
    PowerShell ErrorRecord to determine if the error indicates a failed sign-in or missing
    permissions. A cmdlet that is not available counts as missing permissions, because
    Exchange Online and Security & Compliance only load the cmdlets the assigned roles allow.

.PARAMETER ErrorRecord
    The PowerShell ErrorRecord to inspect.

.OUTPUTS
    [System.Boolean] $true if the error indicates an authentication or authorization failure, $false otherwise.

.FUNCTIONALITY
    Internal
#>
function Test-M365DSCAccessError
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord
    )

    if ((Get-M365DSCErrorStatusCode -ErrorRecord $ErrorRecord) -in @(401, 403))
    {
        return $true
    }

    $accessPatterns = @(
        '*Unauthorized*',
        '*Forbidden*',
        '*Authorization_RequestDenied*',
        '*Insufficient privileges*',
        '*Access denied*',
        '*AccessDenied*',
        '*Access is denied*',
        '*AADSTS*',
        '*is not recognized as a name of a cmdlet*',
        '*is not recognized as the name of a cmdlet*'
    )

    $messages = @($ErrorRecord.Exception.Message)
    if ($null -ne $ErrorRecord.ErrorDetails -and -not [System.String]::IsNullOrEmpty($ErrorRecord.ErrorDetails.Message))
    {
        $messages += $ErrorRecord.ErrorDetails.Message
    }

    foreach ($message in $messages)
    {
        foreach ($pattern in $accessPatterns)
        {
            if ($message -like $pattern)
            {
                return $true
            }
        }
    }

    return $false
}

<#
.SYNOPSIS
    Executes a scriptblock with automatic retry for transient errors and optional
    suppression of "not found" errors.

.DESCRIPTION
    Wraps the execution of external cmdlet calls (Microsoft Graph, Exchange Online,
    Teams, SharePoint, etc.) with resilient error handling. The function:

    - Retries transient errors (timeouts, HTTP 5XX, throttling) with exponential backoff.
    - Optionally returns $null for "not found" errors instead of throwing (for resource
    lookups by Id where the resource may not exist).
    - Throws immediately on permanent, unexpected errors.

    This replaces the pattern of using -ErrorAction SilentlyContinue which swallows
    all errors including transient ones, causing the DSC engine to incorrectly
    report resources as absent.

.PARAMETER ScriptBlock
    The scriptblock containing the cmdlet call to execute. Non-terminating errors are
    promoted to terminating errors, but only after the scriptblock finishes. Use
    -ErrorAction Stop inside it when later statements must not run after a failure.

.PARAMETER SuppressNotFoundError
    When specified, errors classified as "resource not found" (HTTP 404, various
    workload-specific "not found" messages) will cause the function to return $null
    instead of throwing. Use this for lookups by Id where non-existence is expected.

.PARAMETER RetryOnNotFoundError
    When specified, errors classified as "resource not found" will be treated as errors to retry.

.PARAMETER MaxRetries
    Maximum number of retry attempts for transient errors. Default is 3.

.PARAMETER BaseDelayInSeconds
    Base delay in seconds for exponential backoff between retries. The actual delay
    is calculated as BaseDelayInSeconds * 2^(retryCount-1), giving delays of 2, 4, 8
    seconds by default.

.EXAMPLE
    # Lookup by Id with not-found suppression (returns $null if resource doesn't exist)
    PS> $getValue = Invoke-M365DSCCommand -ScriptBlock {
        Get-MgBetaIdentityGovernanceAccessReviewDefinition `
            -AccessReviewScheduleDefinitionId $Id -ErrorAction Stop
    } -SuppressNotFoundError

.EXAMPLE
    # Lookup by filter (no suppression needed — empty results return naturally)
    PS> $getValue = Invoke-M365DSCCommand -ScriptBlock {
        Get-MgBetaIdentityGovernanceAccessReviewDefinition `
            -Filter "DisplayName eq 'MyReview'" -ErrorAction Stop
    }

.EXAMPLE
    # Write operation with retry but no not-found suppression
    PS> Invoke-M365DSCCommand -ScriptBlock {
        New-MgBetaIdentityGovernanceAccessReviewDefinition `
            -BodyParameter $params -ErrorAction Stop
    }

.OUTPUTS
    The output of the ScriptBlock, or $null if a not-found error was suppressed.

.FUNCTIONALITY
    Internal
#>
function Invoke-M365DSCCommand
{
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ScriptBlock]
        $ScriptBlock,

        [Parameter()]
        [switch]
        $SuppressNotFoundError,

        [Parameter()]
        [switch]
        $RetryOnNotFoundError,

        [Parameter()]
        [System.Int32]
        $MaxRetries = 3,

        [Parameter()]
        [System.Int32]
        $BaseDelayInSeconds = 2
    )

    $retryCount = 0
    while ($true)
    {
        try
        {
            # The scriptblock resolves $ErrorActionPreference in the caller's scope.
            # Promote non-terminating errors explicitly.
            $output = & $ScriptBlock 2>&1
            $errorRecord = $output | Where-Object -FilterScript { $_ -is [System.Management.Automation.ErrorRecord] } | Select-Object -First 1
            if ($null -ne $errorRecord)
            {
                throw $errorRecord
            }
            return $output
        }
        catch
        {
            $isTransient = Test-M365DSCTransientError -ErrorRecord $_

            # Check if this is a "not found" error that should return $null
            # Transient errors are never suppressed.
            if ($SuppressNotFoundError -and -not $RetryOnNotFoundError -and -not $isTransient -and (Test-M365DSCNotFoundError -ErrorRecord $_))
            {
                Write-Verbose -Message "Resource not found (expected): $($_.Exception.Message)"
                return $null
            }

            # Check if this is a transient error that warrants retry
            if ($isTransient -and $retryCount -lt $MaxRetries -or ($RetryOnNotFoundError -and (Test-M365DSCNotFoundError -ErrorRecord $_) -and $retryCount -lt $MaxRetries))
            {
                $retryCount++
                $delay = $BaseDelayInSeconds * [System.Math]::Pow(2, $retryCount - 1)
                Write-Verbose -Message "Transient error detected (attempt $retryCount/$MaxRetries). Retrying after ${delay}s: $($_.Exception.Message)"
                Start-Sleep -Seconds $delay
                continue
            }

            # Permanent error or retries exhausted. Throw the exception to be handled by the caller.
            Write-Verbose -Message "Permanent error or max retries reached: $($_.Exception.Message)"
            throw
        }
    }
}

<#
.SYNOPSIS
    Waits until a condition is met, with a maximum number of attempts.

.DESCRIPTION
    Invokes the scriptblock until it returns a truthy value the required number of times in a row.
    Sleeps between attempts only after an unmet result. Used to wait for objects that the service
    replicates with a delay.

.PARAMETER ScriptBlock
    The condition to evaluate. A truthy result counts as met.

.PARAMETER Description
    Describes what is awaited, used in the verbose messages.

.PARAMETER MaxAttempts
    Maximum number of evaluations. Default is 6.

.PARAMETER RetryDelayInSeconds
    Delay after an unmet result. Default is 5 seconds.

.PARAMETER ConsecutiveCount
    Number of consecutive met results required. Default is 1.

.OUTPUTS
    System.Boolean. $true when the condition was met, otherwise $false.

.FUNCTIONALITY
    Internal
#>
function Wait-M365DSCCondition
{
    [CmdletBinding()]
    [OutputType([System.Boolean])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ScriptBlock]
        $ScriptBlock,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Description,

        [Parameter()]
        [System.Int32]
        $MaxAttempts = 6,

        [Parameter()]
        [System.Int32]
        $RetryDelayInSeconds = 5,

        [Parameter()]
        [System.Int32]
        $ConsecutiveCount = 1
    )

    $metCount = 0
    for ($attempt = 1; $attempt -le $MaxAttempts; $attempt++)
    {
        if (& $ScriptBlock)
        {
            $metCount++
            if ($metCount -ge $ConsecutiveCount)
            {
                return $true
            }
            continue
        }

        $metCount = 0
        if ($attempt -lt $MaxAttempts)
        {
            Write-Verbose -Message "Waiting for $Description (attempt $attempt of $MaxAttempts). Retrying in $RetryDelayInSeconds seconds."
            Start-Sleep -Seconds $RetryDelayInSeconds
        }
    }

    Write-Verbose -Message "Stopped waiting for $Description after $MaxAttempts attempts."
    return $false
}

Export-ModuleMember -Function @(
    'Close-M365DSCPartialExport',
    'Get-M365DSCErrorStatusCode',
    'Get-M365DSCExportSkipReason',
    'Invoke-M365DSCCommand',
    'Save-M365DSCPartialExport',
    'Test-M365DSCAccessError',
    'Test-M365DSCNotFoundError',
    'Test-M365DSCTransientError',
    'Wait-M365DSCCondition'
)
