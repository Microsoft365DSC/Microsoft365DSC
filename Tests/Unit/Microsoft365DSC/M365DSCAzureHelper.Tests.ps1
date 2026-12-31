BeforeAll {
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCDllLoader.psm1" -Force -Global
    Initialize-M365DSCDllLoader
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Microsoft365DSC.psd1" -Global

    if (-not (Test-Path -Path 'Function:\Get-MSCloudLoginConnectionProfile'))
    {
        Import-Module -Name "$PSScriptRoot/../Stubs/Generic.psm1" -Function 'Get-MSCloudLoginConnectionProfile' -Global -WarningAction SilentlyContinue
    }
    if (-not (Test-Path -Path 'Function:\Invoke-AzRestMethod'))
    {
        Import-Module -Name "$PSScriptRoot/../Stubs/Microsoft365.psm1" -Function 'Invoke-AzRestMethod' -Global -WarningAction SilentlyContinue
    }
}

Describe 'Azure Billing helpers' {
    BeforeAll {
        Mock -ModuleName M365DSCAzureHelper -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
            return @{ ManagementUrl = 'https://management.azure.com/' }
        }
    }

    Context 'When the request succeeds' {
        BeforeAll {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"name":"account1"}]}' }
            }
        }

        It 'Should return the parsed response' {
            (Get-M365DSCAzureBillingAccount).value[0].name | Should -Be 'account1'
        }

        It 'Should list billing accounts with the includeAll query parameter' {
            $null = Get-M365DSCAzureBillingAccount

            Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                $Method -eq 'GET' -and $Uri -eq 'https://management.azure.com/providers/Microsoft.Billing/billingAccounts?api-version=2024-04-01&includeAll=true'
            }
        }

        It 'Should list all role definitions when no role definition id is given' {
            $null = Get-M365DSCAzureBillingAccountsRoleDefinition -BillingAccountId 'account1'

            Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                $Uri -eq "https://management.azure.com/providers/Microsoft.Billing/billingAccounts/account1/billingRoleDefinitions?api-version=2024-04-01"
            }
        }

        It 'Should get a single role definition when a role definition id is given' {
            $null = Get-M365DSCAzureBillingAccountsRoleDefinition -BillingAccountId 'account1' -RoleDefinitionId 'role1'

            Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                $Uri -eq "https://management.azure.com/providers/Microsoft.Billing/billingAccounts/account1/billingRoleDefinitions/role1?api-version=2024-04-01"
            }
        }

        It 'Should send the body as JSON' {
            $null = New-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId 'account1' -Body @{ principalId = 'principal1' }

            Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                $Method -eq 'POST' -and ($Payload | ConvertFrom-Json).principalId -eq 'principal1'
            }
        }
    }

    Context 'When the response has no content' {
        BeforeAll {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{ StatusCode = 204; Content = '' }
            }
        }

        It 'Shouldn''t return anything' {
            Remove-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId 'account1' -AssignmentId 'assignment1' |
                Should -BeNullOrEmpty
        }
    }

    Context 'When the response is an HTTP error with an Azure error body' {
        BeforeAll {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{
                    StatusCode = 403
                    Content    = '{"error":{"code":"AuthorizationFailed","message":"No access to the billing account."}}'
                }
            }
        }

        It 'Should throw with the status code and the error message' {
            { Get-M365DSCAzureBillingAccountsAssociatedTenant -BillingAccountId 'account1' } |
                Should -Throw -ExpectedMessage '*(403 Forbidden): AuthorizationFailed No access to the billing account.'
        }

        It 'Should throw an error that is classified as an access error' {
            $errorRecord = $null
            try
            {
                Get-M365DSCAzureBillingAccountsAssociatedTenant -BillingAccountId 'account1'
            }
            catch
            {
                $errorRecord = $_
            }

            Test-M365DSCAccessError -ErrorRecord $errorRecord | Should -BeTrue
            Test-M365DSCTransientError -ErrorRecord $errorRecord | Should -BeFalse
        }
    }

    Context 'When the response is an HTTP error with a plain text body' {
        BeforeAll {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{ StatusCode = 502; Content = 'Bad Gateway' }
            }
        }

        It 'Should throw with the raw content' {
            { Get-M365DSCAzureBillingAccount } | Should -Throw -ExpectedMessage '*(502 BadGateway): Bad Gateway'
        }

        It 'Should keep the bare status code when it has no known name' {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{ StatusCode = 499; Content = 'Unknown' }
            }

            { Get-M365DSCAzureBillingAccount } | Should -Throw -ExpectedMessage '*(499): Unknown'
        }
    }
}

Describe 'Azure Policy helpers' {
    Context 'When the subscription inherits objects from a management group' {
        BeforeAll {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                switch -Wildcard ($Path)
                {
                    '/providers/Microsoft.Management/managementGroups[?]*'
                    {
                        return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"id":"/providers/Microsoft.Management/managementGroups/mg1"}]}' }
                    }
                    '/subscriptions[?]*'
                    {
                        return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"id":"/subscriptions/sub1"}]}' }
                    }
                    default
                    {
                        return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"id":"/subscriptions/sub1/providers/Microsoft.Authorization/policyDefinitions/own","properties":{"metadata":{"reviewedOn":"2026-01-01T00:00:00.000Z"}}},{"id":"/providers/Microsoft.Management/managementGroups/mg1/providers/Microsoft.Authorization/policyDefinitions/inherited"}]}' }
                    }
                }
            }
        }

        It 'Should return each object once at the scope that it was created in' {
            $result = @(Get-M365DSCAzurePolicyObject -Type 'policyDefinitions' -ApiVersion '2023-04-01')
            $result.id | Should -Be @(
                '/providers/Microsoft.Management/managementGroups/mg1/providers/Microsoft.Authorization/policyDefinitions/inherited',
                '/subscriptions/sub1/providers/Microsoft.Authorization/policyDefinitions/own'
            )
            $result[1].properties.metadata.reviewedOn | Should -Be '2026-01-01T00:00:00.000Z'

            Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
                $Path -eq "/subscriptions/sub1/providers/Microsoft.Authorization/policyDefinitions?api-version=2023-04-01&`$filter=policyType eq 'Custom'"
            }
        }
    }

    Context 'When the account has no access to the management groups' {
        BeforeAll {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"id":"/subscriptions/sub1"}]}' }
            }
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -ParameterFilter { $Path -like '*managementGroups*' } -MockWith {
                return [PSCustomObject]@{ StatusCode = 403; Content = '{"error":{"code":"AuthorizationFailed","message":"No access."}}' }
            }
        }

        It 'Should read the subscriptions and write a warning' {
            $null = Get-M365DSCAzurePolicyObject -Type 'policyDefinitions' -ApiVersion '2023-04-01' -WarningVariable warnings -WarningAction SilentlyContinue
            "$warnings" | Should -Match 'no access to the Azure scope {/providers/Microsoft.Management/managementGroups}'
            Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter { $Path -like '/subscriptions/sub1/*' }
        }
    }

    Context 'When a policy object references another one' {
        BeforeAll {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[]}' }
            }
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -ParameterFilter { $Path -like '/providers/*' } -MockWith {
                return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"id":"/providers/Microsoft.Authorization/policyDefinitions/id1","properties":{"displayName":"Unique"}},{"id":"/providers/Microsoft.Authorization/policyDefinitions/id2","properties":{"displayName":"Twice"}},{"id":"/providers/Microsoft.Authorization/policyDefinitions/id3","properties":{"displayName":"Twice"}}]}' }
            }
            $prefix = '/providers/Microsoft.Authorization/policyDefinitions'
            $parameters = @{ Type = 'policyDefinitions'; ScopeId = '/subscriptions/sub1/resourceGroups/group1'; Cache = @{} }
        }

        It 'Should return the display name when it is unique and the id otherwise' {
            Get-M365DSCAzurePolicyName -Id "$prefix/id1" @parameters | Should -Be 'Unique'
            Get-M365DSCAzurePolicyName -Id "$prefix/id2" @parameters | Should -Be "$prefix/id2"
            Get-M365DSCAzurePolicyName -Id "$prefix/unknown" @parameters | Should -Be "$prefix/unknown"
        }

        It 'Should return the id of a deleted object without the unique check' {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -ParameterFilter { $Path -like '*/deleted[?]*' } -MockWith {
                return [PSCustomObject]@{ StatusCode = 404; Content = '{"error":{"code":"PolicyDefinitionNotFound"}}' }
            }

            Get-M365DSCAzurePolicyName -Id "$prefix/deleted" @parameters -SkipUniqueCheck | Should -Be "$prefix/deleted"
        }

        It 'Should use the list when the account has no access to the object' {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -ParameterFilter { $Path -like '*/id1[?]*' } -MockWith {
                return [PSCustomObject]@{ StatusCode = 403; Content = '{"error":{"code":"AuthorizationFailed"}}' }
            }

            Get-M365DSCAzurePolicyName -Id "$prefix/id1" @parameters -SkipUniqueCheck | Should -Be 'Unique'
        }

        It 'Should not return an assignment of another resource group' {
            Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
                return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"id":"/subscriptions/sub1/resourceGroups/group1/providers/Microsoft.Authorization/policyAssignments/a1","properties":{"displayName":"Same"}},{"id":"/subscriptions/sub1/resourceGroups/group2/providers/Microsoft.Authorization/policyAssignments/a2","properties":{"displayName":"Same"}}]}' }
            }

            Get-M365DSCAzurePolicyId -Reference 'Same' -Type 'policyAssignments' -ScopeId $parameters.ScopeId -Cache @{} |
                Should -Be '/subscriptions/sub1/resourceGroups/group1/providers/Microsoft.Authorization/policyAssignments/a1'
        }

        It 'Should return the id of a display name and read the list once' {
            $parameters.Cache = @{}
            Get-M365DSCAzurePolicyId -Reference 'unique' @parameters | Should -Be "$prefix/id1"
            Get-M365DSCAzurePolicyId -Reference "$prefix/id3" @parameters | Should -Be "$prefix/id3"
            { Get-M365DSCAzurePolicyId -Reference 'Unknown' @parameters } | Should -Throw -ExpectedMessage '*Could not find*{Unknown}*'
            { Get-M365DSCAzurePolicyId -Reference 'Twice' @parameters } | Should -Throw -ExpectedMessage '*policyDefinitions/id*policyDefinitions/id*'
            Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 2
        }
    }

    Context 'When the JSON of a policy object is compared' {
        BeforeAll {
            $policyRule = ConvertFrom-Json '{"if":{"field":"location","equals":"westeurope"},"then":{"effect":"audit"}}'
        }

        It 'Should return the desired JSON when only the format, the order and the case are different' {
            $desiredJson = '{ "then": { "effect": "Audit" }, "if": { "equals": "westeurope", "field": "location" } }'
            ConvertTo-M365DSCAzurePolicyJson -InputObject $policyRule -DesiredJson $desiredJson | Should -BeExactly $desiredJson
        }

        It 'Should return the current JSON when the content is different' {
            ConvertTo-M365DSCAzurePolicyJson -InputObject $policyRule -DesiredJson '{"then":{"effect":"deny"}}' |
                Should -BeExactly '{"if":{"field":"location","equals":"westeurope"},"then":{"effect":"audit"}}'
        }

        It 'Should treat the same date in another format as equal' {
            $metadata = ConvertFrom-Json '{"reviewedOn":"2027-01-01T00:00:00Z"}' -DateKind String
            $desiredJson = '{"reviewedOn":"2027-01-01T00:00:00.000Z"}'
            ConvertTo-M365DSCAzurePolicyJson -InputObject $metadata -DesiredJson $desiredJson | Should -BeExactly $desiredJson
        }

        It 'Should ignore excluded values on both sides' {
            $metadata = ConvertFrom-Json '{"category":"Storage","createdBy":"user1"}'
            $desiredJson = '{ "category": "Storage", "createdBy": "user2" }'
            ConvertTo-M365DSCAzurePolicyJson -InputObject $metadata -DesiredJson $desiredJson -ExcludeProperty 'createdBy' | Should -BeExactly $desiredJson
        }

        It 'Should return the desired JSON when both are empty' {
            ConvertTo-M365DSCAzurePolicyJson -InputObject $null -DesiredJson '{}' | Should -BeExactly '{}'
        }
    }
}

Describe 'Azure subscription helpers' {
    BeforeAll {
        Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith {
            switch -Wildcard ($Path)
            {
                '/subscriptions[?]*'
                {
                    return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"id":"/subscriptions/sub1"},{"id":"/subscriptions/sub2"}]}' }
                }
                '/subscriptions/sub1/*'
                {
                    return [PSCustomObject]@{ StatusCode = 403; Content = '{"error":{"code":"AuthorizationFailed","message":"No access."}}' }
                }
                '/subscriptions/sub2/*'
                {
                    return [PSCustomObject]@{ StatusCode = 200; Content = '{"value":[{"name":"default"}]}' }
                }
            }
        }
    }

    It 'Should return the objects of the readable subscriptions and write a warning for the others' {
        $result = @(Get-M365DSCAzureSubscriptionObject -Type 'Microsoft.Security/securityContacts' -ApiVersion '2023-12-01-preview' -WarningVariable warnings -WarningAction SilentlyContinue)
        $result.name | Should -Be 'default'
        "$warnings" | Should -Match 'no access to the Azure scope {/subscriptions/sub1}'
        Should -Invoke -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -Exactly 1 -ParameterFilter {
            $Path -eq '/subscriptions/sub2/providers/Microsoft.Security/securityContacts?api-version=2023-12-01-preview'
        }
    }
}
