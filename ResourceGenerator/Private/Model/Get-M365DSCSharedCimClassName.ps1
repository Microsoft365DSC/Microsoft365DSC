<#
.SYNOPSIS
    Lists the complex types declared in DscResources\_Base\M365DSCComplexTypes.psm1.
#>
function Get-M365DSCSharedCimClassName
{
    [CmdletBinding()]
    [OutputType([System.String[]])]
    param ()

    $sharedTypesPath = Join-Path -Path $PSScriptRoot -ChildPath '../../../Modules/Microsoft365DSC/DscResources/_Base/M365DSCComplexTypes.psm1'
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($sharedTypesPath, [ref] $null, [ref] $null)
    return , @($ast.EndBlock.Statements.Name)
}
