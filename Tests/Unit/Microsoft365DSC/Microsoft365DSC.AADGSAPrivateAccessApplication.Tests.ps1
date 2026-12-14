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
    -DscResource 'AADGSAPrivateAccessApplication' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope
        BeforeAll {
            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@mydomain.com', $secpasswd)

            Mock -CommandName Start-Sleep -MockWith {
            }

            Mock -CommandName Start-Sleep -ModuleName M365DSCErrorHandler -MockWith {
            }

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
                return @{
                    ResourceUrl = 'https://graph.microsoft.com/'
                }
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Add-M365DSCTelemetryEvent -ModuleName '_Shared' -MockWith {
            }

            # Invoke-M365DSCGraphRequest routes through Invoke-MgxRequest instead of Invoke-MgGraphRequest when
            # Mgx is available, so the calls made through it are mocked directly rather than through
            # Invoke-MgGraphRequest.
            Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                param($Uri)
                if ($Uri -like '*/applicationSegments*')
                {
                    return @{
                        value = @(
                            @{
                                id              = '2b52958c-9d0c-449d-a985-c29d488a6335'
                                destinationHost = 'fileserver.contoso.local'
                                destinationType = 'fqdn'
                                ports           = @('445-445', '3389-3389')
                                protocol        = 'tcp'
                            }
                        )
                    }
                }
                return $null
            }

            Mock -CommandName Invoke-MgGraphRequest -MockWith {
            }

            Mock -CommandName Get-MgBetaApplicationConnectorGroup -MockWith {
                return @{
                    name = 'Private Access ConnectorGroup'
                    id   = 'daf709c2-6072-414f-b08c-bb2a80c631c'
                }
            }

            # Graph rejects $select combined with $filter for onPremisesPublishing on the applications
            # collection, so onPremisesPublishing is resolved through a separate per-item lookup instead.
            Mock -CommandName Get-MgBetaApplication -MockWith {
                param($ApplicationId, $Filter)
                if (-not [System.String]::IsNullOrEmpty($Filter))
                {
                    return @(
                        @{
                            id          = 'bf21f7e9-9d25-4da2-82ab-7fdd85049f83'
                            displayName = 'ContosoPrivateApp'
                        }
                    )
                }
                if ($ApplicationId -eq 'bf21f7e9-9d25-4da2-82ab-7fdd85049f83')
                {
                    return @{
                        id                   = 'bf21f7e9-9d25-4da2-82ab-7fdd85049f83'
                        displayName          = 'ContosoPrivateApp'
                        onPremisesPublishing = @{
                            applicationType           = 'nonwebapp'
                            isAccessibleViaZTNAClient = $true
                            isDnsResolutionEnabled    = $false
                        }
                    }
                }
                return $null
            }

            Mock -CommandName Get-MgBetaOnPremisePublishingProfileConnectorGroup -MockWith {
                return @(
                    @{
                        id   = 'daf709c2-6072-414f-b08c-bb2a80c631c'
                        name = 'Private Access ConnectorGroup'
                    }
                )
            }

            Mock -CommandName Set-MgBetaApplicationConnectorGroupByRef -MockWith {
            }

            Mock -CommandName Invoke-MgBetaInstantiateApplicationTemplate -MockWith {
            }

            Mock -CommandName Remove-MgBetaApplication -MockWith {
            }

            Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                return @()
            }

            Mock -CommandName Write-M365DSCHost -MockWith {
            }

            Mock -CommandName Save-M365DSCPartialExport -MockWith {
            }

            Mock -CommandName Get-M365DSCExportContentForResource -MockWith {
                return "AADGSAPrivateAccessApplication 'ContosoPrivateApp' {}`r`n"
            }

            Mock -CommandName New-M365DSCLogEntry -ModuleName '_Shared' -MockWith {
            }
        }

        Context -Name 'The instance exists and values are already in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    ConnectorGroupName        = 'Private Access ConnectorGroup'
                    IsDnsResolutionEnabled    = $false
                    Segments                  = @(
                        [MSFT_AADGSAPrivateAccessApplicationSegment] @{
                            DestinationHost = 'fileserver.contoso.local'
                            DestinationType = 'fqdn'
                            Ports           = @('445-445', '3389-3389')
                            Protocol        = 'tcp'
                        }
                    )
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should return true from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The instance exists and values are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    ConnectorGroupName        = 'Private Access ConnectorGroup'
                    IsDnsResolutionEnabled    = $false
                    Segments                  = @(
                        [MSFT_AADGSAPrivateAccessApplicationSegment] @{
                            DestinationHost = 'fileserver.contoso.local'
                            DestinationType = 'fqdn'
                            Ports           = @('445-445', '3389-3389')
                            Protocol        = 'tcp,udp'
                        }
                    )
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should return values from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Get().ToHashtable()).DisplayName | Should -Be 'ContosoPrivateApp'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-MgGraphRequest -ParameterFilter {
                    $Method -eq 'PATCH'
                }
            }
        }

        Context -Name 'The instance does not exist' -Fixture {
            BeforeAll {
                Mock -CommandName Get-MgBetaApplication -MockWith {
                }

                Mock -CommandName Invoke-MgBetaInstantiateApplicationTemplate -MockWith {
                    return @{
                        application = @{
                            objectId    = 'new-app-id-1234'
                            displayName = 'ContosoPrivateApp'
                        }
                    }
                }

                Mock -CommandName Get-MgBetaOnPremisePublishingProfileConnectorGroup -MockWith {
                    return @(
                        @{
                            id   = 'daf709c2-6072-414f-b08c-bb2a80c631c'
                            name = 'Private Access ConnectorGroup'
                        }
                    )
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    ConnectorGroupName        = 'Private Access ConnectorGroup'
                    Segments                  = @(
                        [MSFT_AADGSAPrivateAccessApplicationSegment] @{
                            DestinationHost = 'fileserver.contoso.local'
                            DestinationType = 'fqdn'
                            Ports           = @('445-445')
                            Protocol        = 'tcp'
                        }
                    )
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should return Absent from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Absent'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method to create the application' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-MgBetaInstantiateApplicationTemplate
            }

            It 'Should send the x-ms-command-name headers the Application Proxy backend requires to route every write of the create flow' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-MgBetaInstantiateApplicationTemplate -ParameterFilter {
                    $Headers['x-ms-command-name'] -eq 'ApplicationProxy - CreateAadApp'
                }
                Should -Invoke -CommandName Invoke-MgGraphRequest -ParameterFilter {
                    $Method -eq 'PATCH' -and $Headers['x-ms-command-name'] -eq 'ApplicationProxy - UpdateApplicationSettings'
                }
                Should -Invoke -CommandName Get-MgBetaOnPremisePublishingProfileConnectorGroup -ParameterFilter {
                    $Headers['x-ms-command-name'] -eq 'ApplicationProxy - GetConnectorGroups'
                }
                Should -Invoke -CommandName Set-MgBetaApplicationConnectorGroupByRef -ParameterFilter {
                    $Headers['x-ms-command-name'] -eq 'ApplicationProxy - AssignGroupToApp'
                }
            }

            It 'Should send the x-ms-command-name header the Application Proxy backend requires for segment creation' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-MgGraphRequest -ParameterFilter {
                    $Method -eq 'POST' -and
                    $Headers['x-ms-command-name'] -eq 'ApplicationProxy - PostApplicationSegment'
                }
            }
        }

        Context -Name 'The application is not yet queryable right after creation' -Fixture {
            BeforeAll {
                Mock -CommandName Get-MgBetaApplication -MockWith {
                }

                Mock -CommandName Invoke-MgBetaInstantiateApplicationTemplate -MockWith {
                    return @{
                        application = @{
                            objectId    = 'new-app-id-9999'
                            displayName = 'ContosoPrivateApp'
                        }
                    }
                }

                Mock -CommandName Invoke-MgGraphRequest -MockWith {
                    param($Method, $Uri)
                    if ($Method -eq 'GET')
                    {
                        # The prime GET for a just-created application is a best-effort warm-up read.
                        # Invoke-MgGraphRequest throws for a non-success status even under
                        # -ErrorAction SilentlyContinue, so this must not surface as a Set() failure.
                        throw 'Response status code does not indicate success: NotFound (Not Found).'
                    }
                    return $null
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should not throw when the prime GET for onPremisesPublishing returns NotFound' {
                { (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set() } | Should -Not -Throw
            }
        }

        Context -Name 'A previously created application has not finished configuring onPremisesPublishing yet' -Fixture {
            BeforeAll {
                # Mirrors an application this resource already instantiated but whose onPremisesPublishing
                # PATCH has not completed yet (for example interrupted mid-Set on an earlier run). Get() must
                # still recognize it as this resource's instance, or every subsequent run creates another
                # duplicate application instead of resuming configuration of the existing one.
                Mock -CommandName Get-MgBetaApplication -MockWith {
                    param($ApplicationId, $Filter)
                    if (-not [System.String]::IsNullOrEmpty($Filter))
                    {
                        return @(
                            @{
                                id          = 'partially-configured-app-id'
                                displayName = 'ContosoPrivateApp'
                            }
                        )
                    }
                    if ($ApplicationId -eq 'partially-configured-app-id')
                    {
                        return @{
                            id                   = 'partially-configured-app-id'
                            displayName          = 'ContosoPrivateApp'
                            onPremisesPublishing = $null
                        }
                    }
                    return $null
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should return Present from the Get method instead of Absent' {
                ((New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should not call Invoke-MgBetaInstantiateApplicationTemplate when calling Set' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-MgBetaInstantiateApplicationTemplate -Times 0
            }
        }

        Context -Name 'The onPremisesPublishing sub-resource is not immediately available after creation' -Fixture {
            BeforeAll {
                $script:onPremPatchAttempts = 0
                Mock -CommandName Get-MgBetaApplication -MockWith {
                }

                Mock -CommandName Invoke-MgBetaInstantiateApplicationTemplate -MockWith {
                    return @{
                        application = @{
                            objectId    = 'new-app-id-1234'
                            displayName = 'ContosoPrivateApp'
                        }
                    }
                }

                Mock -CommandName Invoke-MgGraphRequest -MockWith {
                    param($Method, $Uri)
                    if ($Method -eq 'PATCH' -and $Uri -like '*/onPremisesPublishing')
                    {
                        $script:onPremPatchAttempts++
                        if ($script:onPremPatchAttempts -lt 3)
                        {
                            throw 'Response status code does not indicate success: InternalServerError (Internal Server Error).'
                        }
                    }
                    return $null
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should retry the onPremisesPublishing PATCH until it succeeds' {
                { (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set() } | Should -Not -Throw
                $script:onPremPatchAttempts | Should -Be 3
                Should -Invoke -CommandName Start-Sleep -ModuleName M365DSCErrorHandler -Times 2
            }
        }

        Context -Name 'The segmentsConfiguration sub-resource is not immediately available right after creation' -Fixture {
            BeforeAll {
                $script:addSegmentAttempts = 0
                Mock -CommandName Get-MgBetaApplication -MockWith {
                }

                Mock -CommandName Invoke-MgBetaInstantiateApplicationTemplate -MockWith {
                    return @{
                        application = @{
                            objectId    = 'new-app-id-5678'
                            displayName = 'ContosoPrivateApp'
                        }
                    }
                }

                Mock -CommandName Invoke-MgGraphRequest -MockWith {
                    param($Method)
                    if ($Method -eq 'POST')
                    {
                        $script:addSegmentAttempts++
                        if ($script:addSegmentAttempts -lt 3)
                        {
                            throw 'Response status code does not indicate success: BadRequest (Bad Request).'
                        }
                    }
                    return $null
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    Segments                  = @(
                        [MSFT_AADGSAPrivateAccessApplicationSegment] @{
                            DestinationHost = 'fileserver.contoso.local'
                            DestinationType = 'fqdn'
                            Ports           = @('3389-3389')
                            Protocol        = 'tcp'
                        }
                    )
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should retry adding the segment until the segmentsConfiguration sub-resource is ready' {
                { (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set() } | Should -Not -Throw
                $script:addSegmentAttempts | Should -Be 3
                Should -Invoke -CommandName Invoke-MgGraphRequest -ParameterFilter { $Method -eq 'POST' } -Times 3
            }
        }

        Context -Name 'The segment destination host and port are already registered on another application' -Fixture {
            BeforeAll {
                $script:addSegmentAttempts = 0
                Mock -CommandName Get-MgBetaApplication -MockWith {
                }

                Mock -CommandName Invoke-MgBetaInstantiateApplicationTemplate -MockWith {
                    return @{
                        application = @{
                            objectId    = 'new-app-id-conflict'
                            displayName = 'ContosoPrivateApp'
                        }
                    }
                }

                Mock -CommandName Invoke-MgGraphRequest -MockWith {
                    param($Method)
                    if ($Method -eq 'POST')
                    {
                        $script:addSegmentAttempts++
                        $exception = [System.Exception]::new('Response status code does not indicate success: BadRequest (Bad Request).')
                        $errorRecord = [System.Management.Automation.ErrorRecord]::new($exception, 'SegmentConflict', [System.Management.Automation.ErrorCategory]::InvalidOperation, $null)
                        $errorRecord.ErrorDetails = [System.Management.Automation.ErrorDetails]::new(
                            '{"error":{"code":"Request_BadRequest","message":"IP address and port overlaps with existing segment on application. conflictingApplication={ \"appId\": \"7f901b40-e081-49d2-890e-104fe1160657\" }"}}')
                        throw $errorRecord
                    }
                    return $null
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    Segments                  = @(
                        [MSFT_AADGSAPrivateAccessApplicationSegment] @{
                            DestinationHost = '192.168.0.110'
                            DestinationType = 'ipAddress'
                            Ports           = @('3389-3389')
                            Protocol        = 'tcp'
                        }
                    )
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should fail fast with the conflicting application detail instead of retrying a deterministic conflict' {
                { (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set() } |
                    Should -Throw -ExpectedMessage '*already registered on another application*conflictingApplication*'
                $script:addSegmentAttempts | Should -Be 1
            }
        }

        Context -Name 'The instance exists but should be absent' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'ContosoPrivateApp'
                    Ensure      = 'Absent'
                    Credential  = $Credential
                }
            }

            It 'Should return Present from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Get().ToHashtable()).Ensure | Should -Be 'Present'
            }

            It 'Should return false from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Test() | Should -Be $false
            }

            It 'Should call the Set method to delete the application' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Remove-MgBetaApplication
            }

            It 'Should remove existing segments individually before removing the application, so their destination host and port are not permanently reserved' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Set()
                Should -Invoke -CommandName Invoke-MgGraphRequest -ParameterFilter {
                    $Method -eq 'DELETE' -and
                    $Uri -like '*/applicationSegments/2b52958c-9d0c-449d-a985-c29d488a6335' -and
                    $Headers['x-ms-command-name'] -eq 'ApplicationProxy - DeleteApplicationSegment'
                }
            }
        }

        Context -Name 'The current segment destinationType is returned as the Graph wire value ip' -Fixture {
            BeforeAll {
                Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                    param($Uri)
                    if ($Uri -like '*/applicationSegments*')
                    {
                        return @{
                            value = @(
                                @{
                                    id              = '2b52958c-9d0c-449d-a985-c29d488a6335'
                                    destinationHost = '10.0.0.5'
                                    destinationType = 'ip'
                                    ports           = @('443-443')
                                    protocol        = 'tcp'
                                }
                            )
                        }
                    }
                    return $null
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    ConnectorGroupName        = 'Private Access ConnectorGroup'
                    IsDnsResolutionEnabled    = $false
                    Segments                  = @(
                        [MSFT_AADGSAPrivateAccessApplicationSegment] @{
                            DestinationHost = '10.0.0.5'
                            DestinationType = 'ipAddress'
                            Ports           = @('443-443')
                            Protocol        = 'tcp'
                        }
                    )
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should translate the wire value ip to the schema value ipAddress in the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Get().ToHashtable()).Segments[0].DestinationType | Should -Be 'ipAddress'
            }

            It 'Should return true from the Test method since ipAddress and ip represent the same value' {
                (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Test() | Should -Be $true
            }
        }

        Context -Name 'The application has no connector group or segments assigned' -Fixture {
            BeforeAll {
                Mock -CommandName Invoke-M365DSCGraphRequest -MockWith {
                    param($Uri)
                    if ($Uri -like '*/applicationSegments*')
                    {
                        throw 'Response status code does not indicate success: NotFound (Not Found).'
                    }
                    return $null
                }

                Mock -CommandName Get-MgBetaApplicationConnectorGroup -MockWith {
                    throw 'Response status code does not indicate success: NotFound (Not Found).'
                }

                $testParams = @{
                    DisplayName               = 'ContosoPrivateApp'
                    ApplicationType           = 'nonwebapp'
                    IsAccessibleViaZTNAClient = $true
                    IsDnsResolutionEnabled    = $false
                    Ensure                    = 'Present'
                    Credential                = $Credential
                }
            }

            It 'Should not throw and return an empty ConnectorGroupName and Segments from the Get method' {
                $result = (New-M365DSCResourceInstance -ResourceName 'AADGSAPrivateAccessApplication' -Property $testParams).Get().ToHashtable()
                $result.Ensure | Should -Be 'Present'
                $result.ConnectorGroupName | Should -BeNullOrEmpty
                $result.Segments | Should -BeNullOrEmpty
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"

                # applicationTemplateId matches every custom (non-gallery) application in the tenant, so the list
                # also includes a non-Private-Access application to verify it is filtered out of the export.
                Mock -CommandName Get-MgBetaApplication -MockWith {
                    return @(
                        @{
                            id          = 'bf21f7e9-9d25-4da2-82ab-7fdd85049f83'
                            displayName = 'ContosoPrivateApp'
                        }
                        @{
                            id          = '11111111-1111-1111-1111-111111111111'
                            displayName = 'ContosoSamlApp'
                        }
                    )
                }

                Mock -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                    param($Requests)
                    $responses = @()
                    foreach ($request in $Requests)
                    {
                        if ($request.id -eq 'bf21f7e9-9d25-4da2-82ab-7fdd85049f83')
                        {
                            $responses += @{
                                id     = $request.id
                                status = 200
                                body   = @{
                                    onPremisesPublishing = @{
                                        applicationType           = 'nonwebapp'
                                        isAccessibleViaZTNAClient = $true
                                        isDnsResolutionEnabled    = $false
                                    }
                                }
                            }
                        }
                        elseif ($request.id -eq '11111111-1111-1111-1111-111111111111')
                        {
                            # A normal (non-Private-Access) application returns 404 for onPremisesPublishing.
                            $responses += @{
                                id     = $request.id
                                status = 404
                                body   = $null
                            }
                        }
                        elseif ($request.id -eq 'bf21f7e9-9d25-4da2-82ab-7fdd85049f83|connectorGroup')
                        {
                            $responses += @{
                                id     = $request.id
                                status = 200
                                body   = @{ name = 'Private Access ConnectorGroup' }
                            }
                        }
                        elseif ($request.id -eq 'bf21f7e9-9d25-4da2-82ab-7fdd85049f83|segments')
                        {
                            $responses += @{
                                id     = $request.id
                                status = 200
                                body   = @{
                                    value = @(
                                        @{
                                            id              = 'e0cf2cb9-29cf-4e3e-b73f-0f521b2a095c'
                                            destinationHost = 'fileserver.contoso.local'
                                            destinationType = 'fqdn'
                                            ports           = @('445-445')
                                            protocol        = 'tcp'
                                        }
                                    )
                                }
                            }
                        }
                    }
                    return $responses
                }

                $testParams = @{
                    Credential = $Credential
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'AADGSAPrivateAccessApplication' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
            }

            It 'Should only export the Private Access application, not the non-Private-Access one sharing the template id' {
                Invoke-M365DSCResourceMethod -ResourceName 'AADGSAPrivateAccessApplication' -MethodName 'Export' -Parameters $testParams | Out-Null
                Should -Invoke -CommandName Get-M365DSCExportContentForResource -Exactly 1
            }
        }
    }
}
