@{
    Run = @{
        Path = @(
            '.\tests\*.Tests.ps1'
        )
        PassThru = $true
    }
    TestResult = @{
        Enabled = $true
        OutputPath = '.\TestResults\'
        OutputFormat = 'NUnitXml'
    }
    Output = @{
        Verbosity = 'Detailed'
    }
    CodeCoverage = @{
        Enabled = $true
        Path = @(
            '.\src\PSScryfall\Public\*.ps1'
            '.\src\PSScryfall\Private\*.ps1'
        )
        OutputPath = '.\TestResults\CodeCoverage.xml'
        OutputFormat = 'JaCoCo'
    }
}
