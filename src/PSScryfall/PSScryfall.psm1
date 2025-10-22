# PSScryfall PowerShell Module
# Root module file for Scryfall API integration

# Load required assemblies
Add-Type -AssemblyName System.Web

# Module variables
$script:ScryfallApiBaseUrl = 'https://api.scryfall.com'
$script:ScryfallHeaders = @{
    'User-Agent' = 'PSScryfall/1.0'
    'Accept' = '*/*'
}

# Load private functions
$privateFunctions = Get-ChildItem -Path $PSScriptRoot\Private\*.ps1 -ErrorAction SilentlyContinue
foreach ($function in $privateFunctions) {
    try {
        . $function.FullName
    }
    catch {
        Write-Error "Failed to load private function $($function.Name): $_"
    }
}

# Load public functions
$publicFunctions = Get-ChildItem -Path $PSScriptRoot\Public\*.ps1 -ErrorAction SilentlyContinue
foreach ($function in $publicFunctions) {
    try {
        . $function.FullName
    }
    catch {
        Write-Error "Failed to load public function $($function.Name): $_"
    }
}

# Load classes if they exist
$classFiles = Get-ChildItem -Path $PSScriptRoot\Classes\*.ps1 -ErrorAction SilentlyContinue
foreach ($class in $classFiles) {
    try {
        . $class.FullName
    }
    catch {
        Write-Error "Failed to load class $($class.Name): $_"
    }
}

# Export public functions
Export-ModuleMember -Function @(
    'Get-ScryfallCard',
    'Search-ScryfallCard',
    'Search-ScryfallCardAll',
    'Get-ScryfallCardNamed',
    'Get-ScryfallCardAutocomplete',
    'Get-ScryfallCardRandom'
)