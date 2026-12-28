<#
.SYNOPSIS
    Sends a request to the REST API of a workload.

.DESCRIPTION
    Uses the access token of the connected workload. A GET request returns the items of all pages
    and is repeated after a transient error. A failed request throws with the text of the service.

.PARAMETER Workload
    Specifies the workload that provides the access token.

.PARAMETER Uri
    Specifies the address of the request.

.PARAMETER Method
    Specifies the HTTP method.

.PARAMETER Body
    Specifies the body as an object or as finished JSON.

.PARAMETER ContentType
    Specifies the content type of the body.

.OUTPUTS
    System.Object

.EXAMPLE
    PS> Invoke-M365DSCRestRequest -Workload 'PowerPlatformREST' -Uri $uri -Method 'PUT' -Body $policy

.FUNCTIONALITY
    Internal
#>
function Invoke-M365DSCRestRequest
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter(Mandatory = $true)]
        [ValidateSet('AdminAPI', 'AzureDevOPS', 'DefenderForEndpoint', 'EngageHub', 'Fabric', 'Licensing', 'PowerPlatformREST')]
        [System.String]
        $Workload,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri,

        [Parameter()]
        [ValidateSet('GET', 'POST', 'PATCH', 'PUT', 'DELETE')]
        [System.String]
        $Method = 'GET',

        [Parameter()]
        [System.Object]
        $Body,

        [Parameter()]
        [System.String]
        $ContentType = 'application/json; charset=utf-8'
    )

    $requestParameters = @{
        Uri             = $Uri
        Method          = $Method
        ContentType     = $ContentType
        UseBasicParsing = $true
        ErrorAction     = 'Stop'
        Headers         = @{
            Authorization = (Get-MSCloudLoginConnectionProfile -Workload $Workload).AccessToken
        }
    }
    if ($Body -is [System.String])
    {
        $requestParameters.Body = $Body
    }
    elseif ($null -ne $Body)
    {
        $requestParameters.Body = ConvertTo-Json -InputObject $Body -Depth 20 -Compress
    }

    # A repeated write can create the object twice
    $maxRetries = 0
    if ($Method -eq 'GET')
    {
        $maxRetries = 3
    }

    $result = $null
    $nextUri = $Uri
    while (-not [System.String]::IsNullOrEmpty($nextUri))
    {
        $requestParameters.Uri = $nextUri
        try
        {
            $response = Invoke-M365DSCCommand -ScriptBlock { Invoke-WebRequest @requestParameters } -MaxRetries $maxRetries
        }
        catch
        {
            throw (Get-M365DSCRestException -ErrorRecord $_ -Workload $Workload)
        }

        $page = ConvertFrom-M365DSCRestResponse -Response $response -Method $Method
        if ($null -eq $result)
        {
            $result = $page
        }
        else
        {
            foreach ($property in $page.PSObject.Properties)
            {
                if ($property.Value -is [System.Array])
                {
                    $result.$($property.Name) += $property.Value
                }
            }
        }

        $nextUri = $null
        if ($Method -eq 'GET')
        {
            $nextUri = Get-M365DSCRestNextPageUri -Workload $Workload -Uri $Uri -Response $response -Page $page
        }
        if ($nextUri -eq $requestParameters.Uri)
        {
            $nextUri = $null
        }
    }

    return $result
}

<#
.SYNOPSIS
    Converts the JSON content of a REST response.

.PARAMETER Response
    Specifies the response of Invoke-WebRequest.

.PARAMETER Method
    Specifies the HTTP method of the request.

.OUTPUTS
    System.Object

.FUNCTIONALITY
    Private
#>
function ConvertFrom-M365DSCRestResponse
{
    [CmdletBinding()]
    [OutputType([System.Object])]
    param
    (
        [Parameter()]
        [System.Object]
        $Response,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Method
    )

    if ([System.String]::IsNullOrEmpty($Response.Content))
    {
        return $null
    }

    try
    {
        return ConvertFrom-Json $Response.Content -ErrorAction Stop
    }
    catch
    {
        if ($Method -eq 'GET')
        {
            throw
        }
        Write-Verbose -Message "The $Method request succeeded, but the response is not valid JSON: $_"
    }
}

<#
.SYNOPSIS
    Returns the address of the next page of a list.

.PARAMETER Workload
    Specifies the workload of the request.

.PARAMETER Uri
    Specifies the address of the first page.

.PARAMETER Response
    Specifies the response of Invoke-WebRequest.

.PARAMETER Page
    Specifies the converted content of the response.

.OUTPUTS
    System.String

.FUNCTIONALITY
    Private
#>
function Get-M365DSCRestNextPageUri
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Workload,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Uri,

        [Parameter()]
        [System.Object]
        $Response,

        [Parameter()]
        [System.Object]
        $Page
    )

    foreach ($property in @('@odata.nextLink', 'nextLink', 'continuationUri'))
    {
        if (-not [System.String]::IsNullOrEmpty($Page.$property))
        {
            return $Page.$property
        }
    }

    if ($Workload -ne 'AzureDevOPS')
    {
        return $null
    }

    # Azure DevOPS returns a token in the header or in the body instead of a link
    $tokens = @($Response.Headers.'X-MS-ContinuationToken') + @($Page.continuationToken)
    $token = $tokens | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) } | Select-Object -First 1
    if ($null -eq $token)
    {
        return $null
    }

    $separator = '?'
    if ($Uri.Contains('?'))
    {
        $separator = '&'
    }
    return "$Uri$($separator)continuationToken=$([System.Uri]::EscapeDataString($token))"
}

<#
.SYNOPSIS
    Returns the exception of a failed request with the text of the service in its message.

.PARAMETER ErrorRecord
    Specifies the error of the request.

.PARAMETER Workload
    Specifies the workload of the request.

.OUTPUTS
    System.Exception

.FUNCTIONALITY
    Private
#>
function Get-M365DSCRestException
{
    [CmdletBinding()]
    [OutputType([System.Exception])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Management.Automation.ErrorRecord]
        $ErrorRecord,

        [Parameter(Mandatory = $true)]
        [System.String]
        $Workload
    )

    # Without a response the service was not reached
    if ($null -eq $ErrorRecord.Exception.Response)
    {
        return $ErrorRecord.Exception
    }

    $message = "$($ErrorRecord.Exception.Message) $($ErrorRecord.ErrorDetails.Message)".TrimEnd()
    if ($Workload -eq 'PowerPlatformREST' -and (Get-M365DSCErrorStatusCode -ErrorRecord $ErrorRecord) -eq 403)
    {
        $message = 'Invalid permission for the application. If you are using a custom app registration to authenticate, ' +
            'make sure it is defined as a Power Platform admin management application. For additional information refer to ' +
            'https://learn.microsoft.com/en-us/power-platform/admin/powershell-create-service-principal#registering-an-admin-management-application ' +
            $message
    }

    # The error helpers read the status code from the response
    return [Microsoft.PowerShell.Commands.HttpResponseException]::new($message, $ErrorRecord.Exception.Response)
}

Export-ModuleMember -Function @(
    'Invoke-M365DSCRestRequest'
)
