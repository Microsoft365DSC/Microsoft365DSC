[DscResource()]
class TestCatalogVersion
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name.')]
    [System.String] $DisplayName

    [TestCatalogVersion] Get()
    {
        return $this
    }

    [void] Set()
    {
        Write-Verbose -Message ([TestCatalogVersion]::GetBaselineTemplates().Values -join ', ')
    }

    [System.Boolean] Test()
    {
        return $true
    }

    hidden static [System.Collections.Specialized.OrderedDictionary] GetBaselineTemplates()
    {
        return [ordered]@{
            '44444444-4444-4444-4444-444444444444_1' = '1'
            '44444444-4444-4444-4444-444444444444_2' = '2'
        }
    }
}
