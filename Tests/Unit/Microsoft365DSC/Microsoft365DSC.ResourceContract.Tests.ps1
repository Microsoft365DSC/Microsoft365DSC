<#
    Checks every resource against the standard behavior of Get(), Set() and Export().

    The expected values come from the DSC properties of the class.
    ResourceContract.psd1 describes how the service object of a resource differs from its properties.
    ResourceContract.Gaps.psd1 lists the checks that a resource does not pass yet.
#>
param
(
    [Parameter()]
    [System.String[]]
    $ResourceName = @('*')
)

BeforeDiscovery {
    $repositoryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../' -Resolve
    $definitions = Import-PowerShellDataFile -Path (Join-Path -Path $PSScriptRoot -ChildPath 'ResourceContract.psd1')
    $gaps = Import-PowerShellDataFile -Path (Join-Path -Path $PSScriptRoot -ChildPath 'ResourceContract.Gaps.psd1')
    $resourceFolders = Get-ChildItem -Path (Join-Path -Path $repositoryRoot -ChildPath 'Modules/Microsoft365DSC/DscResources') -Filter 'MSFT_*' -Directory

    $contractCases = @()
    foreach ($resourceFolder in $resourceFolders)
    {
        $name = $resourceFolder.Name -replace '^MSFT_'
        if (@($ResourceName | Where-Object -FilterScript { $name -like $_ }).Count -eq 0)
        {
            continue
        }

        $definition = @{}
        if ($definitions.ContainsKey($name))
        {
            $definition = $definitions[$name]
        }

        $gap = @{}
        if ($gaps.ContainsKey($name))
        {
            $gap = $gaps[$name]
        }

        $contractCases += @{
            Name       = $name
            Path       = Join-Path -Path $resourceFolder.FullName -ChildPath "$($resourceFolder.Name).psm1"
            Definition = $definition
            Gap        = $gap
        }
    }
}

BeforeAll {
    $repositoryRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../' -Resolve
    $stubPath = Join-Path -Path $repositoryRoot -ChildPath 'Tests/Unit/Stubs'
    $Global:IsTestEnvironment = $true
    Import-Module -Name (Join-Path -Path $repositoryRoot -ChildPath 'Modules/Microsoft365DSC/Microsoft365DSC.psd1') -Global
    Import-Module -Name (Join-Path -Path $stubPath -ChildPath 'Microsoft365.psm1') -Global -WarningAction SilentlyContinue
    Import-Module -Name (Join-Path -Path $stubPath -ChildPath 'Generic.psm1') -Global -WarningAction SilentlyContinue
    $stubCommands = (Get-Module -Name Microsoft365).ExportedFunctions
    $connection = @{
        TenantId              = 'contoso.onmicrosoft.com'
        ApplicationId         = 'ContractApplication'
        CertificateThumbprint = 'ContractThumbprint'
    }
    $unmanagedProperties = @(
        'Credential', 'ApplicationId', 'ApplicationSecret', 'TenantId', 'CertificateThumbprint', 'CertificatePath',
        'CertificatePassword', 'ManagedIdentity', 'AccessTokens', 'Ensure', 'Filter'
    )
    $restCommands = @(
        'Invoke-M365DSCGraphRequest', 'Invoke-MgGraphRequest', 'Invoke-AzRestMethod', 'Invoke-WebRequest', 'Invoke-RestMethod',
        'Invoke-PnPSPRestMethod', 'Invoke-M365DSCRestRequest'
    )

    # The resources and the base class use these commands of the module to read from the service
    $cachedReadCommands = @('Get-M365DSCExportCachedConfigurationPolicies', 'Get-M365DSCExportCachedCollection')

    function Get-ContractValue
    {
        param
        (
            [System.Reflection.PropertyInfo]
            $Property,

            [System.Type]
            $ParameterType
        )

        $type = [System.Nullable]::GetUnderlyingType($Property.PropertyType)
        if ($null -eq $type)
        {
            $type = $Property.PropertyType
        }
        $validateSet = $Property.GetCustomAttributes([System.Management.Automation.ValidateSetAttribute], $true)
        $validateRange = $Property.GetCustomAttributes([System.Management.Automation.ValidateRangeAttribute], $true)

        if ($validateSet.Count -gt 0)
        {
            return $validateSet[0].ValidValues[0]
        }
        if ($type -in @([System.String], [System.String[]]))
        {
            switch ($ParameterType)
            {
                { $_ -in @([System.Guid], [System.Guid[]]) } { return '7c1d2f7e-0000-4000-8000-000000000007' }
                ([System.TimeSpan]) { return '07:00:00' }
                ([System.DateTime]) { return '2030-07-07T07:07:07' }
                ([System.Globalization.CultureInfo]) { return 'de-DE' }
                { $_ -in @([System.Int32], [System.UInt32], [System.Int64]) } { return '7' }
                { $_ -in @([System.Boolean]) } { return 'True' }
            }
            return "Contract$($Property.Name)"
        }
        if ($type -eq [System.Boolean])
        {
            return $true
        }
        if ($validateRange.Count -gt 0)
        {
            return $validateRange[0].MinRange
        }
        if ($type.IsPrimitive)
        {
            return 7
        }
    }

    function Get-ContractLeaf
    {
        param
        (
            [System.Object]
            $Node,

            [System.String]
            $Name,

            [System.Int32]
            $Depth = 0
        )

        if ($null -eq $Node -or $Depth -gt 8)
        {
            return
        }
        if ($Node -is [System.Management.Automation.SwitchParameter])
        {
            $Node = $Node.IsPresent
        }
        if ($Node -is [System.String] -and $Node -match '^\s*[\[{]')
        {
            try
            {
                $Node = ConvertFrom-Json -InputObject $Node -AsHashtable
            }
            catch
            {
                Write-Verbose -Message 'The text is not JSON'
            }
        }

        if ($Node -is [System.Collections.IDictionary])
        {
            foreach ($key in @($Node.Keys))
            {
                Get-ContractLeaf -Node $Node[$key] -Name $key -Depth ($Depth + 1)
            }
        }
        elseif ($Node -is [System.Collections.IEnumerable] -and $Node -isnot [System.String])
        {
            foreach ($item in $Node)
            {
                Get-ContractLeaf -Node $item -Name $Name -Depth ($Depth + 1)
            }
        }
        elseif ($Node -is [System.String] -or $Node -is [System.ValueType])
        {
            "$Name=$Node"
        }
        else
        {
            foreach ($property in $Node.PSObject.Properties)
            {
                Get-ContractLeaf -Node $property.Value -Name $property.Name -Depth ($Depth + 1)
            }
        }
    }

    function Get-UnwrittenProperty
    {
        param
        (
            [System.Object]
            $Ignore
        )

        $leaves = @($Global:Contract.Written | ForEach-Object -Process { Get-ContractLeaf -Node $_ })
        foreach ($propertyName in $expected.Keys)
        {
            if ($propertyName -eq 'IsSingleInstance' -or $propertyName -in $Ignore)
            {
                continue
            }
            $value = @($expected[$propertyName])[0]
            $serviceName = $propertyName
            if ($propertyMap.ContainsKey($propertyName))
            {
                $serviceName = ($propertyMap[$propertyName] -split '\.')[-1]
            }
            $isUniqueValue = $value -is [System.String] -and $value.Contains('Contract')
            if ($leaves -notcontains "$serviceName=$value" -and -not ($isUniqueValue -and $leaves -like "*=*$value*"))
            {
                $propertyName
            }
        }
    }

    function New-ContractInstance
    {
        param
        (
            [System.Collections.Hashtable]
            $Property = $desired
        )

        return New-M365DSCResourceInstance -ResourceName $Name -Property $Property.Clone()
    }
}

Describe 'Contract of <Name>' -ForEach $contractCases {
    BeforeAll {
        $resourceType = (New-M365DSCResourceInstance -ResourceName $Name).GetType()
        $moduleName = Get-M365DSCResourceModuleName -ResourceName $Name
        $propertyMap = @{}
        if ($Definition.ContainsKey('Map'))
        {
            $propertyMap = $Definition.Map.Clone()
        }

        $ast = [System.Management.Automation.Language.Parser]::ParseFile($Path, [ref] $null, [ref] $null)
        if ($resourceType.BaseType.Name -eq 'M365DSCIntuneSettingCatalogResourceBase')
        {
            # The base class runs the commands of these resources
            $moduleName = '_Shared'
            $basePath = Join-Path -Path (Split-Path -Path $Path -Parent) -ChildPath '../_Base/M365DSCResourceBase.psm1'
            $baseAst = [System.Management.Automation.Language.Parser]::ParseFile($basePath, [ref] $null, [ref] $null)
            $ast = $baseAst.Find({ $args[0].Name -eq 'M365DSCIntuneSettingCatalogResourceBase' }, $true)
        }
        $commandNames = @($ast.FindAll({ $args[0] -is [System.Management.Automation.Language.CommandAst] }, $true) |
            ForEach-Object -Process { $_.GetCommandName() } | Sort-Object -Unique)
        $readCommands = @($commandNames | Where-Object -FilterScript { $_ -like 'Get-*' -and $stubCommands.ContainsKey($_) })
        $writeCommands = @($commandNames | Where-Object -FilterScript { $_ -match '^[A-Z][a-z]+-' -and $_ -notlike 'Get-*' -and $_ -notin $restCommands -and $stubCommands.ContainsKey($_) })

        # Settings catalog policies have a name and no display name
        if ($commandNames -contains 'Get-MgBetaDeviceManagementConfigurationPolicy' -and $null -ne $resourceType.GetProperty('DisplayName'))
        {
            $propertyMap.DisplayName = 'Name'
        }

        # The unit test of the resource checks the settings, because they are nested in the policy
        $isSettingsCatalog = $commandNames -contains 'Export-IntuneSettingCatalogPolicySettings'
        $catalogProperties = @('Id', 'Identity', 'DisplayName', 'Description', 'RoleScopeTagIds')

        $parameterTypes = @{}
        foreach ($commandName in ($readCommands + $writeCommands))
        {
            foreach ($parameter in $stubCommands[$commandName].Parameters.Values)
            {
                if ($parameter.ParameterType -notin @([System.Object], [System.String], [System.String[]]) -or -not $parameterTypes.ContainsKey($parameter.Name))
                {
                    $parameterTypes[$parameter.Name] = $parameter.ParameterType
                }
            }
        }

        $expected = [ordered]@{}
        $keyValues = @('ContractId', 'ContractIdentity', 'ContractDisplayName')
        foreach ($property in $resourceType.GetProperties())
        {
            $dscProperty = $property.GetCustomAttributes([System.Management.Automation.DscPropertyAttribute], $true)
            if ($dscProperty.Count -eq 0 -or $dscProperty[0].NotConfigurable -or $property.Name -in $unmanagedProperties -or $property.Name -in $Definition.Skip)
            {
                continue
            }
            if ($isSettingsCatalog -and $property.Name -notin $catalogProperties)
            {
                continue
            }

            $value = $null
            if ($Definition.ContainsKey('Value') -and $Definition.Value.ContainsKey($property.Name))
            {
                $value = $Definition.Value[$property.Name]
            }
            else
            {
                $value = Get-ContractValue -Property $property -ParameterType $parameterTypes[$property.Name]
            }
            if ($null -eq $value)
            {
                continue
            }
            if ($property.PropertyType -eq [System.String[]])
            {
                $value = [System.String[]] @($value)
            }
            if ($dscProperty[0].Key)
            {
                $keyValues += $value
            }
            $expected[$property.Name] = $value
        }

        $hasEnsure = $null -ne $resourceType.GetProperty('Ensure')
        $desired = $connection.Clone()
        $service = @{
            Id       = 'ContractId'
            Identity = 'ContractIdentity'
        }
        foreach ($propertyName in $expected.Keys)
        {
            $desired[$propertyName] = $expected[$propertyName]
            $service[$propertyName] = $expected[$propertyName]
        }
        if ($hasEnsure)
        {
            $desired.Ensure = 'Present'
        }
        if ($isSettingsCatalog)
        {
            $service.templateReference = @{ templateId = 'ContractTemplate' }
            $service.settings = @(@{ id = '0' })
            Mock -ModuleName $moduleName -CommandName Export-IntuneSettingCatalogPolicySettings -MockWith { return $ReturnHashtable }
        }
        foreach ($propertyName in @($propertyMap.Keys))
        {
            $service.Remove($propertyName)
            $target = $service
            $segments = $propertyMap[$propertyName] -split '\.'
            for ($i = 0; $i -lt $segments.Count - 1; $i++)
            {
                if ($target[$segments[$i]] -isnot [System.Collections.Hashtable])
                {
                    $target[$segments[$i]] = @{}
                }
                $target = $target[$segments[$i]]
            }
            $target[$segments[-1]] = $expected[$propertyName]
        }
        if ($Definition.ContainsKey('Service'))
        {
            foreach ($key in $Definition.Service.Keys)
            {
                $service[$key] = $Definition.Service[$key]
            }
        }
        if ($Definition.ContainsKey('Wrap'))
        {
            $service[$Definition.Wrap] = @($service.Clone())
        }

        $Global:Contract = @{
            Always    = @($Definition.Always)
            KeyValues = $keyValues
            Mode      = 'Found'
            Service   = $service
            Written   = [System.Collections.ArrayList]::new()
        }

        $readMock = {
            $arguments = $PesterBoundParameters
            $isGraph = $commandName -like 'Get-Mg*' -or $commandName -like 'Get-M365DSC*'
            if ($Global:Contract.Mode -eq 'ReadError')
            {
                # Graph commands only hide that an object does not exist
                if (-not $isGraph -and "$($arguments.ErrorAction)" -in @('Ignore', 'SilentlyContinue'))
                {
                    return
                }
                throw 'ContractReadError'
            }
            if ($commandName -match '^Get-Mg(Beta)?(User|Group|ServicePrincipal|Application|DirectoryObject)$')
            {
                $lookup = ''
                foreach ($argument in $arguments.GetEnumerator())
                {
                    if ($argument.Key -like '*Id')
                    {
                        $lookup = $argument.Value
                    }
                    elseif ($argument.Key -eq 'Filter' -and $argument.Value -match "^\(?\w+ eq '([^']+)'")
                    {
                        $lookup = $Matches[1]
                    }
                }
                if ($lookup -ne '' -and $lookup -notin $Global:Contract.KeyValues)
                {
                    return @{ Id = $lookup; AppId = $lookup; DisplayName = $lookup; Mail = $lookup; UserPrincipalName = $lookup }
                }
            }
            if ($Global:Contract.Mode -ne 'Missing' -or $commandName -in $Global:Contract.Always)
            {
                if ($isGraph)
                {
                    return $Global:Contract.Service.Clone()
                }
                return [PSCustomObject] $Global:Contract.Service
            }
        }
        foreach ($commandName in ($readCommands + $cachedReadCommands))
        {
            $mockScript = [System.Management.Automation.ScriptBlock]::Create("`$commandName = '$commandName'`n$readMock")
            Mock -ModuleName $moduleName -CommandName $commandName -MockWith $mockScript
            if ($commandName -in $cachedReadCommands)
            {
                Mock -ModuleName _Shared -CommandName $commandName -MockWith $mockScript
            }
        }

        foreach ($commandName in @('Get-MgUser', 'Get-MgGroup', 'Get-MgServicePrincipal', 'Get-MgBetaApplication'))
        {
            $mockScript = [System.Management.Automation.ScriptBlock]::Create("`$commandName = '$commandName'`n$readMock")
            Mock -ModuleName M365DSCPrincipalUtil -CommandName $commandName -MockWith $mockScript
        }

        $writeMock = {
            if ($Global:Contract.Mode -eq 'WriteError')
            {
                throw 'ContractWriteError'
            }
            $null = $Global:Contract.Written.Add($PesterBoundParameters)
            return [PSCustomObject] $Global:Contract.Service
        }
        foreach ($commandName in $writeCommands)
        {
            Mock -ModuleName $moduleName -CommandName $commandName -MockWith $writeMock
        }

        $restMock = {
            $isRead = -not $PesterBoundParameters.ContainsKey('Method') -or "$($PesterBoundParameters.Method)" -eq 'GET'
            if ($isRead -and $Global:Contract.Mode -eq 'ReadError')
            {
                throw 'ContractReadError'
            }
            if (-not $isRead -and $Global:Contract.Mode -eq 'WriteError')
            {
                throw 'ContractWriteError'
            }

            $answer = @{ value = @() }
            if (-not $isRead)
            {
                $null = $Global:Contract.Written.Add($PesterBoundParameters)
            }
            if (-not $isRead -or $Global:Contract.Mode -ne 'Missing')
            {
                $answer = $Global:Contract.Service.Clone()
                $answer.value = @($Global:Contract.Service.Clone())
                $answer.properties = $Global:Contract.Service.Clone()
            }
            if ($commandName -in @('Invoke-AzRestMethod', 'Invoke-WebRequest'))
            {
                return [PSCustomObject] @{ StatusCode = 200; Content = ConvertTo-Json -InputObject $answer -Depth 10 }
            }
            if ($commandName -notin @('Invoke-M365DSCGraphRequest', 'Invoke-MgGraphRequest'))
            {
                return ConvertFrom-Json -InputObject (ConvertTo-Json -InputObject $answer -Depth 10)
            }
            return $answer
        }
        foreach ($commandName in @($commandNames | Where-Object -FilterScript { $_ -in $restCommands }))
        {
            $mockScript = [System.Management.Automation.ScriptBlock]::Create("`$commandName = '$commandName'`n$restMock")
            Mock -ModuleName $moduleName -CommandName $commandName -MockWith $mockScript
        }
        $mockScript = [System.Management.Automation.ScriptBlock]::Create("`$commandName = 'Invoke-AzRestMethod'`n$restMock")
        Mock -ModuleName M365DSCAzureHelper -CommandName Invoke-AzRestMethod -MockWith $mockScript
        $mockScript = [System.Management.Automation.ScriptBlock]::Create("`$commandName = 'Invoke-MgGraphRequest'`n$restMock")
        foreach ($helperModule in @('M365DSCIntuneUtil', 'M365DSCGraphUtil', 'M365DSCExportUtil'))
        {
            Mock -ModuleName $helperModule -CommandName Invoke-MgGraphRequest -MockWith $mockScript
        }

        if ($commandNames -contains 'Invoke-M365DSCGraphBatchRequest')
        {
            Mock -ModuleName $moduleName -CommandName Invoke-M365DSCGraphBatchRequest -MockWith {
                if ($Global:Contract.Mode -eq 'ReadError')
                {
                    throw 'ContractReadError'
                }

                $responses = @()
                foreach ($request in $Requests)
                {
                    $responses += @{
                        id     = $request.id
                        status = 200
                    }
                }
                return $responses
            }
        }

        Mock -ModuleName _Shared -CommandName New-M365DSCConnection -MockWith { return 'ServicePrincipalWithThumbprint' }
        Mock -ModuleName $moduleName -CommandName Resolve-M365DSCIntuneCertificateId -MockWith { return , $PesterBoundParameters.Certificate }
        Mock -ModuleName $moduleName -CommandName Write-M365DSCHost -MockWith { }
        Mock -ModuleName '_Shared' -CommandName Write-M365DSCHost -MockWith { }
        foreach ($exportModule in @($moduleName, '_Shared'))
        {
            Mock -ModuleName $exportModule -CommandName Save-M365DSCPartialExport -MockWith { }
        }
        foreach ($waitingModule in @($moduleName, 'M365DSCUtil', 'M365DSCGraphUtil', 'M365DSCIntuneUtil', 'M365DSCErrorHandler'))
        {
            Mock -ModuleName $waitingModule -CommandName Start-Sleep -MockWith { }
        }
        foreach ($telemetryModule in @('_Shared', 'M365DSCUtil', 'M365DSCLogEngine'))
        {
            Mock -ModuleName $telemetryModule -CommandName Add-M365DSCTelemetryEvent -MockWith { }
        }
        Mock -ModuleName _Shared -CommandName New-M365DSCLogEntry -MockWith { }
        Mock -ModuleName _Shared -CommandName Confirm-ImportedCmdletIsAvailable -MockWith { return $true }
        if ($commandNames -contains 'Get-MSCloudLoginConnectionProfile')
        {
            Mock -ModuleName $moduleName -CommandName Get-MSCloudLoginConnectionProfile -MockWith {
                return [PSCustomObject] @{
                    AccessToken = 'Bearer Contract'
                    AdminUrl    = 'https://contoso-admin.sharepoint.com'
                    BapEndpoint = 'api.bap.microsoft.com'
                    HostUrl     = 'https://contoso.example/'
                    ResourceUrl = 'https://graph.microsoft.com/'
                    TenantId    = 'contoso.onmicrosoft.com'
                }
            }
        }
        foreach ($endpointModule in @($moduleName, 'M365DSCAzureHelper'))
        {
            Mock -ModuleName $endpointModule -CommandName Get-M365DSCAPIEndpoint -MockWith {
                return @{ AzureManagement = 'https://management.azure.com' }
            }
        }

        Initialize-M365DSCDllLoader
        [Microsoft365DSC.Intune.RoleScopeTagCache]::Reset()
        [Microsoft365DSC.Intune.RoleScopeTagCache]::Populate(
            [System.Object[]] @('ContractRoleScopeTagIds'),
            [System.Func[System.Object, System.String]] { param($tag) $tag },
            [System.Func[System.Object, System.String]] { param($tag) $tag })
    }

    BeforeEach {
        $Global:PartialExportFileName = 'ContractPartialExport'
        $Global:Contract.Mode = 'Found'
        $Global:Contract.Written.Clear()
    }

    AfterAll {
        [Microsoft365DSC.Intune.RoleScopeTagCache]::Reset()
        Remove-Variable -Name Contract -Scope Global
    }

    Context 'Get' {
        It 'Should return every property' -Skip:($Gap.Get -contains '*') {
            $result = (New-ContractInstance).Get().ToHashtable()

            $lost = @($expected.Keys | Where-Object -FilterScript { $_ -notin $Gap.Get -and "$($result[$_])" -ne "$($expected[$_])" })
            $lost | Should -BeNullOrEmpty -Because "Get() loses: $($lost -join ', ')"
        }

        It 'Should return Present for an existing instance' -Skip:($Gap.Present -contains '*') {
            if (-not $hasEnsure)
            {
                Set-ItResult -Skipped -Because 'the resource has no Ensure'
            }
            (New-ContractInstance).Get().Ensure | Should -Be 'Present'
        }

        It 'Should return Absent for a missing instance' -Skip:($Gap.Absent -contains '*') {
            if (-not $hasEnsure)
            {
                Set-ItResult -Skipped -Because 'the resource has no Ensure'
            }
            $Global:Contract.Mode = 'Missing'
            (New-ContractInstance).Get().Ensure | Should -Be 'Absent'
        }

        It 'Should throw on a read error' -Skip:($Gap.GetError -contains '*') {
            $Global:Contract.Mode = 'ReadError'
            { (New-ContractInstance).Get() } | Should -Throw
        }
    }

    Context 'Set' {
        It 'Should create an instance with every property' -Skip:($Gap.Create -contains '*') {
            if (-not $hasEnsure)
            {
                Set-ItResult -Skipped -Because 'the resource has no Ensure'
            }
            $Global:Contract.Mode = 'Missing'
            (New-ContractInstance).Set()

            # The service gives a new instance its id
            $lost = @(Get-UnwrittenProperty -Ignore (@('Id') + $Gap.Create))
            $lost | Should -BeNullOrEmpty -Because "Set() loses: $($lost -join ', ')"
        }

        It 'Should update an instance with every property' -Skip:($Gap.Update -contains '*') {
            (New-ContractInstance).Set()

            $lost = @(Get-UnwrittenProperty -Ignore $Gap.Update)
            $lost | Should -BeNullOrEmpty -Because "Set() loses: $($lost -join ', ')"
        }

        It 'Should remove an existing instance' -Skip:($Gap.Remove -contains '*') {
            if (-not $hasEnsure)
            {
                Set-ItResult -Skipped -Because 'the resource has no Ensure'
            }
            $absent = $desired.Clone()
            $absent.Ensure = 'Absent'
            (New-ContractInstance -Property $absent).Set()
            $Global:Contract.Written.Count | Should -BeGreaterThan 0
        }

        It 'Should throw on a write error' -Skip:($Gap.SetError -contains '*') {
            $Global:Contract.Mode = 'WriteError'
            { (New-ContractInstance).Set() } | Should -Throw
        }
    }

    Context 'Export' {
        It 'Should contain every property' -Skip:($Gap.Export -contains '*') {
            $text = (New-ContractInstance -Property $connection).Export()

            $lost = @($expected.Keys | Where-Object -FilterScript {
                    $value = [System.Text.RegularExpressions.Regex]::Escape("$(@($expected[$_])[0])")
                    $_ -notin $Gap.Export -and $text -notmatch "(?m)^\s*$_\s+=.*$value"
                })
            $lost | Should -BeNullOrEmpty -Because "Export() loses: $($lost -join ', ')"
        }

        It 'Should throw on a read error' -Skip:($Gap.ExportError -contains '*') {
            $Global:Contract.Mode = 'ReadError'
            { (New-ContractInstance -Property $connection).Export() } | Should -Throw
        }
    }
}
