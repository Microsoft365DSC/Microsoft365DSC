# Service conventions of the cmdlet workloads. Exchange and Security and Compliance accept a name
# for Identity. Teams keys every instance by Identity, lists policies as Tag:<Identity>, with a
# singleton as 'Global'.
$script:M365DSCWorkloadCmdletConventions = @{
    ExchangeOnline           = @{ IdentityTakesName = $true }
    SecurityComplianceCenter = @{ IdentityTakesName = $true }
    MicrosoftTeams           = @{ IdentityPrefix = 'Tag:'; SingletonIdentity = 'Global'; FilterDefault = '*' }
}

<#
.SYNOPSIS
    Discovers cmdlet and property information for the non-Graph workloads.

.DESCRIPTION
    Introspects the workload cmdlet (ExchangeOnline, MicrosoftTeams, SecurityComplianceCenter,
    PnP, PowerPlatforms) through Get-Command: the default parameter set supplies the property
    list, or the union of all sets when the cmdlet declares no default. Parameter help supplies
    the descriptions. A mandatory 'Identity' or 'Name', else the first mandatory parameter,
    becomes the primary key (Teams resources force 'Identity'). Returns cmdlet names plus ready property
    models - the same shape the Graph acquisition produces, so everything downstream is shared.

.PARAMETER CmdLetNoun
    Specifies the cmdlet noun, e.g. 'DistributionGroup'.

.PARAMETER CmdLetVerb
    Specifies the verb of the cmdlet whose parameters describe the resource, usually 'New' or 'Set'.

.PARAMETER Workload
    Specifies the workload the cmdlet belongs to.
#>
function Get-M365DSCGenericCmdletInfo
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $CmdLetNoun,

        [Parameter()]
        [System.String]
        $CmdLetVerb = 'New',

        [Parameter(Mandatory = $true)]
        [System.String]
        $Workload
    )

    $commonParameters = @(
        'Verbose', 'Debug', 'ErrorAction', 'WarningAction', 'InformationAction', 'ErrorVariable',
        'WarningVariable', 'InformationVariable', 'OutVariable', 'OutBuffer', 'PipelineVariable',
        'WhatIf', 'Confirm', 'ProgressAction', 'Break', 'HttpPipelineAppend', 'HttpPipelinePrepend',
        'Proxy', 'ProxyCredential', 'ProxyUseDefaultCredentials', 'Force', 'Instance', 'Body', 'InputObject',
        'PassThru', 'AsJob'
    )

    $cmdletName = "$CmdLetVerb-$CmdLetNoun"
    $cmdlet = Get-Command -Name $cmdletName -ErrorAction Stop

    $defaultParameterSet = $cmdlet.ParameterSets | Where-Object -FilterScript { $_.IsDefault }
    if ($null -eq $defaultParameterSet -and $cmdlet.ParameterSets.Count -eq 1)
    {
        $defaultParameterSet = $cmdlet.ParameterSets[0]
    }

    if ($null -ne $defaultParameterSet)
    {
        $parameters = @($defaultParameterSet.Parameters)
    }
    else
    {
        # Remote session proxies such as the Security & Compliance cmdlets declare no default set.
        $parameterSets = @($cmdlet.ParameterSets | Sort-Object -Property { $_.Name -ne 'Default' })
        $parameters = @($parameterSets.Parameters | Group-Object -Property Name | ForEach-Object -Process {
                [PSCustomObject]@{
                    Name          = $_.Name
                    ParameterType = $_.Group[0].ParameterType
                    IsMandatory   = $_.Count -eq $parameterSets.Count -and @($_.Group | Where-Object -FilterScript { -not $_.IsMandatory }).Count -eq 0
                }
            })
    }

    $parameters = @($parameters | Where-Object -FilterScript {
        $_.Name -notin $commonParameters -and -not $_.Name.StartsWith('MsftInternal')
    })

    $workloadConventions = $script:M365DSCWorkloadCmdletConventions[$Workload]

    $primaryKey = ''
    $identityParameter = $parameters | Where-Object -FilterScript { $_.Name -eq 'Identity' } | Select-Object -First 1
    $nameKeyParameter = $parameters | Where-Object -FilterScript { $_.IsMandatory -and $_.Name -in @('Identity', 'Name') } | Select-Object -First 1
    if ($null -ne $workloadConventions.IdentityPrefix -and $null -ne $identityParameter)
    {
        $primaryKey = 'Identity'
    }
    elseif ($null -ne $nameKeyParameter)
    {
        $primaryKey = $nameKeyParameter.Name
    }
    else
    {
        $firstMandatory = $parameters | Where-Object -FilterScript { $_.IsMandatory } | Select-Object -First 1
        if ($null -ne $firstMandatory)
        {
            $primaryKey = $firstMandatory.Name
        }
    }

    $models = @()
    $warnings = @()
    foreach ($parameter in $parameters)
    {
        # Descriptions come back as MamlDescription object arrays; flatten them to plain text.
        $description = ''
        $rawDescription = $null
        if ($null -ne $parameter.PSObject.Properties['Description'])
        {
            $rawDescription = $parameter.Description
        }
        if ($null -eq $rawDescription)
        {
            try
            {
                $rawDescription = (Get-Help -Name $cmdletName -Parameter $parameter.Name -ErrorAction SilentlyContinue).Description
            }
            catch
            {
                $rawDescription = $null
            }
        }
        if ($null -ne $rawDescription)
        {
            $description = (@($rawDescription | ForEach-Object {
                        if ($null -ne $_.PSObject.Properties['Text'])
                        {
                            $_.Text
                        }
                        else
                        {
                            [System.String] $_
                        }
                    }) -join ' ').Trim()
        }
        if ([System.String]::IsNullOrEmpty($description))
        {
            $description = "The $($parameter.Name) parameter of the $CmdLetNoun."
        }
        $description = ConvertTo-M365DSCPlainDescription -Description $description

        $isKey = $parameter.Name -eq $primaryKey

        $parameterType = Resolve-M365DSCParameterType -ParameterType $parameter.ParameterType `
            -CmdletName $cmdletName `
            -ParameterName $parameter.Name
        $isArray = $parameterType.IsArray
        $typeName = $parameterType.FullName
        if ($isArray)
        {
            $typeName = $parameterType.GetElementType().FullName
        }

        $enumValues = @()
        $elementType = $parameterType
        if ($isArray)
        {
            $elementType = $parameterType.GetElementType()
        }
        if ($elementType.IsEnum)
        {
            $enumValues = [System.String[]] [System.Enum]::GetNames($elementType)
        }
        elseif ($typeName -eq 'System.String' -and -not $isArray -and -not $isKey)
        {
            $enumValues = Get-M365DSCPossibleValue -Description $description
        }
        elseif ($typeName -notlike 'System.*' -or $typeName -in @('System.Object', 'System.Management.Automation.PSObject'))
        {
            $message = "Parameter '$($parameter.Name)' has type '$typeName' and is generated as a string. Model it as a complex type."
            Write-Warning -Message $message
            $warnings += $message
        }

        $models += New-M365DSCPropertyModel -Name $parameter.Name `
            -Type $typeName `
            -Description $description `
            -IsArray $isArray `
            -IsKey $isKey `
            -IsMandatory ($isKey -and $parameter.IsMandatory) `
            -EnumValues $enumValues
    }

    # Which cmdlets exist decides what Set() can do and what the tests mock.
    $result = @{
        Workload          = $Workload
        PrimaryKey        = $primaryKey
        Properties        = $models
        GetCmdlet         = "Get-$CmdLetNoun"
        NewCmdlet         = "New-$CmdLetNoun"
        UpdateCmdlet      = "Set-$CmdLetNoun"
        RemoveCmdlet      = "Remove-$CmdLetNoun"
        Warnings          = $warnings
        IdentityPrefix    = $workloadConventions.IdentityPrefix
        SingletonIdentity = $workloadConventions.SingletonIdentity
        FilterDefault     = $workloadConventions.FilterDefault
    }

    foreach ($operation in @('Get', 'New', 'Update', 'Remove'))
    {
        $verb = $operation
        if ($operation -eq 'Update')
        {
            $verb = 'Set'
        }

        $exists = $null -ne (Get-Command -Name "$verb-$CmdLetNoun" -ErrorAction SilentlyContinue)
        $result["Supports$operation"] = $exists
        if (-not $exists)
        {
            Write-Warning -Message "Cmdlet '$verb-$CmdLetNoun' does not exist; the generated $operation logic will need manual attention."
        }
    }

    # Whether GetExportInstances() can pass the -Filters entry the reverse engine collected. Also decides
    # whether the class declares the export-only $Filter property that the engine probes for.
    $getCommand = Get-Command -Name "Get-$CmdLetNoun" -ErrorAction SilentlyContinue
    $result.FilterParameterName = $null
    foreach ($filterParameterName in @('Filter', 'NameFilter'))
    {
        if ($null -ne $getCommand -and $getCommand.Parameters.ContainsKey($filterParameterName))
        {
            $result.FilterParameterName = $filterParameterName
            break
        }
    }
    $result.SupportsFilter = $null -ne $result.FilterParameterName

    # Teams list cmdlets return one page per call and need -First/-Skip to enumerate everything.
    $result.SupportsPaging = $null -ne $getCommand -and
        $getCommand.Parameters.ContainsKey('First') -and
        $getCommand.Parameters.ContainsKey('Skip')

    # Key parameter of the Get cmdlet, for the Get() lookup.
    $getKeys = @(Get-M365DSCCmdletKeyParameter -CmdletName "Get-$CmdLetNoun" -ParameterSetNames @('Identity', 'Default'))
    $result.GetKeyParameters = $getKeys
    $result.GetLookup = Get-M365DSCGenericLookup -GetCommand $getCommand `
        -PrimaryKey $primaryKey `
        -IdentityTakesName:($workloadConventions.IdentityTakesName -eq $true) `
        -FilterParameterName $result.FilterParameterName

    # Remove() passes the service object's own values, so only the parameter names are needed.
    $removeCommand = Get-Command -Name "Remove-$CmdLetNoun" -ErrorAction SilentlyContinue
    $result.RemoveKeyParameters = @(Get-M365DSCMandatoryParameterName -Command $removeCommand)
    $result.RemoveSupportsConfirm = $null -ne $removeCommand -and $removeCommand.Parameters.ContainsKey('Confirm')

    # Update() drops what the Set cmdlet does not accept, such as the key or create-only values.
    $updateCommand = Get-Command -Name "Set-$CmdLetNoun" -ErrorAction SilentlyContinue
    $result.UpdateParameterNames = @()
    if ($null -ne $updateCommand)
    {
        $result.UpdateParameterNames = @($updateCommand.Parameters.Keys)
    }

    return $result
}

<#
.SYNOPSIS
    Decides how Get() finds the instance of a non-Graph resource from its primary key.

.DESCRIPTION
    Returns Mode (Direct, NameFilter, List or None) and the Get parameter that receives the key.
    For a workload whose Get cmdlet accepts a name for Identity, it passes the key to Identity.

.PARAMETER GetCommand
    Specifies the Get cmdlet, or $null when it does not exist.

.PARAMETER PrimaryKey
    Specifies the primary key of the resource.

.PARAMETER IdentityTakesName
    Indicates that the Get cmdlet accepts a name for Identity.

.PARAMETER FilterParameterName
    Specifies the filter parameter of the Get cmdlet, if any.
#>
function Get-M365DSCGenericLookup
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter()]
        [System.Management.Automation.CommandInfo]
        $GetCommand,

        [Parameter()]
        [System.String]
        $PrimaryKey,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $IdentityTakesName,

        [Parameter()]
        [System.String]
        $FilterParameterName
    )

    if ($null -eq $GetCommand)
    {
        return @{ Mode = 'None'; Parameter = $null }
    }

    if (-not [System.String]::IsNullOrEmpty($PrimaryKey) -and $GetCommand.Parameters.ContainsKey($PrimaryKey))
    {
        return @{ Mode = 'Direct'; Parameter = $PrimaryKey }
    }

    if ($FilterParameterName -eq 'NameFilter')
    {
        return @{ Mode = 'NameFilter'; Parameter = 'NameFilter' }
    }

    if ($IdentityTakesName -and $GetCommand.Parameters.ContainsKey('Identity'))
    {
        return @{ Mode = 'Direct'; Parameter = 'Identity' }
    }

    return @{ Mode = 'List'; Parameter = $null }
}

<#
.SYNOPSIS
    Resolves the type a cmdlet parameter has in a configuration.

.DESCRIPTION
    Nullable[T] becomes T and PSListModifier[T] becomes T[]. The ConfigAPI wrappers declare list
    parameters as System.Object, with their help text deciding the type.

.PARAMETER ParameterType
    Specifies the declared parameter type.

.PARAMETER CmdletName
    Specifies the cmdlet that declares the parameter.

.PARAMETER ParameterName
    Specifies the parameter name.

.OUTPUTS
    The resolved type, or the declared type when nothing applies.
#>
function Resolve-M365DSCParameterType
{
    [CmdletBinding()]
    [OutputType([System.Type])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Type]
        $ParameterType,

        [Parameter(Mandatory = $true)]
        [System.String]
        $CmdletName,

        [Parameter(Mandatory = $true)]
        [System.String]
        $ParameterName
    )

    $underlyingType = [System.Nullable]::GetUnderlyingType($ParameterType)
    if ($null -ne $underlyingType)
    {
        return $underlyingType
    }

    if ($ParameterType.IsGenericType -and $ParameterType.GetGenericTypeDefinition() -eq [System.Management.Automation.PSListModifier`1])
    {
        return $ParameterType.GetGenericArguments()[0].MakeArrayType()
    }

    if ($ParameterType -in @([System.Object], [System.Management.Automation.PSObject]))
    {
        $helpTypeName = (Get-Help -Name $CmdletName -Parameter $ParameterName -ErrorAction SilentlyContinue).type.name

        if ($helpTypeName -in @('PSListModifier', 'List', 'System.Collections.Generic.List'))
        {
            return [System.String[]]
        }

        if ($helpTypeName -in @('String', 'System.String'))
        {
            return [System.String]
        }
    }

    return $ParameterType
}

$script:M365DSCPossibleValuePattern = '(?i)\b(?:possible|supported|allowed|valid)\s+values(?:\s+are)?\s*:?\s*(?<list>.+?)(?=\.(?:\s|$)|\s+When\s|$)|\bValues?:\s*(?<list>.+?)(?=\.(?:\s|$)|$)'

<#
.SYNOPSIS
    Reads the allowed values of a string parameter from its help text.

.DESCRIPTION
    Help lists the values in prose, for example 'Possible values are: Enabled, Disabled' or
    'Supported values: Disabled | Monitor'. Only a list of at least two plain words counts.

.PARAMETER Description
    Specifies the plain parameter description.

.OUTPUTS
    The allowed values, or an empty array when the help text lists none.
#>
function Get-M365DSCPossibleValue
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter()]
        [AllowEmptyString()]
        [System.String]
        $Description
    )

    $listMatch = [System.Text.RegularExpressions.Regex]::Match($Description, $script:M365DSCPossibleValuePattern)
    if (-not $listMatch.Success)
    {
        return [System.String[]] @()
    }

    $values = @([System.Text.RegularExpressions.Regex]::Split($listMatch.Groups['list'].Value, '\s*(?:,|\||\band\b|\bor\b)\s*') |
            ForEach-Object -Process { $_.Trim(' ', "'", '`', '"') } |
            Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) })

    $invalidValues = @($values | Where-Object -FilterScript { $_ -notmatch '^[A-Za-z][A-Za-z0-9]*$' })
    if ($values.Count -lt 2 -or $invalidValues.Count -gt 0)
    {
        return [System.String[]] @()
    }

    return [System.String[]] $values
}

<#
.SYNOPSIS
    Returns the mandatory parameter names of a cmdlet's default parameter set.

.PARAMETER Command
    Specifies the cmdlet, or $null when it does not exist.
#>
function Get-M365DSCMandatoryParameterName
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter()]
        [System.Management.Automation.CommandInfo]
        $Command
    )

    if ($null -eq $Command)
    {
        return [System.String[]] @()
    }

    $parameterSet = $Command.ParameterSets | Where-Object -FilterScript { $_.IsDefault } | Select-Object -First 1
    if ($null -eq $parameterSet)
    {
        $parameterSet = $Command.ParameterSets | Select-Object -First 1
    }

    return [System.String[]] @($parameterSet.Parameters | Where-Object -FilterScript { $_.IsMandatory } | ForEach-Object -Process { $_.Name })
}

<#
.SYNOPSIS
    Turns cmdlet help text into a plain one-line property description.

.DESCRIPTION
    Strips callouts, links and code marks, and turns PARAMVALUE, list items and allowed values into
    sentences.

.PARAMETER Description
    Specifies the raw help text.
#>
function ConvertTo-M365DSCPlainDescription
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter()]
        [System.String]
        $Description
    )

    if ([System.String]::IsNullOrEmpty($Description))
    {
        return ''
    }

    $result = $Description.Replace('"', "'")
    $result = $result -replace '`', ''
    $result = $result -replace '>\s*\[!(NOTE|IMPORTANT|WARNING|TIP|CAUTION)\]', ''
    $result = $result -replace '\s*\(https?://[^)\s]*\)\s*', ' '
    $result = [System.Text.RegularExpressions.Regex]::Replace($result, 'PARAMVALUE:\s*([^.]+?)\s*(\.|$)', {
            param($match)
            $values = @($match.Groups[1].Value -split '\s*\|\s*' | Where-Object -FilterScript { -not [System.String]::IsNullOrWhiteSpace($_) })
            'Possible values are: ' + ($values -join ', ') + '.'
        })
    $result = $result -replace '(^|\s)>\s', '$1'
    $result = ($result -replace '\s+', ' ').Trim()
    $result = $result -replace '^Applicable: Microsoft Teams ', ''
    $result = $result -replace '^This (?:parameter|property|setting) specifies', 'Specifies'

    foreach ($listMarker in @('\s+\d+\.\s+(?=\S)', '\s+-\s+(?=\S)'))
    {
        $segments = @([System.Text.RegularExpressions.Regex]::Split($result, $listMarker))
        if ($segments.Count -lt 3)
        {
            continue
        }

        $sentences = for ($index = 0; $index -lt $segments.Count; $index++)
        {
            $sentence = $segments[$index].Trim()
            if ([System.String]::IsNullOrEmpty($sentence))
            {
                continue
            }

            if ($index -gt 0 -and $sentence -notmatch '[.!?]$')
            {
                $sentence += '.'
            }

            $sentence
        }
        $result = $sentences -join ' '
    }

    $possibleValues = Get-M365DSCPossibleValue -Description $result
    if ($possibleValues.Count -gt 0)
    {
        $listMatch = [System.Text.RegularExpressions.Regex]::Match($result, $script:M365DSCPossibleValuePattern)
        $remainder = $result.Substring($listMatch.Index + $listMatch.Length)
        $sentence = "Possible values are: $($possibleValues -join ', ')"
        if (-not [System.String]::IsNullOrWhiteSpace($remainder) -and $remainder -notmatch '^\s*\.')
        {
            $sentence += '.'
        }
        $result = ($result.Substring(0, $listMatch.Index) + $sentence + $remainder).Trim()
    }

    return $result
}
