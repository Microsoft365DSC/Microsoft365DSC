BeforeAll {
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCDllLoader.psm1" -Force -Global
    Initialize-M365DSCDllLoader
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Microsoft365DSC.psd1" -Global

    if (-not (Test-Path -Path 'Function:\Get-MSCloudLoginConnectionProfile'))
    {
        Import-Module -Name "$PSScriptRoot/../Stubs/Generic.psm1" -Function 'Get-MSCloudLoginConnectionProfile' -Global -WarningAction SilentlyContinue
    }
}

Describe 'Invoke-M365DSCRestRequest' {
    BeforeAll {
        Mock -ModuleName M365DSCRestHelper -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            return @{ AccessToken = 'Bearer token' }
        }
        Mock -ModuleName M365DSCErrorHandler -CommandName Start-Sleep
    }

    Context 'When the service returns an HTTP error' {
        BeforeAll {
            Mock -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -MockWith {
                $statusCode = [System.Net.HttpStatusCode] ($Uri.ToString() -split '/')[-1]
                $record = [System.Management.Automation.ErrorRecord]::new(
                    [Microsoft.PowerShell.Commands.HttpResponseException]::new(
                        "Response status code does not indicate success: $([System.Int32] $statusCode) ($statusCode).",
                        [System.Net.Http.HttpResponseMessage]::new($statusCode)),
                    'WebCmdletWebResponseException',
                    [System.Management.Automation.ErrorCategory]::InvalidOperation,
                    $null)
                $record.ErrorDetails = [System.Management.Automation.ErrorDetails]::new('{"message":"Invalid space"}')
                throw $record
            }
        }

        It 'Should throw the status and the response body' {
            $errorRecord = { Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri 'https://example.com/400' } |
                Should -Throw -ExpectedMessage '*400 (BadRequest).*{"message":"Invalid space"}' -PassThru

            Get-M365DSCErrorStatusCode -ErrorRecord $errorRecord | Should -Be 400
        }

        It 'Should name the missing registration of the application for Power Platform' {
            { Invoke-M365DSCRestRequest -Workload 'PowerPlatformREST' -Uri 'https://example.com/403' } |
                Should -Throw -ExpectedMessage '*admin management application*{"message":"Invalid space"}'
        }

        It 'Should send a <Method> request <Count> time(s) when the service is not available' -ForEach @(
            @{ Method = 'GET'; Count = 4 }
            @{ Method = 'POST'; Count = 1 }
        ) {
            { Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri 'https://example.com/503' -Method $Method } | Should -Throw

            Should -Invoke -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -Exactly $Count
        }
    }

    Context 'When the request fails without a response' {
        BeforeAll {
            Mock -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -MockWith {
                throw [System.Net.Http.HttpRequestException]::new('No such host is known.')
            }
        }

        It 'Should rethrow the original error' {
            { Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri 'https://example.com/api' } |
                Should -Throw -ExpectedMessage 'No such host is known.'
        }
    }

    Context 'When the request succeeds' {
        BeforeAll {
            Mock -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -MockWith {
                return [PSCustomObject]@{ Content = '{"id":"space1"}' }
            }
        }

        It 'Should return the parsed content' {
            (Invoke-M365DSCRestRequest -Workload 'EngageHub' -Uri 'https://example.com/api').id | Should -Be 'space1'
        }

        It 'Should send an object as JSON and a string unchanged' {
            Invoke-M365DSCRestRequest -Workload 'Fabric' -Uri 'https://example.com/api' -Method 'POST' -Body @{ name = 'space1' }
            Invoke-M365DSCRestRequest -Workload 'AzureDevOPS' -Uri 'https://example.com/api' -Method 'PATCH' -Body '[{"op":2}]'

            Should -Invoke -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -Exactly 1 -ParameterFilter { $Body -eq '{"name":"space1"}' }
            Should -Invoke -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -Exactly 1 -ParameterFilter { $Body -eq '[{"op":2}]' }
        }
    }

    Context 'When the response has several pages' {
        It 'Should follow <Name>' -ForEach @(
            @{ Name = '@odata.nextLink'; Workload = 'DefenderForEndpoint'; List = 'value'; NextUri = 'https://example.com/page2' }
            @{ Name = 'nextLink'; Workload = 'PowerPlatformREST'; List = 'value'; NextUri = 'https://example.com/page2' }
            @{ Name = 'continuationUri'; Workload = 'Fabric'; List = 'value'; NextUri = 'https://example.com/page2' }
            @{ Name = 'continuationToken'; Workload = 'AzureDevOPS'; List = 'members'; NextUri = 'a b' }
        ) {
            $firstPage = @{ $List = @(1); $Name = $NextUri } | ConvertTo-Json -Compress
            $secondPage = @{ $List = @(2, 3) } | ConvertTo-Json -Compress
            Mock -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -MockWith {
                if ($Uri.AbsoluteUri -in @('https://example.com/page2', 'https://example.com/api?v=1&continuationToken=a%20b'))
                {
                    return [PSCustomObject]@{ Content = $secondPage }
                }
                return [PSCustomObject]@{ Content = $firstPage }
            }

            $result = Invoke-M365DSCRestRequest -Workload $Workload -Uri 'https://example.com/api?v=1'

            $result.$List | Should -Be @(1, 2, 3)
        }

        It 'Should stop when Azure DevOPS returns the same token again' {
            Mock -ModuleName M365DSCRestHelper -CommandName Invoke-WebRequest -MockWith {
                return [PSCustomObject]@{
                    Content = '{"value":[1]}'
                    Headers = @{ 'X-MS-ContinuationToken' = @('token') }
                }
            }

            $result = Invoke-M365DSCRestRequest -Workload 'AzureDevOPS' -Uri 'https://example.com/api'

            $result.value | Should -Be @(1, 1)
        }
    }
}
