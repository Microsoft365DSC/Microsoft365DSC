BeforeAll {
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCDllLoader.psm1" -Force -Global
    Initialize-M365DSCDllLoader
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Microsoft365DSC.psd1" -Global -WarningAction SilentlyContinue

    $missingFunctions = @(@('Export-Certificate', 'Get-DscLocalConfigurationManager') | Where-Object -FilterScript { -not (Test-Path -Path "Function:\$_") })
    if ($missingFunctions.Count -gt 0)
    {
        Import-Module -Name "$PSScriptRoot/../Stubs/Generic.psm1" -Function $missingFunctions -Global -WarningAction SilentlyContinue
    }

    $Script:Password = ConvertTo-SecureString -String 'Pass@word1' -AsPlainText -Force
    $Script:Credential = [System.Management.Automation.PSCredential]::new('admin@contoso.onmicrosoft.com', $Script:Password)
    $Script:TenantGuid = '11111111-2222-3333-4444-555555555555'
    $Script:ApplicationGuid = '66666666-7777-8888-9999-000000000000'
}

Describe 'Start-M365DSCConfigurationExtract' {
    BeforeEach {
        $Script:OutputPath = Join-Path -Path $TestDrive -ChildPath ([System.Guid]::NewGuid().ToString())
        $null = New-Item -Path $Script:OutputPath -ItemType Directory
        $Script:LocationBefore = (Get-Location).Path

        Mock -ModuleName M365DSCReverse -CommandName Test-M365DSCModuleValidity
        Mock -ModuleName M365DSCReverse -CommandName Confirm-M365DSCDependencies
        Mock -ModuleName M365DSCReverse -CommandName Register-M365DSCExportCollectionConsumers
        Mock -ModuleName M365DSCReverse -CommandName Complete-M365DSCExportCollectionConsumer
        Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCAllResources -MockWith {
            [System.String[]] @('AADGroup', 'AADUser')
        }
        Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCResourcesDictionary -MockWith {
            [System.Collections.Concurrent.ConcurrentDictionary[System.String, System.Object]]::new()
        }
        Mock -ModuleName M365DSCReverse -CommandName Set-M365DSCResourcesDictionary
        Mock -ModuleName M365DSCReverse -CommandName Send-M365DSCPushNotification
        Mock -ModuleName M365DSCReverse -CommandName Write-M365DSCHost
        Mock -ModuleName M365DSCReverse -CommandName New-M365DSCConnection -MockWith { throw 'No tenant connection in unit tests' }
        Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCResourceDefinition -MockWith { $null }
        Mock -ModuleName M365DSCReverse -CommandName Invoke-RestMethod -MockWith { throw 'No network in unit tests' }
        if (Get-Command -Name Get-DscLocalConfigurationManager -ErrorAction SilentlyContinue)
        {
            Mock -ModuleName M365DSCReverse -CommandName Get-DscLocalConfigurationManager -MockWith { [PSCustomObject]@{ CertificateID = $null } }
        }
        Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCComponentsWithMostSecureAuthenticationType -MockWith {
            foreach ($resource in $Resources)
            {
                [PSCustomObject]@{ Resource = $resource; AuthMethod = $AuthenticationMethod[0] }
            }
        }
    }

    AfterEach {
        $Global:M365DSCExportInProgress = $false
        Set-Location -Path $Script:LocationBefore
    }

    It 'returns early and restores the location when no selected resource is supported' {
        Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCComponentsWithMostSecureAuthenticationType -MockWith { @() }

        Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
            -Path $Script:OutputPath -WarningAction SilentlyContinue

        (Get-Location).Path | Should -Be $Script:LocationBefore
        Test-Path -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') | Should -BeFalse
        Should -Invoke -ModuleName M365DSCReverse -CommandName Confirm-M365DSCDependencies -Times 0 -Exactly
    }

    It 'returns early when the remaining resources are excluded or unsupported' {
        Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCComponentsWithMostSecureAuthenticationType -MockWith {
            [PSCustomObject]@{ Resource = 'AADGroup'; AuthMethod = $AuthenticationMethod[0] }
        }

        Start-M365DSCConfigurationExtract -Components @('AADUser', 'AADGroup') -ExcludeComponents @('AADGroup') `
            -Credential $Script:Credential -Path $Script:OutputPath -WarningAction SilentlyContinue

        Test-Path -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') | Should -BeFalse
        Should -Invoke -ModuleName M365DSCReverse -CommandName Confirm-M365DSCDependencies -Times 0 -Exactly
    }

    It 'restores the location when the extract throws' {
        Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCComponentsWithMostSecureAuthenticationType -MockWith { throw 'auth lookup failed' }

        { Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential -Path $Script:OutputPath } |
            Should -Throw -ExpectedMessage 'auth lookup failed'

        (Get-Location).Path | Should -Be $Script:LocationBefore
    }

    It 'generates a parsable script for Credential combined with CertificatePath' {
        Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
            -ApplicationId $Script:ApplicationGuid -TenantId $Script:TenantGuid `
            -CertificatePath 'C:\cert.pfx' -CertificatePassword $Script:Credential `
            -Path $Script:OutputPath -WarningAction SilentlyContinue

        $content = Get-Content -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') -Raw

        # The script param block contains both credentials, separated by a comma.
        $scriptParamBlock = $content.Substring(0, $content.IndexOf('Configuration M365TenantConfig'))
        $parseErrors = $null
        $null = [System.Management.Automation.Language.Parser]::ParseInput($scriptParamBlock, [ref]$null, [ref]$parseErrors)
        $parseErrors | Should -BeNullOrEmpty
        $scriptParamBlock | Should -Match '\$Credential,\r\n\r\n    \[Parameter\(\)\]'

        # Each prompt lands in the block of its own credential.
        $certificateBlock = [System.Text.RegularExpressions.Regex]::Match($content, '(?s)if \(\$null -eq \$CertificatePassword\)\r\n    \{(.*?)\}').Groups[1].Value
        $credentialBlock = [System.Text.RegularExpressions.Regex]::Match($content, '(?s)if \(\$null -eq \$Credential\)\r\n    \{(.*?)\}').Groups[1].Value
        $certificateBlock | Should -Match '\$CredsCertificatePassword = Get-Credential'
        $certificateBlock | Should -Not -Match '\$CredsCredential'
        $credentialBlock | Should -Match '\$CredsCredential = Get-Credential'
        $credentialBlock | Should -Not -Match '\$CredsCertificatePassword'
        $content | Should -Match 'M365TenantConfig -ConfigurationData \.\\ConfigurationData\.psd1 -Credential \$Credential -CertificatePassword \$CertificatePassword$'
    }

    It 'declares and prompts for the Credential once when a TenantId is passed with it' {
        Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
            -TenantId $Script:TenantGuid -Path $Script:OutputPath -WarningAction SilentlyContinue

        $content = Get-Content -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') -Raw

        ([System.Text.RegularExpressions.Regex]::Matches($content, '(?m)^        \$Credential\r?$')).Count | Should -Be 1
        ([System.Text.RegularExpressions.Regex]::Matches($content, 'if \(\$null -eq \$Credential\)')).Count | Should -Be 1
        ([System.Text.RegularExpressions.Regex]::Matches($content, '\$CredsCredential = Get-Credential')).Count | Should -Be 1
        $content | Should -Match 'M365TenantConfig -ConfigurationData \.\\ConfigurationData\.psd1 -Credential \$Credential$'
    }

    Context 'with an exported resource' {
        BeforeEach {
            Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCResourceDefinition -MockWith {
                [PSCustomObject]@{ Name = $ResourceName }
            }
            Mock -ModuleName M365DSCReverse -CommandName Test-M365DSCResourceProperty -MockWith { $false }
            Mock -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -MockWith {
                "        AADUser 'Test'`r`n        {`r`n            UserPrincipalName = 'john@contoso.com'`r`n        }`r`n"
            }
        }

        It 'returns the resources that could not be read with the statistics' {
            Mock -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -MockWith {
                if ($ResourceName -eq 'AADGroup')
                {
                    $Global:M365DSCExportResourceSkipMessage = 'Insufficient privileges to complete the operation.'
                    return ''
                }
                $Script:PreferenceInResource = $Global:ErrorActionPreference
                "        AADUser 'Test'`r`n        {`r`n            UserPrincipalName = 'john@contoso.com'`r`n        }`r`n"
            }
            $Global:M365DSCExportResourceSkipMessage = 'Stale message'
            $preferenceBefore = $Global:ErrorActionPreference
            $Global:ErrorActionPreference = 'Continue'

            $statistics = Start-M365DSCConfigurationExtract -Components @('AADGroup', 'AADUser') -Credential $Script:Credential `
                -Path $Script:OutputPath -WithStatistics -WarningAction SilentlyContinue |
                Where-Object -FilterScript { $_ -is [System.Collections.Hashtable] -and $_.ContainsKey('SkippedResources') }
            $preferenceAfter = $Global:ErrorActionPreference
            $Global:ErrorActionPreference = $preferenceBefore

            $Script:PreferenceInResource | Should -Be 'Stop'
            $preferenceAfter | Should -Be 'Continue'
            Should -Invoke -ModuleName M365DSCReverse -CommandName Send-M365DSCPushNotification -Times 1 -Exactly -ParameterFilter {
                $Body -like '*Export completed, some resources were not exported.'
            }
            $statistics.SkippedResourceCount | Should -Be 1
            $statistics.SkippedResources.Count | Should -Be 1
            $statistics.SkippedResources[0].ResourceName | Should -Be 'AADGroup'
            $statistics.SkippedResources[0].Message | Should -Be 'Insufficient privileges to complete the operation.'
            $statistics.ExportedResourceCount | Should -Be 1
            $statistics.TotalResourceCount | Should -Be 2
            $statistics.FailedResourceCount | Should -Be 0
            $statistics.FailedResources.Count | Should -Be 0
            $Global:M365DSCExportResourceSkipMessage | Should -BeNullOrEmpty
            Get-Content -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') -Raw | Should -Match "AADUser 'Test'"
        }

        It 'returns no skipped resources when every export read the tenant' {
            $statistics = Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
                -Path $Script:OutputPath -WithStatistics -WarningAction SilentlyContinue |
                Where-Object -FilterScript { $_ -is [System.Collections.Hashtable] -and $_.ContainsKey('SkippedResources') }

            Should -Invoke -ModuleName M365DSCReverse -CommandName Send-M365DSCPushNotification -Times 1 -Exactly -ParameterFilter {
                $Body -like '*Export completed successfully.'
            }
            $statistics.SkippedResourceCount | Should -Be 0
            $statistics.SkippedResources.Count | Should -Be 0
            $statistics.ExportedResourceCount | Should -Be 1
        }

        It 'returns failed and partially exported resources with the statistics' {
            Mock -ModuleName M365DSCReverse -CommandName Close-M365DSCPartialExport
            Mock -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -MockWith {
                if ($ResourceName -eq 'AADGroup')
                {
                    throw 'The request failed.'
                }
                $Global:M365DSCExportInstanceTally = 3
                $Global:M365DSCExportResourceInstancesCount++
                $Global:M365DSCExportInstanceErrors.Add(@{
                        ResourceName = 'AADUser'
                        InstanceName = 'jane@contoso.com'
                        Message      = 'The user could not be read.'
                    })
                "        AADUser 'Test'`r`n        {`r`n            UserPrincipalName = 'john@contoso.com'`r`n        }`r`n"
            }

            $statistics = Start-M365DSCConfigurationExtract -Components @('AADGroup', 'AADUser') -Credential $Script:Credential `
                -Path $Script:OutputPath -WithStatistics -ErrorAction Continue -WarningAction SilentlyContinue |
                Where-Object -FilterScript { $_ -is [System.Collections.Hashtable] -and $_.ContainsKey('FailedResources') }

            $statistics.ExportedResourceCount | Should -Be 0
            $statistics.PartiallyExportedResourceCount | Should -Be 1
            $statistics.FailedResourceCount | Should -Be 1
            $statistics.SkippedResourceCount | Should -Be 0
            $statistics.TotalResourceCount | Should -Be 2
            $statistics.FailedResources.ResourceName | Should -Be @('AADGroup', 'AADUser')
            $statistics.FailedResources.Message | Should -Be @('The request failed.', 'The user could not be read.')
            $Global:M365DSCExportResourceInstancesCount | Should -Be 3
            $Global:M365DSCExportResourceTypes | Should -Be @('AADGroup', 'AADUser')
            $Global:M365DSCExportInstanceErrors | Should -BeNullOrEmpty
            Should -Invoke -ModuleName M365DSCReverse -CommandName Close-M365DSCPartialExport -Times 1 -Exactly -ParameterFilter { -not $RemoveFile }
            Should -Invoke -ModuleName M365DSCReverse -CommandName Send-M365DSCPushNotification -Times 1 -Exactly -ParameterFilter {
                $Body -like '*Export completed with errors.'
            }
            Get-Content -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') -Raw | Should -Match "AADUser 'Test'"
        }

        It 'stops at the first failed resource when the error action is Stop' {
            Mock -ModuleName M365DSCReverse -CommandName Close-M365DSCPartialExport
            Mock -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -MockWith { throw 'The request failed.' }

            { Start-M365DSCConfigurationExtract -Components @('AADGroup', 'AADUser') -Credential $Script:Credential `
                    -Path $Script:OutputPath -ErrorAction Stop -WarningAction SilentlyContinue } | Should -Throw -ExpectedMessage 'The request failed.'

            Should -Invoke -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -Times 1 -Exactly
            Should -Invoke -ModuleName M365DSCReverse -CommandName Complete-M365DSCExportCollectionConsumer -Times 1 -Exactly
            Should -Invoke -ModuleName M365DSCReverse -CommandName Close-M365DSCPartialExport -Times 1 -Exactly -ParameterFilter { -not $RemoveFile }
            Test-Path -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') | Should -BeFalse
        }

        It 'writes the content of a skipped resource and removes the partial file' {
            Mock -ModuleName M365DSCReverse -CommandName Close-M365DSCPartialExport
            Mock -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -MockWith {
                $Global:M365DSCExportResourceSkipMessage = 'The license is missing.'
                $Global:M365DSCExportInstanceErrors.Add(@{
                        ResourceName = 'AADUser'
                        InstanceName = 'jane@contoso.com'
                        Message      = 'The user could not be read.'
                    })
                "        AADUser 'Test'`r`n        {`r`n            UserPrincipalName = 'john@contoso.com'`r`n        }`r`n"
            }

            $statistics = Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
                -Path $Script:OutputPath -WithStatistics -WarningAction SilentlyContinue |
                Where-Object -FilterScript { $_ -is [System.Collections.Hashtable] -and $_.ContainsKey('SkippedResources') }

            $statistics.SkippedResourceCount | Should -Be 1
            $statistics.PartiallyExportedResourceCount | Should -Be 0
            $statistics.FailedResources.InstanceName | Should -Be 'jane@contoso.com'
            Should -Invoke -ModuleName M365DSCReverse -CommandName Close-M365DSCPartialExport -Times 1 -Exactly -ParameterFilter { $RemoveFile }
            Get-Content -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') -Raw | Should -Match "AADUser 'Test'"
        }

        It 'writes the progress of every resource in order' {
            $Script:HostMessages = [System.Collections.Generic.List[System.String]]::new()
            Mock -ModuleName M365DSCReverse -CommandName Write-M365DSCHost -MockWith { $Script:HostMessages.Add($Message) }

            Start-M365DSCConfigurationExtract -Components @('AADUser', 'AADGroup') -Credential $Script:Credential `
                -Path $Script:OutputPath -WarningAction SilentlyContinue

            $output = $Script:HostMessages -join ''
            $positions = @(
                $output.IndexOf('Starting export in sequential mode...')
                $output.IndexOf('[1/2] Extracting [AADGroup] using {Credentials}...')
                $output.IndexOf('[2/2] Extracting [AADUser] using {Credentials}...')
                $output.IndexOf('Successful exports: {2}')
                $output.IndexOf('Failed exports: {0}')
            )
            $positions | Should -Not -Contain -1
            $positions | Should -Be @($positions | Sort-Object)
        }

        It 'warns when a filter is passed for a resource without a Filter property' {
            Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
                -Filters @{ AADUser = "DisplayName eq 'John'" } -Path $Script:OutputPath -WarningAction SilentlyContinue

            Should -Invoke -ModuleName M365DSCReverse -CommandName Write-M365DSCHost -Times 1 -Exactly -ParameterFilter {
                $Message -like "*You specified a filter for resource {AADUser} but it doesn't support filters*"
            }
            Should -Invoke -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -Times 1 -Exactly -ParameterFilter {
                -not $Parameters.ContainsKey('Filter')
            }
        }

        It 'passes a single filter string to one export call' {
            Mock -ModuleName M365DSCReverse -CommandName Test-M365DSCResourceProperty -MockWith { $PropertyName -eq 'Filter' }

            Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
                -Filters @{ AADUser = "userPrincipalName eq 'john@contoso.com'" } -Path $Script:OutputPath -WarningAction SilentlyContinue

            Should -Invoke -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -Times 1 -Exactly
            Should -Invoke -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -Times 1 -Exactly -ParameterFilter {
                $Parameters.Filter -eq "userPrincipalName eq 'john@contoso.com'"
            }
        }

        It 'runs the export once per filter in a list and joins the output' {
            Mock -ModuleName M365DSCReverse -CommandName Test-M365DSCResourceProperty -MockWith { $PropertyName -eq 'Filter' }
            Mock -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -MockWith {
                $userName = $Parameters.Filter.Split("'")[1]
                "        AADUser '$userName'`r`n        {`r`n            UserPrincipalName = '$userName'`r`n        }`r`n"
            }

            Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
                -Filters @{ AADUser = @("userPrincipalName eq 'john@contoso.com'", "userPrincipalName eq 'jane@contoso.com'") } `
                -Path $Script:OutputPath -WarningAction SilentlyContinue

            Should -Invoke -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -Times 2 -Exactly
            Should -Invoke -ModuleName M365DSCReverse -CommandName Invoke-M365DSCResourceMethod -Times 1 -Exactly -ParameterFilter {
                $Parameters.Filter -eq "userPrincipalName eq 'jane@contoso.com'"
            }
            $content = Get-Content -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') -Raw
            $content | Should -Match "AADUser 'john@contoso.com'"
            $content | Should -Match "AADUser 'jane@contoso.com'"
        }

        It 'writes the configuration even when the validation and the certificate export fail' {
            Mock -ModuleName M365DSCReverse -CommandName Get-M365DSCConfigurationConflict -MockWith { throw 'validation broke' }
            Mock -ModuleName M365DSCReverse -CommandName Test-M365DSCCurrentUserIsAdministrator -MockWith { $true }
            Mock -ModuleName M365DSCReverse -CommandName Get-DscLocalConfigurationManager -MockWith { [PSCustomObject]@{ CertificateID = 'ABCDEF' } }
            Mock -ModuleName M365DSCReverse -CommandName Export-Certificate -MockWith { throw 'certificate export failed' }
            Mock -ModuleName M365DSCReverse -CommandName New-M365DSCLogEntry

            { Start-M365DSCConfigurationExtract -Components @('AADUser') -Credential $Script:Credential `
                    -Validate -Path $Script:OutputPath -WarningAction SilentlyContinue } | Should -Not -Throw

            $content = Get-Content -Path (Join-Path -Path $Script:OutputPath -ChildPath 'M365TenantConfig.ps1') -Raw
            $content | Should -Match "AADUser 'Test'"
            $configurationDataPath = Join-Path -Path $Script:OutputPath -ChildPath 'ConfigurationData.psd1'
            Test-Path -Path $configurationDataPath | Should -BeTrue
            Should -Invoke -ModuleName M365DSCReverse -CommandName Export-Certificate -Times 1 -Exactly
            Get-Content -Path $configurationDataPath -Raw | Should -Not -Match 'CertificateFile'
        }
    }
}
