if (-not ([System.Management.Automation.PSTypeName]'WikiExampleBlockType').Type)
{
    $typeDefinition = @'
    public enum WikiExampleBlockType
    {
        None,
        PSScriptInfo,
        Configuration,
        ExampleCommentHeader
    }
'@
    Add-Type -TypeDefinition $typeDefinition
}

<#
.Description
Get-DscResourceSchemaPropertyContent is used to generate the parameter content
for the wiki page.

.Parameter Property
The parameter definitions of a class, as returned in the Parameters property of
an entry in SchemaDefinition.json.

.Parameter UseMarkdown
If certain text should be output as markdown, for example values of the
hashtable property ValueMap.

.Example
$content = Get-DscResourceSchemaPropertyContent -Property @(
        [PSCustomObject] @{
            Name        = 'StringProperty'
            CIMType     = 'String'
            Option      = 'Key'
            Description = 'Any description'
            ValueMap    = $null
        }
    )

Returns the parameter content based on the passed array of parameter metadata.

.Functionality
Internal,Hidden
#>
function Get-DscResourceSchemaPropertyContent
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.Object[]]
        $Property,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $UseMarkdown
    )

    $stringArray = [System.String[]] @()

    $stringArray += '| Parameter | Attribute | DataType | Description | Allowed Values |'
    $stringArray += '| --- | --- | --- | --- | --- |'

    foreach ($currentProperty in $Property)
    {
        $dataType = $currentProperty.CIMType -replace 'MSFT_Credential', 'PSCredential'

        $propertyLine = "| **$($currentProperty.Name)** " + `
            "| $($currentProperty.Option) " + `
            "| $dataType |"

        if (-not [System.String]::IsNullOrEmpty($currentProperty.Description))
        {
            $description = $currentProperty.Description
            $description = $description.Replace('<', '&lt;').Replace('>', '&gt;')
            $propertyLine += ' ' + $description
        }

        $propertyLine += ' |'

        if (-not [System.String]::IsNullOrEmpty($currentProperty.ValueMap))
        {
            $valueMap = $currentProperty.ValueMap

            if ($UseMarkdown.IsPresent)
            {
                $valueMap = $valueMap | ForEach-Object -Process {
                    '`{0}`' -f $_
                }
            }

            $propertyLine += ' ' + ($valueMap -join ', ')
        }

        $propertyLine += ' |'

        $stringArray += $propertyLine
    }

    return (, $stringArray)
}

<#
.Description
The function will read the example PS1 file and convert the
help header into the description text for the example. It will
also surround the example configuration with code marks to
indication it is powershell code.

.Parameter ExamplePath
The path to the example file.

.Parameter ExampleNumber
The (order) number of the example.

.Example
Get-DscResourceWikiExampleContent -ExamplePath 'C:\repos\NetworkingDsc\Examples\Resources\DhcpClient\1-DhcpClient_EnableDHCP.ps1' -ExampleNumber 1

Reads the content of 'C:\repos\NetworkingDsc\Examples\Resources\DhcpClient\1-DhcpClient_EnableDHCP.ps1'
and converts it to markdown in preparation for being added to a resource wiki page.

.Functionality
Internal,Hidden
#>

function Get-DscResourceWikiExampleContent
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ExamplePath,

        [Parameter(Mandatory = $true)]
        [System.Int32]
        $ExampleNumber
    )

    $exampleContent = Get-Content -Path $ExamplePath

    # Use a string builder to assemble the example description and code
    $exampleDescriptionStringBuilder = New-Object -TypeName System.Text.StringBuilder
    $exampleCodeStringBuilder = New-Object -TypeName System.Text.StringBuilder

    <#
        Step through each line in the source example and determine
        the content and act accordingly:
        \<#PSScriptInfo...#\> - Drop block
        \#Requires - Drop Line
        \<#...#\> - Drop .EXAMPLE, .SYNOPSIS and .DESCRIPTION but include all other lines
        Configuration ... - Include entire block until EOF
    #>
    $blockType = [WikiExampleBlockType]::None

    foreach ($exampleLine in $exampleContent)
    {
        Write-Debug -Message ('Processing Line: {0}' -f $exampleLine)

        # Determine the behavior based on the current block type
        switch ($blockType.ToString())
        {
            'PSScriptInfo'
            {
                Write-Debug -Message 'PSScriptInfo Block Processing'

                # Exclude PSScriptInfo block from any output
                if ($exampleLine -eq '#>')
                {
                    Write-Debug -Message 'PSScriptInfo Block Ended'

                    # End of the PSScriptInfo block
                    $blockType = [WikiExampleBlockType]::None
                }
            }

            'Configuration'
            {
                Write-Debug -Message 'Configuration Block Processing'

                # Include all lines in the configuration block in the code output
                $null = $exampleCodeStringBuilder.AppendLine($exampleLine)
            }

            'ExampleCommentHeader'
            {
                Write-Debug -Message 'ExampleCommentHeader Block Processing'

                # Include all lines in Example Comment Header block except for headers
                $exampleLine = $exampleLine.TrimStart()

                if ($exampleLine -notin ('.SYNOPSIS', '.DESCRIPTION', '.EXAMPLE', '#>'))
                {
                    # Not a header so add this to the output
                    $null = $exampleDescriptionStringBuilder.AppendLine($exampleLine)
                }

                if ($exampleLine -eq '#>')
                {
                    Write-Debug -Message 'ExampleCommentHeader Block Ended'

                    # End of the Example Comment Header block
                    $blockType = [WikiExampleBlockType]::None
                }
            }

            default
            {
                Write-Debug -Message 'Not Currently Processing Block'

                # Check the current line
                if ($exampleLine.TrimStart() -eq '<#PSScriptInfo')
                {
                    Write-Debug -Message 'PSScriptInfo Block Started'

                    $blockType = [WikiExampleBlockType]::PSScriptInfo
                }
                elseif ($exampleLine -match 'Configuration')
                {
                    Write-Debug -Message 'Configuration Block Started'

                    $null = $exampleCodeStringBuilder.AppendLine($exampleLine)
                    $blockType = [WikiExampleBlockType]::Configuration
                }
                elseif ($exampleLine.TrimStart() -eq '<#')
                {
                    Write-Debug -Message 'ExampleCommentHeader Block Started'

                    $blockType = [WikiExampleBlockType]::ExampleCommentHeader
                }
            }
        }
    }

    # Assemble the final output
    $null = $exampleStringBuilder = New-Object -TypeName System.Text.StringBuilder
    $null = $exampleStringBuilder.AppendLine("### Example $ExampleNumber")
    $null = $exampleStringBuilder.AppendLine()
    $null = $exampleStringBuilder.AppendLine($exampleDescriptionStringBuilder)
    $null = $exampleStringBuilder.AppendLine('```powershell')
    $null = $exampleStringBuilder.Append($exampleCodeStringBuilder)
    $null = $exampleStringBuilder.Append('```')

    # ALways return CRLF as line endings to work cross platform.
    return ($exampleStringBuilder.ToString() -replace '\r?\n', "`r`n")
}

<#
.Description
Get-M365DSCSchemaDefinition reads SchemaDefinition.json and returns a hashtable
that maps the name of every resource and complex type to its schema entry.

.Parameter SourcePath
The path to the root of the DSC resource module, where SchemaDefinition.json is
located.

.Example
$schema = Get-M365DSCSchemaDefinition -SourcePath C:\repos\Microsoft365DSC\Modules\Microsoft365DSC

This example reads the schema of every class in the module.

.Functionality
Internal,Hidden
#>
function Get-M365DSCSchemaDefinition
{
    [CmdletBinding()]
    [OutputType([System.Collections.Hashtable])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $SourcePath
    )

    $schemaPath = Join-Path -Path $SourcePath -ChildPath 'SchemaDefinition.json'

    if ((Test-Path -Path $schemaPath) -eq $false)
    {
        throw "Schema definition '$schemaPath' not found. Build the module before generating the documentation."
    }

    $schema = @{}

    foreach ($class in (Get-Content -Path $schemaPath -Raw | ConvertFrom-Json))
    {
        $schema[$class.ClassName] = $class
    }

    return $schema
}

<#
.DESCRIPTION
    Get-DscResourceEmbeddedClass returns the schema of every complex type a class
    embeds, including the ones that are only reachable through another complex type.

.PARAMETER ClassName
    The name of the class whose embedded complex types should be returned.

.PARAMETER Schema
    The hashtable of class schemas returned by Get-M365DSCSchemaDefinition.

.EXAMPLE
    PS> $embeddedClasses = Get-DscResourceEmbeddedClass -ClassName 'MSFT_AADGroup' -Schema $schema

This example returns the complex types embedded in the AADGroup resource.

.FUNCTIONALITY
    Internal,Hidden
#>
function Get-DscResourceEmbeddedClass
{
    [CmdletBinding()]
    [OutputType([System.Object[]])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ClassName,

        [Parameter(Mandatory = $true)]
        [System.Collections.Hashtable]
        $Schema
    )

    $embeddedClasses = @()
    $visited = [System.Collections.Generic.HashSet[String]]::new()
    $pending = [System.Collections.Generic.Queue[String]]::new()

    $null = $visited.Add($ClassName)
    $pending.Enqueue($ClassName)

    while ($pending.Count -gt 0)
    {
        $currentClassName = $pending.Dequeue()

        foreach ($parameter in $Schema[$currentClassName].Parameters)
        {
            $embeddedName = $parameter.CIMType -replace '\[\]$'

            if ($embeddedName -notlike 'MSFT_*' -or $embeddedName -eq 'MSFT_Credential')
            {
                continue
            }

            if ($visited.Add($embeddedName) -eq $false)
            {
                continue
            }

            if ($Schema.ContainsKey($embeddedName) -eq $false)
            {
                Write-Warning -Message ("Complex type '{0}' of class '{1}' is missing from the schema definition." -f $embeddedName, $currentClassName)
                continue
            }

            $embeddedClasses += $Schema[$embeddedName]
            $pending.Enqueue($embeddedName)
        }
    }

    return $embeddedClasses
}

<#
.DESCRIPTION
    Get-ResourceExampleAsMarkdown gathers all examples for a resource and returns
    them as string build object in markdown format.

.PARAMETER Path
    The path to the source folder, the path will be recursively searched for *.ps1
    files. All found files will be assumed that they are examples and that
    documentation should be generated for them.

.EXAMPLE
    PS> $examplesMarkdown = Get-ResourceExampleAsMarkdown -Path 'c:\MyProject\source\Examples\Resources\MyResourceName'

    This example fetches all examples from the folder 'c:\MyProject\source\Examples\Resources\MyResourceName'
    and returns them as a single string in markdown format.

.FUNCTIONALITY
    Internal,Hidden
#>
function Get-ResourceExampleAsMarkdown
{
    [CmdletBinding()]
    [OutputType([System.Text.StringBuilder])]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $Path
    )

    $filePath = Join-Path -Path $Path -ChildPath '*.ps1'

    $exampleFiles = @(Get-ChildItem -Path $filePath -File -Recurse -ErrorAction 'SilentlyContinue')

    if ($exampleFiles.Count -gt 0)
    {
        $outputExampleMarkDown = New-Object -TypeName 'System.Text.StringBuilder'

        Write-Verbose -Message ('Found {0} examples.' -f $exampleFiles.Count)

        $null = $outputExampleMarkDown.AppendLine('## Examples')

        $exampleCount = 1

        foreach ($exampleFile in $exampleFiles)
        {
            $exampleContent = Get-DscResourceWikiExampleContent `
                -ExamplePath $exampleFile.FullName `
                -ExampleNumber ($exampleCount++)

            $null = $outputExampleMarkDown.AppendLine()
            $null = $outputExampleMarkDown.AppendLine($exampleContent)
        }
    }
    else
    {
        Write-Warning -Message 'No Example files found.'
    }

    return $outputExampleMarkDown
}

<#
.DESCRIPTION
    Formats a permission list from a resource settings file as a comma-separated string.

.PARAMETER List
    The roles, role groups or permission objects to format.

.PARAMETER ByName
    Uses the 'name' property of each entry, as used by the Graph style permission objects.

.OUTPUTS
    The joined names, or 'None' when the list is empty.

.FUNCTIONALITY
    Internal
#>
function Format-M365DSCPermissionList
{
    [CmdletBinding()]
    [OutputType([System.String])]
    param
    (
        [Parameter()]
        [AllowNull()]
        [System.Object]
        $List,

        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $ByName
    )

    $items = @($List)
    if ($ByName)
    {
        $items = @($items.name)
    }

    $items = @($items | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) })
    if ($items.Count -eq 0)
    {
        return 'None'
    }

    return $items -join ', '
}

<#
.DESCRIPTION
    The New-DscClassResourceWikiPage cmdlet will review all of the class-based resources
    described in SchemaDefinition.json in a specified module directory and will output
    the Markdown files to the specified directory. These help files include details on
    the property types for each resource, as well as a text description and examples
    where they exist.

.PARAMETER OutputPath
    Where should the files be saved to.

.PARAMETER SourcePath
    The path to the root of the DSC resource module (where the PSD1 file is found,
    not the folder for and individual DSC resource).

.EXAMPLE
    PS> New-DscClassResourceWikiPage `
        -SourcePath C:\repos\MyResource\source `
        -OutputPath C:\repos\MyResource\output\WikiContent

    This example shows how to generate wiki documentation for a specific module.

.FUNCTIONALITY
    Internal,Hidden
#>
function New-DscClassResourceWikiPage
{
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '')]
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $OutputPath,

        [Parameter(Mandatory = $true)]
        [System.String]
        $SourcePath
    )

    $schema = Get-M365DSCSchemaDefinition -SourcePath $SourcePath

    $resourcesPath = Join-Path -Path $SourcePath -ChildPath 'DscResources'
    $resourceFolders = @(Get-ChildItem -Path $resourcesPath -Directory -Filter 'MSFT_*')

    Write-Verbose -Message ("Found {0} resources in path '{1}'." -f $resourceFolders.Count, $resourcesPath)

    foreach ($resourceFolder in $resourceFolders)
    {
        $dscResourceName = $resourceFolder.Name
        $resourceName = $dscResourceName -replace '^MSFT_'

        if ($schema.ContainsKey($dscResourceName) -eq $false)
        {
            Write-Warning -Message ("No schema definition found for '{0}', skipping." -f $resourceName)
            continue
        }

        $resourceSchema = $schema[$dscResourceName]

        [System.Array] $readmeFile = Get-ChildItem -Path $resourceFolder.FullName |
            Where-Object -FilterScript {
                $_.Name -like 'readme.md'
            }

        if ($readmeFile.Count -eq 1)
        {
            Write-Verbose -Message ("Generating wiki page for '{0}'." -f $resourceName)

            $output = New-Object -TypeName System.Text.StringBuilder

            $null = $output.AppendLine("# $resourceName")
            $null = $output.AppendLine('')
            $null = $output.AppendLine('## Parameters')
            $null = $output.AppendLine('')

            $propertyContent = Get-DscResourceSchemaPropertyContent -Property $resourceSchema.Parameters -UseMarkdown

            foreach ($line in $propertyContent)
            {
                $null = $output.AppendLine($line)
            }

            $embeddedSchemas = @(Get-DscResourceEmbeddedClass -ClassName $dscResourceName -Schema $schema)

            if ($embeddedSchemas.Count -gt 0)
            {
                $null = $output.AppendLine()
                $null = $output.AppendLine("## Embedded Instances")
            }

            foreach ($embeddedSchema in $embeddedSchemas)
            {
                $null = $output.AppendLine()
                $null = $output.AppendLine("### $($embeddedSchema.ClassName)")
                $null = $output.AppendLine('')
                $null = $output.AppendLine('#### Parameters')
                $null = $output.AppendLine('')

                $propertyContent = Get-DscResourceSchemaPropertyContent -Property $embeddedSchema.Parameters -UseMarkdown

                foreach ($line in $propertyContent)
                {
                    $null = $output.AppendLine($line)
                }
            }

            $descriptionContent = Get-Content -Path $readmeFile.FullName -Raw

            # Removing first two lines with resource name, which will else be added in the middle of the page
            $descriptionContent = $descriptionContent -replace "^\s*#\s+.+\r?\n\r?\n", ''
            $null = $output.AppendLine()
            $null = $output.AppendLine($descriptionContent)

            # Add required permissions information
            $settingsJson = Get-M365DSCResourceSetting -ResourceName $resourceName

            $permissionsContent = New-Object -TypeName System.Text.StringBuilder

            if ($null -ne $settingsJson)
            {
                $null = $permissionsContent.AppendLine('## Permissions')

                if ($null -ne $settingsJson.roles)
                {
                    $null = $permissionsContent.AppendLine()
                    $null = $permissionsContent.AppendLine('### Microsoft Entra ID roles')
                    $null = $permissionsContent.AppendLine()
                    $null = $permissionsContent.AppendLine('This resource requires the following Microsoft Entra ID roles:')
                    $null = $permissionsContent.AppendLine()
                    $null = $permissionsContent.AppendLine('* **Read**')
                    $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.roles.read)")
                    $null = $permissionsContent.AppendLine('* **Update**')
                    $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.roles.update)")
                }

                # Entries with required roles or role groups list the roles, all other entries list the API permissions
                $permissionNames = @($settingsJson.permissions.psobject.properties.Name)
                $workloads = @($permissionNames | Where-Object -FilterScript {
                        $null -ne $settingsJson.permissions.$_.requiredRoles -or $null -ne $settingsJson.permissions.$_.requiredRoleGroups
                    })
                foreach ($workload in $workloads)
                {
                    $workloadNameUpper = $workload.Substring(0, 1).ToUpper() + $workload.Substring(1, $workload.Length - 1)
                    $null = $permissionsContent.AppendLine()
                    $null = $permissionsContent.AppendLine("### $workloadNameUpper")
                    $null = $permissionsContent.AppendLine()
                    $null = $permissionsContent.AppendLine("To authenticate with Microsoft $workloadNameUpper, this resource requires the following permissions:")
                    if ($null -ne $settingsJson.permissions.$workload.requiredRoles)
                    {
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('#### Roles')
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('* **Read**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$workload.requiredroles.read)")
                        $null = $permissionsContent.AppendLine('* **Update**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$workload.requiredroles.update)")
                    }
                    if ($null -ne $settingsJson.permissions.$workload.requiredRoleGroups)
                    {
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('#### Role Groups')
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('* **Read**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$workload.requiredrolegroups.read)")
                        $null = $permissionsContent.AppendLine('* **Update**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$workload.requiredrolegroups.update)")
                    }
                }

                $otherApis = $permissionNames | Where-Object -FilterScript { $_ -notin $workloads }
                foreach ($otherApi in $otherApis)
                {
                    $otherApiUpper = $otherApi.Substring(0, 1).ToUpper() + $otherApi.Substring(1, $otherApi.Length - 1)
                    if ($null -ne $settingsJson.permissions.$otherapi)
                    {
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine("### $otherApiUpper")
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine("To authenticate with the $otherApiUpper API, this resource requires the following permissions:")
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('#### Delegated permissions')
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('* **Read**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$otherApi.delegated.read -ByName)")

                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('* **Update**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$otherApi.delegated.update -ByName)")

                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('#### Application permissions')
                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('* **Read**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$otherApi.application.read -ByName)")

                        $null = $permissionsContent.AppendLine()
                        $null = $permissionsContent.AppendLine('* **Update**')
                        $null = $permissionsContent.AppendLine("  * $(Format-M365DSCPermissionList -List $settingsJson.permissions.$otherApi.application.update -ByName)")
                    }
                }
            }
            else
            {
                $null = $permissionsContent.AppendLine()
                $null = $permissionsContent.AppendLine('No permission information available')
            }

            $null = $output.AppendLine($permissionsContent)

            # Adding examples
            $examplesPath = Join-Path -Path $SourcePath -ChildPath ('../../Examples/Resources/{0}' -f $resourceName)

            $examplesOutput = Get-ResourceExampleAsMarkdown -Path $examplesPath

            if ($examplesOutput.Length -gt 0)
            {
                $null = $output.Append($examplesOutput)
            }

            $outputFileName = "$resourceName.md"
            $savePath = Join-Path -Path $OutputPath -ChildPath $outputFileName

            Write-Verbose -Message ("Outputting wiki page to '{0}'." -f $savePath)

            $null = Out-File `
                -InputObject ($output.ToString() -replace '\r?\n', "`r`n") `
                -FilePath $savePath `
                -Encoding utf8 `
                -NoNewline
        }
        elseif ($readmeFile.Count -gt 1)
        {
            Write-Warning -Message ("{1} README.md description files found for '{0}', skipping." -f $resourceName, $readmeFile.Count)
        }
        else
        {
            Write-Warning -Message ("No README.md description file found for '{0}', skipping." -f $resourceName)
        }
    }
}

<#
.DESCRIPTION
    The Update-M365DSCResourceDocumentationPage cmdlet builds a Markdown page for each
    MSFT_* resource under <SourcePath>/DscResources from its SchemaDefinition.json,
    readme.md, settings.json and examples. The pages are written to
    docs/docs/resources/<workload> of the repository that contains the loaded module.

.PARAMETER SourcePath
    The path to the root of the DSC resource module (where the PSD1 file is found,
    not the folder for an individual DSC resource).

.PARAMETER Force
    Has no effect. Existing pages are always overwritten.

.EXAMPLE
    PS> Update-M365DSCResourceDocumentationPage `
        -SourcePath C:\repos\MyResource\source

    This example shows how to generate wiki documentation for a specific module.

.FUNCTIONALITY
    Internal
#>
function Update-M365DSCResourceDocumentationPage
{
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSReviewUnusedParameter', '')]
    [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '')]
    [CmdletBinding()]
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $SourcePath,

        # TODO: Remove during the next breaking change release
        [Parameter()]
        [System.Management.Automation.SwitchParameter]
        $Force
    )

    Write-Output -InputObject 'Generating Resource Documentation pages'

    $tempPath = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ("ResourceMarkdown_$([System.Guid]::NewGuid())")
    $null = New-Item -Path $tempPath -ItemType 'Directory'

    try
    {
        $newDscClassResourceWikiPageParameters = @{
            OutputPath = $tempPath
            SourcePath = $SourcePath
        }

        New-DscClassResourceWikiPage @newDscClassResourceWikiPageParameters

        $resourceDocsRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../docs/docs/resources'

        Write-Output -InputObject '  - Moving generated pages to the Docs folder'

        $files = Get-ChildItem -Path $tempPath
        foreach ($file in $files)
        {
            switch -Wildcard ($file.BaseName)
            {
                'AAD*'
                {
                    $targetFolder = 'azure-ad'
                }
                'ADO*'
                {
                    $targetFolder = 'azure-devops'
                }
                'Azure*'
                {
                    $targetFolder = 'azure'
                }
                'Commerce*'
                {
                    $targetFolder = 'commerce'
                }
                'Defender*'
                {
                    $targetFolder = 'defender'
                }
                'EXO*'
                {
                    $targetFolder = 'exchange'
                }
                'Fabric*'
                {
                    $targetFolder = 'fabric'
                }
                'Intune*'
                {
                    $targetFolder = 'intune'
                }
                'M365DSC*'
                {
                    $targetFolder = 'general'
                }
                'O365*'
                {
                    $targetFolder = 'office365'
                }
                'OD*'
                {
                    $targetFolder = 'onedrive'
                }
                'Places*'
                {
                    $targetFolder = 'places'
                }
                'Planner*'
                {
                    $targetFolder = 'planner'
                }
                'PP*'
                {
                    $targetFolder = 'power-platform'
                }
                'SC*'
                {
                    $targetFolder = 'security-compliance'
                }
                'Sentinel*'
                {
                    $targetFolder = 'sentinel'
                }
                'SH*'
                {
                    $targetFolder = 'services-hub'
                }
                'SPO*'
                {
                    $targetFolder = 'sharepoint'
                }
                'Teams*'
                {
                    $targetFolder = 'teams'
                }
                'Viva*'
                {
                    $targetFolder = 'viva'
                }
                default
                {
                    throw "Unknown resource prefix for file '$($file.Name)'. Cannot determine target folder."
                }
            }
            $destinationFolder = Join-Path -Path $resourceDocsRoot -ChildPath $targetFolder
            if ((Test-Path -Path $destinationFolder) -eq $false)
            {
                $null = New-Item -Path $destinationFolder -ItemType 'Directory'
            }
            Move-Item -Path $file.FullName -Destination $destinationFolder -Force
        }
    }
    finally
    {
        Remove-Item -Path $tempPath -Recurse -Force -Confirm:$false -ErrorAction SilentlyContinue
    }

    Write-Output -InputObject 'Generation of Resource Documentation pages completed'
}

<#
.SYNOPSIS
    Generates Markdown documentation for public Microsoft365DSC cmdlets.

.DESCRIPTION
    Reads module help and command metadata, then creates per-cmdlet Markdown files in the docs cmdlets folder.

.FUNCTIONALITY
    Internal
#>
function New-M365DSCCmdletDocumentation
{
    param()

    $cmdletDocsRoot = Join-Path -Path $PSScriptRoot -ChildPath '../../../docs/docs/user-guide/cmdlets'

    if ((Test-Path -Path $cmdletDocsRoot) -eq $false)
    {
        $null = New-Item -Path $cmdletDocsRoot -ItemType Directory
    }

    $filesInFolder = Get-ChildItem -Path $cmdletDocsRoot
    if ($filesInFolder.Count -ne 0)
    {
        Remove-Item -Path $filesInFolder.FullName -Confirm:$false
    }

    Write-Host -Object ' '
    Write-Host -Object 'Creating Markdown documentation for M365DSC cmdlets:' -ForegroundColor Gray

    $counter = 0
    foreach ($command in (Get-Module Microsoft365DSC).ExportedCommands.GetEnumerator())
    {
        $commandName = $command.Key
        $helpInfo = Get-Help $commandName
        $functionality = $helpInfo.Functionality -split ', '
        if ('Public' -in $functionality)
        {
            Write-Host -Object "  * $commandName " -ForegroundColor Gray -NoNewline

            $output = New-Object -TypeName System.Text.StringBuilder

            $null = $output.AppendLine("# $($commandName)")
            $null = $output.AppendLine()

            if ($helpInfo.description.Count -ne 0)
            {
                $null = $output.AppendLine('## Description')
                $null = $output.AppendLine()
                $null = $output.AppendLine($helpInfo.Description[0].Text)
                $null = $output.AppendLine()
            }

            $cmd = Get-Command -Name $commandName
            if ([System.String]::IsNullOrEmpty($cmd.OutputType) -eq $false)
            {
                $null = $output.AppendLine('## Output')
                $null = $output.AppendLine()
                $null = $output.AppendLine('This function outputs information as the following type:')
                $null = $output.AppendLine("**$($cmd.OutputType)**")
                $null = $output.AppendLine()
            }
            else
            {
                $null = $output.AppendLine('## Output')
                $null = $output.AppendLine()
                $null = $output.AppendLine('This function does not generate any output.')
                $null = $output.AppendLine()
            }

            $ast = $cmd.ScriptBlock.Ast
            $parameters = @()
            if ($null -ne $ast.Body.ParamBlock)
            {
                $parameters = $ast.Body.ParamBlock.Parameters
            }
            elseif ($null -ne $ast.Parameters)
            {
                $parameters = $ast.Parameters
            }

            $null = $output.AppendLine('## Parameters')
            $null = $output.AppendLine()
            if ($parameters.Count -gt 0)
            {
                $null = $output.AppendLine('| Parameter | Required | DataType | Default Value | Allowed Values | Description |')
                $null = $output.AppendLine('| --- | --- | --- | --- | --- | --- |')

                foreach ($parameter in $parameters)
                {
                    $paramName = $parameter.Name.VariablePath.UserPath

                    $paramHelp = $helpInfo.parameters.parameter | Where-Object -Property Name -EQ $paramName
                    $description = ''
                    if ($paramHelp.description.Count -gt 0)
                    {
                        $description = $paramHelp.description[0].Text
                    }

                    # A parameter in several parameter sets is required only in the sets that mark it as mandatory
                    $parameterSets = $cmd.Parameters[$paramName].ParameterSets
                    $mandatorySets = @()
                    foreach ($parameterSetName in $parameterSets.Keys)
                    {
                        if ($parameterSets[$parameterSetName].IsMandatory)
                        {
                            $mandatorySets += $parameterSetName
                        }
                    }
                    $mandatory = 'False'
                    if ($mandatorySets.Count -gt 0 -and $mandatorySets.Count -eq $parameterSets.Count)
                    {
                        $mandatory = 'True'
                    }
                    elseif ($mandatorySets.Count -gt 0)
                    {
                        $mandatory = "True ($($mandatorySets -join ', '))"
                    }

                    $defaultValueText = $null
                    if ($parameter.DefaultValue -is [System.Management.Automation.Language.StringConstantExpressionAst])
                    {
                        $defaultValueText = $parameter.DefaultValue.Value
                    }
                    elseif ($null -ne $parameter.DefaultValue)
                    {
                        $defaultValueText = $parameter.DefaultValue.Extent.Text
                    }
                    $defaultValue = " $defaultValueText "
                    if ($defaultValue -eq '  ')
                    {
                        $defaultValue = ' '
                    }
                    $validateSetValue = " $($parameter.Attributes.Where({$_.TypeName.FullName -eq 'ValidateSet'}).PositionalArguments.Value -join ', ') "
                    if ($validateSetValue -eq '  ')
                    {
                        $validateSetValue = ' '
                    }
                    $description = " $($description.Split("`n") -join ' ') "
                    if ($description -eq '  ')
                    {
                        $description = ' '
                    }
                    $null = $output.AppendLine("| $($paramName) | $($mandatory) | $($parameter.StaticType.Name) |$defaultValue|$validateSetValue|$description|")
                }
                $null = $output.AppendLine()
            }
            else
            {
                $null = $output.AppendLine('This function does not have any input parameters.')
                $null = $output.AppendLine()
            }

            if ($helpInfo.examples.example.Count -ne 0)
            {
                $null = $output.AppendLine('## Examples')
                $null = $output.AppendLine()
                foreach ($example in $helpInfo.examples.example)
                {
                    $null = $output.AppendLine($example.title)
                    $null = $output.AppendLine()
                    $null = $output.AppendLine("``$($example.code)``")
                    $null = $output.AppendLine()
                }
            }

            $savePath = Join-Path -Path $cmdletDocsRoot -ChildPath "$commandName.md"
            $null = Out-File `
                -InputObject ($output.ToString() -replace '\r?\n', "`r`n").TrimEnd("`r`n") `
                -FilePath $savePath `
                -Encoding utf8 `
                -Force
            Write-Host -Object $Global:M365DSCEmojiGreenCheckmark -ForegroundColor Gray
            $counter++
        }
    }

    Write-Host -Object ' '
    Write-Host -Object "Total number files created: $counter" -ForegroundColor Gray
    Write-Host -Object ' '
}

<#
.Description
This function creates an example from the resource schema, using ReverseDSC code.

.Parameter ResourceName
Specifies the resource name for which the example should be generated.

.Functionality
Internal, Hidden
#>
function New-M365DSCResourceExample
{
    param
    (
        [Parameter(Mandatory = $true)]
        [System.String]
        $ResourceName
    )

    $resource = Get-DscResourceV2 -Name $ResourceName -Module 'Microsoft365DSC'
    $params = Get-DSCFakeParameters -ModulePath $resource.Path
    $params.Credential = '$Credscredential'

    if ($params.ContainsKey('ApplicationId'))
    {
        $params.Remove('ApplicationId')
    }

    if ($params.ContainsKey('TenantId'))
    {
        $params.Remove('TenantId')
    }

    if ($params.ContainsKey('ApplicationSecret'))
    {
        $params.Remove('ApplicationSecret')
    }

    if ($params.ContainsKey('CertificateThumbprint'))
    {
        $params.Remove('CertificateThumbprint')
    }

    if ($params.ContainsKey('CertificatePath'))
    {
        $params.Remove('CertificatePath')
    }

    if ($params.ContainsKey('CertificatePassword'))
    {
        $params.Remove('CertificatePassword')
    }

    [System.String]$userName = 'admin@contoso.onmicrosoft.com'
    [System.String]$userPassword = 'dummypassword'
    [System.Security.SecureString]$secStringPassword = ConvertTo-SecureString $userPassword -AsPlainText -Force
    [System.Management.Automation.PSCredential]$credObject = New-Object System.Management.Automation.PSCredential ($userName, $secStringPassword)

    $resourceExample = Get-M365DSCExportContentForResource -ResourceName $ResourceName -ModulePath $resource.Path -Results $params -ConnectionMode Credentials -Credential $credObject

    $resourceExample = $resourceExample.TrimEnd() -replace ';', ''

    $exampleText = @"
<#
This example is used to test new resources and showcase the usage of new resources being worked on.
It is not meant to use as a production baseline.
#>

Configuration Example
{
    param
    (
        [Parameter(Mandatory = `$true)]
        [PSCredential]
        `$Credscredential
    )
    Import-DscResource -ModuleName Microsoft365DSC

    node localhost
    {
$resourceExample
    }
}
"@

    return $exampleText
}

<#
.SYNOPSIS
    Creates missing resource examples and removes stale example folders.

.DESCRIPTION
    Compares available resources and existing example folders, generates missing examples, and removes examples for resources that no longer exist.

.FUNCTIONALITY
    Internal
#>
function New-M365DSCMissingResourcesExample
{
    $location = $PSScriptRoot

    $m365Resources = Get-DscResourceV2 -Module 'Microsoft365DSC' | Select-Object -ExpandProperty Name
    $examplesPath = Join-Path $location -ChildPath '../../../Examples/Resources'
    $examples = Get-ChildItem -Path $examplesPath | Where-Object -Property PsIsContainer -EQ $true | Select-Object -ExpandProperty Name

    [System.Array]$differences = Compare-Object -ReferenceObject $m365Resources -DifferenceObject $examples

    $count = 1
    $total = $differences.Count

    foreach ($difference in $differences)
    {
        Write-Host "[$count/$total] Processing $($difference.InputObject)"
        $path = Join-Path -Path $examplesPath -ChildPath $difference.InputObject
        switch ($difference.SideIndicator)
        {
            '<='
            {
                Write-Host '  - Example missing, generating!'
                $null = New-Item -Path $path -ItemType Directory
                $exampleFile = Join-Path -Path $path -ChildPath '1-Configure.ps1'
                Set-Content -Path $exampleFile -Value (New-M365DSCResourceExample -ResourceName $difference.InputObject)
            }
            '=>'
            {
                Write-Host '  - No resource for existing example, removing!'
                Remove-Item -Path $path -Recurse -Force -Confirm:$false
            }
        }
        $count++
    }
}

Export-ModuleMember -Function @(
    'Update-M365DSCResourceDocumentationPage',
    'New-M365DSCCmdletDocumentation',
    'New-M365DSCMissingResourcesExample'
)
