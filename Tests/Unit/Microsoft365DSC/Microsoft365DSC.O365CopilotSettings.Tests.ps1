[CmdletBinding()]
param(
)
$M365DSCTestFolder = Join-Path -Path $PSScriptRoot `
    -ChildPath '..\..\Unit' `
    -Resolve
$CmdletModule = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Microsoft365.psm1' `
        -Resolve)
$GenericStubPath = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Generic.psm1' `
        -Resolve)
Import-Module -Name (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\UnitTestHelper.psm1' `
        -Resolve)

$Global:DscHelper = New-M365DscUnitTestHelper -StubModule $CmdletModule `
    -DscResource 'O365CopilotSettings' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {

            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
            }

            Mock -CommandName Get-PSSession -MockWith {
            }

            Mock -CommandName Remove-PSSession -MockWith {
            }

            Mock -CommandName Update-MgBetaCopilotAdminPolicySetting -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                foreach ($request in $Requests)
                {
                    @{
                        id     = $request.id
                        status = 200
                        body   = @{
                            id    = $request.url.Split('/')[-1]
                            value = '1'
                        }
                    }
                }
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Update-M365DSCExportAuthenticationResults -MockWith {
                return @{}
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "O365CopilotSettings 'TestInstance' {}`r`n"
            }

            $Script:exportedInstance = $null
            $Script:exportedInstances = $null
            $Script:ExportMode = $false
        }

        # Test contexts
        Context -Name 'The settings are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance   = 'Yes'
                    AllowWebSearch     = '1'
                    CopilotChatPinning = '1'
                    Credential         = $Credential
                }
            }

            It 'Should return every setting from the Get method with a single batch request' {
                $result = (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Get().ToHashtable()
                $result.IsSingleInstance | Should -Be 'Yes'
                $result.AllowWebSearch | Should -Be '1'
                $result.PowerPointDesigner | Should -Be '1'
                Should -Invoke -CommandName 'Invoke-M365DSCGraphBatchRequest' -Exactly 1 -ParameterFilter {
                    $Requests.Count -eq 19 -and
                    $Requests.url -ccontains '/copilot/admin/policySettings/microsoft.copilot.copilotchatpinning'
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The settings are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance = 'Yes'
                    AllowFeedback    = '0' # Updated property
                    AllowWebSearch   = '2' # Updated property
                    Frontier         = '1'
                    Credential       = $Credential
                }
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should update every configured setting from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Set()
                Should -Invoke -CommandName 'Update-MgBetaCopilotAdminPolicySetting' -Exactly 3
                Should -Invoke -CommandName 'Update-MgBetaCopilotAdminPolicySetting' -Exactly 1 -ParameterFilter {
                    $CopilotPolicySettingId -ceq 'microsoft.copilot.allowwebsearch' -and
                    $BodyParameter.Count -eq 1 -and
                    $BodyParameter.value -eq '2'
                }
            }

            It 'Should update the remaining settings when one update fails' {
                Mock -CommandName Update-MgBetaCopilotAdminPolicySetting -ParameterFilter { $CopilotPolicySettingId -eq 'microsoft.copilot.allowfeedback' } -MockWith {
                    throw 'The setting is scoped to a group-level policy.'
                }

                { (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Set() } | Should -Throw -ExpectedMessage '*AllowFeedback: The setting is scoped to a group-level policy.*'
                Should -Invoke -CommandName 'Update-MgBetaCopilotAdminPolicySetting' -Exactly 1 -ParameterFilter {
                    $CopilotPolicySettingId -eq 'microsoft.copilot.allowwebsearch'
                }
            }
        }

        Context -Name 'The service does not return every setting' -Fixture {
            BeforeAll {
                $testParams = @{
                    IsSingleInstance = 'Yes'
                    AllowWebSearch   = '1'
                    Frontier         = '1'
                    Credential       = $Credential
                }

                $Script:failedStatus = 422
                Mock -CommandName Write-Warning -MockWith {
                }
                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    foreach ($request in $Requests)
                    {
                        $response = @{
                            id     = $request.id
                            status = 200
                            body   = @{
                                value = '1'
                            }
                        }
                        if ($request.id -eq 'Frontier')
                        {
                            $response.status = $Script:failedStatus
                            $response.body = @{
                                error = @{
                                    message = 'The service message.'
                                }
                            }
                        }
                        $response
                    }
                }
            }

            It 'Should warn about a setting in a group-level policy and return the other settings' {
                $Script:failedStatus = 422
                $result = (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Get().ToHashtable()
                $result.AllowWebSearch | Should -Be '1'
                $result.ContainsKey('Frontier') | Should -Be $false
                Should -Invoke -CommandName 'Write-Warning' -Exactly 1 -ParameterFilter { $Message -like "*'Frontier'*The service message.*" }
            }

            It 'Should throw from the Get method for any other error' {
                $Script:failedStatus = 403
                { (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Get() } | Should -Throw -ExpectedMessage "*'Frontier' failed with status '403'. The service message.*"
            }

            It 'Should throw from the Get method when the batch request returns nothing' {
                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                }
                { (New-M365DSCResourceInstance -ResourceName 'O365CopilotSettings' -Property $testParams).Get() } | Should -Throw -ExpectedMessage "*'AllowConnectedOfficeExperiences' failed*"
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }
            }

            It 'Should reverse engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'O365CopilotSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                Should -Invoke -CommandName 'Get-M365DSCExportContentForResource' -Exactly 1 -ParameterFilter {
                    $Results.IsSingleInstance -eq 'Yes' -and
                    $Results.AllowWebSearch -eq '1' -and
                    $Results.PowerPointDesigner -eq '1'
                }
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
