<#
.SYNOPSIS
    Emits the MSFT_<ResourceName>.psm1 class module from the resource model.

.DESCRIPTION
    Builds every token of Templates\ClassResource.Template.psm1 - property block, Get() lookup,
    Set() invocations, objects to export, embedded CIM classes and per-resource helper
    functions - and expands the template in a single pass.

.PARAMETER ResourceModel
    Specifies the resource model.

.PARAMETER DestinationPath
    Specifies the .psm1 file to write. When omitted the content is returned as a string.
#>
function New-M365DSCClassModuleFile
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel,

        [Parameter()]
        [System.String]
        $DestinationPath
    )

    $sharedClassNames = Get-M365DSCSharedCimClassName
    $ownClasses = @($ResourceModel.ComplexTypeClasses | Where-Object -Property CimClassName -NotIn $sharedClassNames)
    $cimClassBlocks = @()
    foreach ($complexClass in $ownClasses)
    {
        $cimClassBlocks += "class $($complexClass.CimClassName)`r`n{`r`n" +
        (New-M365DSCClassPropertyBlock -Properties $complexClass.Members) +
        "`r`n}"
    }

    $tokens = @{
        ResourceName               = $ResourceModel.ResourceName
        ResourceDescription        = $ResourceModel.ResourceDescription
        BaseClassName              = 'M365DSCResourceBase'
        PrimaryKey                 = $ResourceModel.PrimaryKey
        Workload                   = Get-M365DSCConnectionWorkload -Workload $ResourceModel.Workload
        HasEnsure                  = -not $ResourceModel.IsSingleInstance
        CanBeMissing               = $true
        UsesCurrentInstance        = $true
        PropertyBlock              = New-M365DSCClassPropertyBlock -Properties $ResourceModel.Properties
        ExportOnlyPropertyBlock    = New-M365DSCExportOnlyPropertyBlock -ResourceModel $ResourceModel
        GetInstanceBlock           = New-M365DSCGetInstanceBlock -ResourceModel $ResourceModel
        ComplexConversionBlock     = New-M365DSCComplexConversionBlock -ResourceModel $ResourceModel
        HashtableMappingBlock      = New-M365DSCHashtableMappingBlock -ResourceModel $ResourceModel
        SetPreambleBlock           = New-M365DSCSetPreambleBlock -ResourceModel $ResourceModel
        NewInvocationBlock         = New-M365DSCSetInvocationBlock -ResourceModel $ResourceModel -Operation 'New'
        UpdateInvocationBlock      = New-M365DSCSetInvocationBlock -ResourceModel $ResourceModel -Operation 'Update'
        RemoveInvocationBlock      = New-M365DSCSetInvocationBlock -ResourceModel $ResourceModel -Operation 'Remove'
        ExportGetAllBlock          = New-M365DSCExportGetAllBlock -ResourceModel $ResourceModel
        ExportKeyBlock             = New-M365DSCExportKeyBlock -ResourceModel $ResourceModel
        ExportedInstanceCondition  = "-not `$this.ExportedInstance -or `$this.ExportedInstance.$($ResourceModel.PrimaryKey) -ne `$this.$($ResourceModel.PrimaryKey)"
        AssignmentsGetBlock        = New-M365DSCAssignmentsGetBlock -ResourceModel $ResourceModel
        CompareParametersBlock     = New-M365DSCCompareParametersBlock -ResourceModel $ResourceModel
        UsesOwnWorkload            = $true
        UsesSharedComplexTypes     = $ownClasses.Count -lt @($ResourceModel.ComplexTypeClasses).Count
        CimInstanceClassBlock      = ($cimClassBlocks -join "`r`n`r`n")
    }

    if ($ResourceModel.ResourceName -like 'Intune*')
    {
        $tokens.BaseClassName = 'M365DSCIntuneResourceBase'
        $tokens.UsesOwnWorkload = $false
    }

    if ($ResourceModel.IsSingleInstance)
    {
        $tokens.ExportedInstanceCondition = '-not $this.ExportedInstance'
        $tokens.CanBeMissing = $ResourceModel.Workload -notin @('MicrosoftGraph', 'Intune')
        $tokens.UsesCurrentInstance = $tokens.UpdateInvocationBlock.Contains('$currentInstance')
    }

    $cmdlets = $ResourceModel.Cmdlets
    if ($null -ne $cmdlets.IdentityPrefix -and $ResourceModel.PrimaryKey -eq 'Identity')
    {
        $tokens.ExportedInstanceCondition = "-not `$this.ExportedInstance -or `$this.ExportedInstance.Identity.Replace('$($cmdlets.IdentityPrefix)', '') -ne `$this.Identity"
    }

    $templatePath = Join-Path -Path $PSScriptRoot -ChildPath '..\..\Templates\ClassResource.Template.psm1'

    if ($PSBoundParameters.ContainsKey('DestinationPath'))
    {
        return (Expand-M365DSCTemplate -TemplatePath $templatePath -Tokens $tokens -DestinationPath $DestinationPath)
    }

    return (Expand-M365DSCTemplate -TemplatePath $templatePath -Tokens $tokens)
}

<#
.SYNOPSIS
    Maps a cmdlet key parameter to the $this property that supplies its value.
#>
function Get-M365DSCKeyArgumentString
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel,

        [Parameter()]
        [System.String[]]
        $Keys = @(),

        [Parameter()]
        [System.String[]]
        $SkipKeys = @(),

        [Parameter()]
        [System.String]
        $ObjectVariable = '$this'
    )

    $arguments = @()
    foreach ($key in $Keys)
    {
        if ($key -in $SkipKeys)
        {
            continue
        }

        # A singleton with a fixed id passes that id to every key parameter.
        if ($ResourceModel.IsSingleInstance -and -not [System.String]::IsNullOrEmpty($ResourceModel.Cmdlets.SingletonId))
        {
            $arguments += "-$key '$($ResourceModel.Cmdlets.SingletonId -replace "'", "''")'"
            continue
        }

        # A singleton identifies its instance by the id the service returned.
        $propertyName = $ResourceModel.PrimaryKey
        if ($ResourceModel.IsSingleInstance)
        {
            $propertyName = 'Id'
        }

        $matchingProperty = $ResourceModel.SchemaProperties | Where-Object -Property Name -EQ $key | Select-Object -First 1
        if ($null -ne $matchingProperty)
        {
            $propertyName = $matchingProperty.Name
        }
        elseif ($ResourceModel.IsSingleInstance -and @($ResourceModel.SchemaProperties).Name -notcontains 'Id')
        {
            Write-Warning -Message "Key parameter '$key' of the singleton has no Id property to read the instance id from. Review the generated code."
        }
        elseif ($key -notlike '*Id' -and -not $ResourceModel.IsSingleInstance)
        {
            Write-Warning -Message "Key parameter '$key' has no matching resource property; mapping it to the primary key '$($ResourceModel.PrimaryKey)'. Review the generated code."
        }

        $arguments += "-$key $ObjectVariable.$propertyName"
    }

    return ($arguments -join ' ')
}

<#
.SYNOPSIS
    Renders the primary-key lookup (plus the alternative-key fallback) inside Get().
#>
function New-M365DSCGetInstanceBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel,

        [Parameter()]
        [System.Int32]
        $IndentCount = 16,

        [Parameter()]
        [System.String]
        $VariableName = 'getValue'
    )

    $indent = ' ' * $IndentCount
    $builder = [System.Text.StringBuilder]::new()
    $cmdlets = $ResourceModel.Cmdlets
    $getCmdlet = $cmdlets.GetCmdlet
    $primaryKey = $ResourceModel.PrimaryKey

    $isGraph = $ResourceModel.Workload -in @('MicrosoftGraph', 'Intune')
    if (-not $isGraph -and $cmdlets.ContainsKey('GetLookup') -and $null -ne $cmdlets.GetLookup)
    {
        return New-M365DSCGenericGetInstanceBlock -ResourceModel $ResourceModel -IndentCount $IndentCount -VariableName $VariableName
    }

    # A singleton has no key to look up, unless it reads a fixed id.
    if ($ResourceModel.IsSingleInstance)
    {
        $singletonArguments = ''
        if (-not [System.String]::IsNullOrEmpty($cmdlets.SingletonId))
        {
            $singletonArguments = ' ' + (Get-M365DSCKeyArgumentString -ResourceModel $ResourceModel -Keys $cmdlets.GetKeyParameters)
        }

        return "$indent`$$VariableName = $getCmdlet$singletonArguments -ErrorAction Stop"
    }

    $keyArguments = Get-M365DSCKeyArgumentString -ResourceModel $ResourceModel -Keys $cmdlets.GetKeyParameters
    if ([System.String]::IsNullOrEmpty($keyArguments))
    {
        $keyArguments = "-Identity `$this.$primaryKey"
    }

    $expandsAssignments = $ResourceModel.HasAssignments -and [System.String]::IsNullOrEmpty($cmdlets.AssignmentCmdlet)

    # Class methods parse-check variable assignment, so $getValue must exist unconditionally.
    $null = $builder.AppendLine("$indent`$getValue = `$null")
    $null = $builder.AppendLine("${indent}if (-not [System.String]::IsNullOrEmpty(`$this.$primaryKey))")
    $null = $builder.AppendLine("$indent{")
    $null = $builder.AppendLine("$indent    `$getValue = $getCmdlet $keyArguments ``")
    if ($expandsAssignments)
    {
        $null = $builder.AppendLine("$indent        -ExpandProperty 'assignments' ``")
    }
    $null = $builder.AppendLine("$indent        -ErrorAction SilentlyContinue")
    $null = $builder.AppendLine("$indent}")

    # Fallback lookup by the alternative key (usually DisplayName) when the id is unknown.
    if ($null -ne $ResourceModel.AlternativeKey)
    {
        $alternativeKey = $ResourceModel.AlternativeKey
        $null = $builder.AppendLine('')
        $null = $builder.AppendLine("${indent}if (`$null -eq `$getValue -and -not [System.String]::IsNullOrEmpty(`$this.$alternativeKey))")
        $null = $builder.AppendLine("$indent{")

        if ($cmdlets.SupportsFilter)
        {
            $alternativeKeyGraphName = ($ResourceModel.SchemaProperties | Where-Object -Property Name -EQ $alternativeKey).GraphName
            $filterExpression = "$alternativeKeyGraphName eq '`$(`$this.$alternativeKey -replace `"'`", `"''`")'"
            if ($ResourceModel.IsAdditionalProperty)
            {
                $filterExpression += " and isof('microsoft.graph.$($ResourceModel.SelectedODataType)')"
            }

            $null = $builder.AppendLine("$indent    `$getValue = $getCmdlet ``")
            $null = $builder.AppendLine("$indent        -Filter `"$filterExpression`" ``")
            if ($expandsAssignments)
            {
                $null = $builder.AppendLine("$indent        -ExpandProperty 'assignments' ``")
            }
            $null = $builder.AppendLine("$indent        -ErrorAction SilentlyContinue | Select-Object -First 1")
        }
        else
        {
            $null = $builder.AppendLine("$indent    `$getValue = $getCmdlet -ErrorAction SilentlyContinue | Where-Object ``")
            $null = $builder.AppendLine("$indent        -FilterScript { `$_.$alternativeKey -eq `$this.$alternativeKey } | Select-Object -First 1")
        }

        $null = $builder.AppendLine("$indent}")
    }

    return $builder.ToString().TrimEnd()
}

<#
.SYNOPSIS
    Renders the Get() lookup of a non-Graph resource according to its lookup mode.

.DESCRIPTION
    Copies the key into a local, because $this does not resolve inside a Where-Object block.

.PARAMETER ResourceModel
    Specifies the resource model.

.PARAMETER IndentCount
    Specifies the indentation of the rendered lines.

.PARAMETER VariableName
    Specifies the variable receiving the service object.
#>
function New-M365DSCGenericGetInstanceBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel,

        [Parameter()]
        [System.Int32]
        $IndentCount = 16,

        [Parameter()]
        [System.String]
        $VariableName = 'getValue'
    )

    $indent = ' ' * $IndentCount
    $getCmdlet = $ResourceModel.Cmdlets.GetCmdlet
    $primaryKey = $ResourceModel.PrimaryKey
    $lookup = $ResourceModel.Cmdlets.GetLookup
    $keyMatch = "Where-Object -FilterScript { `$_.$primaryKey -eq `$lookupKey } | Select-Object -First 1"

    if ($lookup.Mode -eq 'Singleton')
    {
        $lookupArguments = ' -ErrorAction Stop'
        if (-not [System.String]::IsNullOrEmpty($lookup.Parameter))
        {
            $lookupArguments = " -$($lookup.Parameter) '$($ResourceModel.Cmdlets.SingletonIdentity)' -ErrorAction Stop"
        }

        return "$indent`$$VariableName = $getCmdlet$lookupArguments"
    }

    $lines = @(
        "$indent`$$VariableName = `$null"
        "${indent}if (-not [System.String]::IsNullOrEmpty(`$this.$primaryKey))"
        "$indent{"
    )

    switch ($lookup.Mode)
    {
        'Direct'
        {
            $lines += "$indent    `$$VariableName = Invoke-M365DSCCommand -ScriptBlock { $getCmdlet -$($lookup.Parameter) `$this.$primaryKey -ErrorAction Stop } -SuppressNotFoundError"
        }
        'NameFilter'
        {
            $lines += "$indent    `$lookupKey = `$this.$primaryKey"
            $lines += "$indent    `$$VariableName = $getCmdlet -NameFilter `$lookupKey -ErrorAction Stop |"
            $lines += "$indent        $keyMatch"
        }
        'List'
        {
            $lines += "$indent    `$lookupKey = `$this.$primaryKey"
            $lines += "$indent    `$$VariableName = $getCmdlet -ErrorAction Stop |"
            $lines += "$indent        $keyMatch"
        }
        default
        {
            Write-Warning -Message "Cmdlet '$getCmdlet' does not exist; the generated lookup in Get() needs manual attention."
            $lines += "$indent    `$$VariableName = $getCmdlet -ErrorAction Stop"
        }
    }

    $lines += "$indent}"

    return ($lines -join "`r`n")
}

<#
.SYNOPSIS
    Renders the body of one Set() branch (create, update or remove).
#>
function New-M365DSCSetInvocationBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel,

        [Parameter(Mandatory = $true)]
        [ValidateSet('New', 'Update', 'Remove')]
        [System.String]
        $Operation
    )

    $builder = [System.Text.StringBuilder]::new()
    $cmdlets = $ResourceModel.Cmdlets
    $isGraph = $ResourceModel.Workload -in @('MicrosoftGraph', 'Intune')
    $primaryKey = $ResourceModel.PrimaryKey

    # A singleton has no Ensure branches, its update sits one level less deep.
    $indent = ' ' * 16
    if ($ResourceModel.IsSingleInstance)
    {
        $indent = ' ' * 12
    }

    $targetVariable = '$this'
    if ($Operation -in @('Update', 'Remove'))
    {
        $targetVariable = '$currentInstance'
    }

    switch ($Operation)
    {
        'Remove'
        {
            if ($null -ne $cmdlets.IdentityPrefix -and $primaryKey -eq 'Identity' -and @($cmdlets.RemoveKeyParameters) -contains 'Identity')
            {
                $removeArguments = @('-Identity $this.Identity')
                if ($cmdlets.RemoveSupportsConfirm)
                {
                    $removeArguments += '-Confirm:$false'
                }

                $null = $builder.AppendLine("$indent$($cmdlets.RemoveCmdlet) $($removeArguments -join ' ') | Out-Null")
                break
            }

            if (-not $isGraph -and $cmdlets.ContainsKey('RemoveKeyParameters') -and @($cmdlets.RemoveKeyParameters).Count -gt 0)
            {
                $null = $builder.AppendLine((New-M365DSCGetInstanceBlock -ResourceModel $ResourceModel -IndentCount 16 -VariableName 'instanceToRemove'))
                $null = $builder.AppendLine('')

                $removeArguments = @($cmdlets.RemoveKeyParameters | ForEach-Object -Process { "-$_ `$instanceToRemove.$_" })
                if ($cmdlets.RemoveSupportsConfirm)
                {
                    $removeArguments += '-Confirm:$false'
                }

                $null = $builder.AppendLine("$indent$($cmdlets.RemoveCmdlet) $($removeArguments -join ' ') | Out-Null")
                break
            }

            $keyArguments = Get-M365DSCKeyArgumentString -ResourceModel $ResourceModel -Keys $cmdlets.RemoveKeyParameters -ObjectVariable $targetVariable
            if ([System.String]::IsNullOrEmpty($keyArguments))
            {
                $keyArguments = "-Identity $targetVariable.$primaryKey -Confirm:`$false"
            }

            $null = $builder.AppendLine("$indent$($cmdlets.RemoveCmdlet) $keyArguments | Out-Null")
        }
        'New'
        {
            $variableName = 'createParameters'
            $cmdletName = $cmdlets.NewCmdlet
            $bodyKeys = $cmdlets.NewKeyParameters
        }
        'Update'
        {
            $variableName = 'updateParameters'
            $cmdletName = $cmdlets.UpdateCmdlet
            $bodyKeys = $cmdlets.UpdateKeyParameters
        }
    }

    if ($Operation -eq 'Remove')
    {
        return $builder.ToString().TrimEnd()
    }

    $null = $builder.AppendLine("$indent`$$variableName = `$boundParameters")

    if ($Operation -eq 'Update')
    {
        foreach ($createOnly in @($ResourceModel.CreateOnlyProperties | Sort-Object -Unique))
        {
            if ([System.String]::IsNullOrEmpty($createOnly))
            {
                continue
            }

            $null = $builder.AppendLine("$indent`$$variableName.Remove('$createOnly') | Out-Null")
        }

        $updateParameterNames = @($cmdlets.UpdateParameterNames)
        if (-not $isGraph -and $updateParameterNames.Count -gt 0)
        {
            foreach ($property in $ResourceModel.SchemaProperties)
            {
                if ($property.Name -notin $updateParameterNames -and $property.Name -notin $ResourceModel.CreateOnlyProperties)
                {
                    $null = $builder.AppendLine("$indent`$$variableName.Remove('$($property.Name)') | Out-Null")
                }
            }

            if ($ResourceModel.IsSingleInstance -and $null -ne $cmdlets.SingletonIdentity -and 'Identity' -in $updateParameterNames)
            {
                $null = $builder.AppendLine("$indent`$$variableName.Identity = '$($cmdlets.SingletonIdentity)'")
            }
            elseif ($primaryKey -notin $updateParameterNames -and 'Identity' -in $updateParameterNames -and -not $ResourceModel.IsSingleInstance)
            {
                $null = $builder.AppendLine("$indent`$$variableName.Identity = `$this.$primaryKey")
            }
        }
    }

    if ($isGraph)
    {
        $keyArguments = Get-M365DSCKeyArgumentString -ResourceModel $ResourceModel -Keys $bodyKeys -SkipKeys @('BodyParameter') -ObjectVariable $targetVariable
        $argumentList = @()
        if (-not [System.String]::IsNullOrEmpty($keyArguments))
        {
            $argumentList += $keyArguments
        }
        $argumentList += "-BodyParameter `$$variableName"

        $null = $builder.AppendLine('')

        if ($ResourceModel.HasAssignments -and $Operation -eq 'New')
        {
            $null = $builder.AppendLine("$indent`$createdInstance = $cmdletName $($argumentList -join ' ')")
            $null = $builder.Append((New-M365DSCAssignmentsSetBlock -ResourceModel $ResourceModel -PolicyIdExpression '$createdInstance.Id'))
            $null = $builder.AppendLine('')
        }
        elseif ($ResourceModel.HasAssignments -and $Operation -eq 'Update')
        {
            $null = $builder.AppendLine("$indent$cmdletName $($argumentList -join ' ') | Out-Null")
            $null = $builder.Append((New-M365DSCAssignmentsSetBlock -ResourceModel $ResourceModel -PolicyIdExpression "$targetVariable.$primaryKey" -RequireBoundAssignments))
            $null = $builder.AppendLine('')
        }
        else
        {
            $null = $builder.AppendLine("$indent$cmdletName $($argumentList -join ' ') | Out-Null")
        }
    }
    else
    {
        if ($Operation -eq 'New')
        {
            # Most New- cmdlets refuse an explicit key when it doubles as the identity.
            $keyProperty = $ResourceModel.SchemaProperties | Where-Object -FilterScript { $_.Name -eq $primaryKey } | Select-Object -First 1
            if ($null -ne $keyProperty -and -not $keyProperty.IsMandatory -and $primaryKey -eq 'Identity')
            {
                $null = $builder.AppendLine("$indent`$$variableName.Remove('$primaryKey') | Out-Null")
            }
        }

        $null = $builder.AppendLine('')
        $null = $builder.AppendLine("$indent$cmdletName @$variableName | Out-Null")
    }

    return $builder.ToString().TrimEnd()
}

<#
.SYNOPSIS
    Renders the export-only property declarations.
#>
function New-M365DSCExportOnlyPropertyBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel
    )

    $declarations = @()
    $cmdlets = $ResourceModel.Cmdlets

    # A singleton with a named instance exports only that instance, no filter is required
    if ($cmdlets.SupportsFilter -and -not ($ResourceModel.IsSingleInstance -and $null -ne $cmdlets.SingletonIdentity))
    {
        $filterDeclaration = '[System.String] $Filter'
        if ($null -ne $cmdlets.FilterDefault)
        {
            $filterDeclaration += " = '$($cmdlets.FilterDefault)'"
        }

        $declarations += $filterDeclaration
    }

    if (@($ResourceModel.Properties | Where-Object { $_.Name -eq 'ApplicationSecret' }).Count -eq 0)
    {
        $declarations += '[System.Management.Automation.PSCredential] $ApplicationSecret'
    }

    $indent = ' ' * 4
    $blocks = @()
    foreach ($declaration in $declarations)
    {
        $blocks += "$indent$declaration"
    }

    return ($blocks -join "`r`n`r`n")
}

<#
.SYNOPSIS
    Renders the body of GetExportInstances().
#>
function New-M365DSCExportGetAllBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel
    )

    $indent = ' ' * 8
    $cmdlets = $ResourceModel.Cmdlets
    $arguments = @()
    $prelude = ''

    $cachedCollections = @{
        'Get-MgBetaDeviceManagementDeviceConfiguration'           = 'deviceConfigurations'
        'Get-MgBetaDeviceManagementDeviceCompliancePolicy'        = 'deviceCompliancePolicies'
        'Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration' = 'deviceEnrollmentConfigurations'
    }
    if ($ResourceModel.IsSingleInstance -and $null -ne $cmdlets.SingletonIdentity)
    {
        $globalArgument = ''
        if ($cmdlets.GetLookup.Mode -eq 'Singleton' -and -not [System.String]::IsNullOrEmpty($cmdlets.GetLookup.Parameter))
        {
            $globalArgument = " -$($cmdlets.GetLookup.Parameter) '$($cmdlets.SingletonIdentity)'"
        }

        return "${indent}return $($cmdlets.GetCmdlet)$globalArgument -ErrorAction Stop"
    }

    if ($ResourceModel.IsSingleInstance -and -not [System.String]::IsNullOrEmpty($cmdlets.SingletonId))
    {
        $singletonArguments = Get-M365DSCKeyArgumentString -ResourceModel $ResourceModel -Keys $cmdlets.GetKeyParameters
        return "${indent}return $($cmdlets.GetCmdlet) $singletonArguments -ErrorAction Stop"
    }

    if ($ResourceModel.IsAdditionalProperty -and $cachedCollections.ContainsKey($cmdlets.GetCmdlet))
    {
        return "${indent}return Get-M365DSCExportCachedCollection -Collection '$($cachedCollections[$cmdlets.GetCmdlet])' ``" + "`r`n" +
        "$indent    -ODataType 'microsoft.graph.$($ResourceModel.SelectedODataType)' ``" + "`r`n" +
        "$indent    -Filter `$this.Filter"
    }

    if ($cmdlets.SupportsAll)
    {
        $arguments += '-All'
    }

    if ($ResourceModel.HasAssignments)
    {
        $arguments += "-ExpandProperty 'assignments'"
    }

    if ($cmdlets.SupportsFilter)
    {
        if ($ResourceModel.IsAdditionalProperty)
        {
            $prelude = "$indent`$baseFilter = `"isof('microsoft.graph.$($ResourceModel.SelectedODataType)')`"`r`n" +
            "$indent`$mergedFilter = `$baseFilter`r`n" +
            "$indent" + 'if (-not [System.String]::IsNullOrEmpty($this.Filter))' + "`r`n" +
            "$indent{`r`n" +
            "$indent    `$mergedFilter = `"(`$baseFilter) and (`$(`$this.Filter))`"`r`n" +
            "$indent}`r`n"
            $arguments += '-Filter $mergedFilter'
        }
        else
        {
            $filterParameterName = 'Filter'
            if ($cmdlets.ContainsKey('FilterParameterName') -and -not [System.String]::IsNullOrEmpty($cmdlets.FilterParameterName))
            {
                $filterParameterName = $cmdlets.FilterParameterName
            }

            if ($cmdlets.ContainsKey('SupportsPaging') -and $cmdlets.SupportsPaging)
            {
                return New-M365DSCExportPagedGetAllBlock -GetCmdlet $cmdlets.GetCmdlet -FilterParameterName $filterParameterName
            }

            $arguments += "-$filterParameterName `$this.Filter"
        }
    }
    elseif ($cmdlets.ContainsKey('SupportsPaging') -and $cmdlets.SupportsPaging)
    {
        return New-M365DSCExportPagedGetAllBlock -GetCmdlet $cmdlets.GetCmdlet
    }

    $argumentString = ''
    if ($arguments.Count -gt 0)
    {
        $argumentString = ' ' + ($arguments -join ' ')
    }

    return $prelude + "${indent}return $($cmdlets.GetCmdlet)$argumentString -ErrorAction Stop"
}

<#
.SYNOPSIS
    Renders an enumeration that pages through a list cmdlet with -First and -Skip.

.PARAMETER GetCmdlet
    Specifies the list cmdlet.

.PARAMETER FilterParameterName
    Specifies the list cmdlet parameter that receives $this.Filter, if any.
#>
function New-M365DSCExportPagedGetAllBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $GetCmdlet,

        [Parameter()]
        [System.String]
        $FilterParameterName
    )

    $indent = ' ' * 8
    $lines = @(
        "$indent`$getParameters = @{"
        "$indent    First       = 100"
        "$indent    ErrorAction = 'Stop'"
        "$indent}"
    )

    if (-not [System.String]::IsNullOrEmpty($FilterParameterName))
    {
        $lines += @(
            "$indent" + 'if (-not [System.String]::IsNullOrEmpty($this.Filter))'
            "$indent{"
            "$indent    `$getParameters.$FilterParameterName = `$this.Filter"
            "$indent}"
        )
    }

    $lines += @(
        ''
        "$indent[array] `$exportedInstances = @()"
        "$indent`$currentBatch = `$null"
        "$indent`$offset = 0"
        "${indent}do"
        "$indent{"
        "$indent    [array] `$currentBatch = $GetCmdlet @getParameters -Skip `$offset"
        "$indent    if (`$null -ne `$currentBatch)"
        "$indent    {"
        "$indent        `$exportedInstances += `$currentBatch"
        "$indent        `$offset += `$currentBatch.Count"
        "$indent    }"
        "$indent} while (`$currentBatch.Count -eq 100)"
        ''
        "${indent}return `$exportedInstances"
    )

    return ($lines -join "`r`n")
}

<#
.SYNOPSIS
    Renders GetExportKey(), or nothing when the method of the base class returns the same values.

.DESCRIPTION
    The base class does not call the method for a single instance resource.
#>
function New-M365DSCExportKeyBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel
    )

    if ($ResourceModel.IsSingleInstance)
    {
        return ''
    }

    $entries = [ordered]@{}
    $entries[$ResourceModel.PrimaryKey] = "`$Instance.$($ResourceModel.PrimaryKey)"
    if ($null -ne $ResourceModel.AlternativeKey)
    {
        $entries[$ResourceModel.AlternativeKey] = "`$Instance.$($ResourceModel.AlternativeKey)"
    }

    $baseClassKeys = @(($ResourceModel.SchemaProperties | Where-Object -FilterScript { $_.IsKey -or $_.IsMandatory }).Name)
    if ($ResourceModel.ResourceName -like 'Intune*')
    {
        $baseClassKeys = @('Id', 'DisplayName')
    }
    $usesBaseClassKeys = $null -eq (Compare-Object -ReferenceObject $baseClassKeys -DifferenceObject @($entries.Keys))

    if ($null -ne $ResourceModel.Cmdlets.IdentityPrefix -and $ResourceModel.PrimaryKey -eq 'Identity')
    {
        $entries['Identity'] = "`$Instance.Identity.Replace('$($ResourceModel.Cmdlets.IdentityPrefix)', '')"
        $usesBaseClassKeys = $false
    }

    if ($usesBaseClassKeys)
    {
        return ''
    }

    $lines = @(
        '    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)'
        '    {'
        '        return @{'
    )
    $longestName = ($entries.Keys | Measure-Object -Property Length -Maximum).Maximum
    foreach ($entryName in $entries.Keys)
    {
        $lines += "            $($entryName.PadRight($longestName)) = $($entries[$entryName])"
    }
    $lines += @(
        '        }'
        '    }'
    )

    return ($lines -join "`r`n")
}

<#
.SYNOPSIS
    Maps a generator workload to the workload New-M365DSCConnection accepts.

.PARAMETER Workload
    Specifies the workload of the resource model.

.OUTPUTS
    The connection workload.
#>
function Get-M365DSCConnectionWorkload
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Workload
    )

    if ($Workload -eq 'Intune')
    {
        return 'MicrosoftGraph'
    }

    return $Workload
}

<#
.SYNOPSIS
    Renders the GetCompareParameters() override that keeps the create-only properties out of Test().

.PARAMETER ResourceModel
    Specifies the resource model.

.OUTPUTS
    The block, or an empty string when the resource has no create-only property.
#>
function New-M365DSCCompareParametersBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel
    )

    $names = @($ResourceModel.CreateOnlyProperties | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) } | Sort-Object -Unique)
    if ($names.Count -eq 0)
    {
        return ''
    }

    $quoted = "'" + ($names -join "', '") + "'"
    $indent = ' ' * 4
    $builder = [System.Text.StringBuilder]::new()

    $null = $builder.AppendLine("$indent[System.Collections.Hashtable] GetCompareParameters()")
    $null = $builder.AppendLine("$indent{")
    $null = $builder.AppendLine("$indent    return @{")
    $null = $builder.AppendLine("$indent        ExcludedProperties = @($quoted)")
    $null = $builder.AppendLine("$indent    }")
    $null = $builder.Append("$indent}")

    return $builder.ToString()
}

<#
.SYNOPSIS
    Renders the Set() lines that shape $boundParameters for both the create and the update.

.PARAMETER ResourceModel
    Specifies the resource model.

.OUTPUTS
    The block.
#>
function New-M365DSCSetPreambleBlock
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object]
        $ResourceModel
    )

    $indent = ' ' * 12
    $builder = [System.Text.StringBuilder]::new()
    $isGraph = $ResourceModel.Workload -in @('MicrosoftGraph', 'Intune')

    $null = $builder.AppendLine("$indent`$boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters `$this.GetBoundParameters()")

    foreach ($payload in @($ResourceModel.TextPayloadProperties | Sort-Object -Unique))
    {
        if ([System.String]::IsNullOrEmpty($payload))
        {
            continue
        }

        $null = $builder.AppendLine('')
        $null = $builder.AppendLine("${indent}if (`$boundParameters.ContainsKey('$payload'))")
        $null = $builder.AppendLine("$indent{")
        $null = $builder.AppendLine("$indent    `$boundParameters.$payload = `$this.EncodeTextPayload(`$this.$payload)")
        $null = $builder.AppendLine("$indent}")
    }

    if (@($ResourceModel.SchemaProperties).Name -contains 'RoleScopeTagIds')
    {
        $null = $builder.AppendLine('')
        $null = $builder.AppendLine("${indent}if (`$boundParameters.ContainsKey('RoleScopeTagIds'))")
        $null = $builder.AppendLine("$indent{")
        $null = $builder.AppendLine("$indent    `$boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds `$this.RoleScopeTagIds")
        $null = $builder.AppendLine("$indent}")
    }

    if ($isGraph)
    {
        $null = $builder.AppendLine('')
        $null = $builder.AppendLine("$indent`$boundParameters = Rename-M365DSCCimInstanceParameter -Properties `$boundParameters")
        $null = $builder.AppendLine("$indent`$boundParameters.Remove('$($ResourceModel.PrimaryKey)') | Out-Null")

        if ($ResourceModel.HasAssignments)
        {
            $null = $builder.AppendLine("$indent`$boundParameters.Remove('Assignments') | Out-Null")
        }

        if ($ResourceModel.IsAdditionalProperty)
        {
            $null = $builder.AppendLine("$indent`$boundParameters.Add('@odata.type', '#microsoft.graph.$($ResourceModel.SelectedODataType)')")
        }
    }

    return $builder.ToString().TrimEnd()
}
