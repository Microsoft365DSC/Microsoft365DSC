[DscResource()]
class TestCatalogExport
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name.')]
    [System.String] $DisplayName

    [TestCatalogExport] Get()
    {
        return $this
    }

    [void] Set()
    {
        Write-Verbose -Message $this.DisplayName
    }

    [System.Boolean] Test()
    {
        return $true
    }

    [System.Object[]] GetExportInstances()
    {
        return $this.GetSettingsCatalogPolicies('55555555-5555-5555-5555-555555555555_1')
    }
}
