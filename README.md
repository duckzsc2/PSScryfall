# PSScryfall

A PowerShell module for interacting with the Scryfall API to retrieve Magic: The Gathering card information.

Developed as my way of learning more about PowerShell.

## Features

- **Card Search**: Search for Magic: The Gathering cards using various criteria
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

# Eexport to CSV
Search-ScryfallCard -Query "ft:jace" | Select-Object -ExpandProperty data | Export-Csv -NoTypeInformation -Path "jace_in_flavor_text.csv"

# Export to JSON
Search-ScryfallCard -Query "ft:jace" | Select-Object -ExpandProperty data | ConvertTo-Json | Tee-Object -FilePath "jace_in_flavor_text.json"

```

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
