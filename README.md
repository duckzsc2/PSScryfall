# PSScryfall

A PowerShell module for interacting with the Scryfall API to retrieve Magic: The Gathering card information.

Developed as my way of learning more about PowerShell.

## Features

- **Card Search**: Search for Magic: The Gathering cards using various criteria
- **Pagination Support**: Retrieve all results across multiple pages (not just the first 175)
- **Card Lookup**: Get specific cards by name, ID, or other identifiers
- **Autocomplete**: Get card name suggestions for autocomplete functionality
- **Random Cards**: Retrieve random cards from the Scryfall database
- **Error Handling**: Proper error handling with meaningful messages

## Installation

### From PowerShell Gallery (To-Do)
```powershell
# To-Do
```

### Manual Installation

   ```powershell
   # From inside the repo
   Import-Module .\src\PSScryfall
   
   # For current user
   Copy-Item -Path "src\PSScryfall" -Destination "$env:USERPROFILE\Documents\WindowsPowerShell\Modules\PSScryfall" -Recurse
   
   # For all users (requires admin)
   Copy-Item -Path "src\PSScryfall" -Destination "$env:ProgramFiles\WindowsPowerShell\Modules\PSScryfall" -Recurse
   ```

## Quick Start

```powershell
# Import the module
Import-Module PSScryfall

# Search for cards
Search-ScryfallCard -Query "t:planeswalker"

# Get a specific card
Get-ScryfallCardNamed -Exact "Lightning Bolt"

# Get random card
Get-ScryfallCardRandom

# Search for cards & display all available data for each card
Search-ScryfallCard -Query "ft:jace" | Select-Object -ExpandProperty data

# Get ALL results (not just first 175) using pagination
Search-ScryfallCard -Query "t:creature" -AllPages

# Get all results with a page limit to avoid excessive API calls
Search-ScryfallCard -Query "t:instant" -AllPages -MaxPages 5

# Use the dedicated pagination function
Search-ScryfallCardAll -Query "t:artifact" -MaxPages 3

# Eexport to CSV
Search-ScryfallCard -Query "ft:jace" | Select-Object -ExpandProperty data | Export-Csv -NoTypeInformation -Path "jace_in_flavor_text.csv"

# Export to JSON
Search-ScryfallCard -Query "ft:jace" | Select-Object -ExpandProperty data | ConvertTo-Json | Tee-Object -FilePath "jace_in_flavor_text.json"

```

## Pagination Support

The Scryfall API returns a maximum of 175 cards per page. To retrieve all results from large searches, the module provides two methods:

### Method 1: Using -AllPages parameter
```powershell
# Get all creature cards (not just first 175)
Search-ScryfallCard -Query "t:creature" -AllPages

# Limit to first 5 pages to avoid excessive API calls
Search-ScryfallCard -Query "t:instant" -AllPages -MaxPages 5
```

### Method 2: Using Search-ScryfallCardAll function
```powershell
# Get all artifact cards with progress reporting
Search-ScryfallCardAll -Query "t:artifact" -MaxPages 3 -ProgressAction {
    param($current, $total)
    Write-Host "Fetching page $current of $total..."
}

# Get all results without page limit (use with caution)
Search-ScryfallCardAll -Query "t:planeswalker"
```

### Important Notes
- **API Rate Limits**: Be respectful of Scryfall's API. Use `MaxPages` parameter for large queries
- **Performance**: Pagination makes multiple API calls, so it's slower than single-page requests
- **Memory Usage**: Large result sets consume more memory
- **Progress Reporting**: Use `ProgressAction` parameter to show progress for long-running searches

## Documentation

- [Scryfall Website](https://scryfall.com/)
- [Scryfall API Documentation](https://scryfall.com/docs/api)

## Project Structure

```
PSScryfall/
├── src/
│   └── PSScryfall/           # Main module source
│       ├── Public/           # Public functions
│       ├── Private/          # Private/internal functions
│       ├── Classes/          # PowerShell classes
│       ├── PSScryfall.psm1   # Main module file
│       └── PSScryfall.psd1   # Module manifest
├── tests/                    # Test scripts
├── examples/                 # Example scripts
├── docs/                     # Documentation
├── build/                    # Build artifacts
└── .vscode/                  # VS Code configuration
```

## Requirements

- PowerShell 5.1 or later
- Internet connection for API access
- .NET Framework (for System.Web assembly)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## Support

For issues and questions, please use the [GitHub Issues](https://github.com/duckzsc2/PSScryfall/issues) page.
