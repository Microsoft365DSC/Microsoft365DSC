Describe -Name 'Checking Module Manifest' {
    BeforeAll {
        $manifestPath = Join-Path -Path $PSScriptRoot -ChildPath '../../Modules/Microsoft365DSC/Microsoft365DSC.psd1'
        $manifest = Import-PowerShellDataFile -Path $manifestPath
    }

    It 'Release Notes property is less than 10.000 characters' {
        $manifest.PrivateData.PSData.ReleaseNotes.Length | Should -BeLessThan 10000
    }

    It 'CmdletsToExport contains every documented command' {
        $navigation = Get-Content -Path (Join-Path -Path $PSScriptRoot -ChildPath '../../docs/mkdocs.yml') -Raw
        $documentedCommands = [regex]::Matches($navigation, 'user-guide/cmdlets/([\w-]+)\.md').ForEach({ $_.Groups[1].Value })

        $documentedCommands.Count | Should -BeGreaterThan 0
        $documentedCommands | Where-Object -FilterScript { $_ -notin $manifest.CmdletsToExport } | Should -BeNullOrEmpty
    }
}
