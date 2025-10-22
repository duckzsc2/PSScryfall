<#
.SYNOPSIS
    Gets the Scryfall API base URL.

.DESCRIPTION
    Returns the base URL used for Scryfall API requests.

.EXAMPLE
    PS C:\> Get-ScryfallApiBaseUrl
    https://api.scryfall.com
#>
function Get-ScryfallApiBaseUrl {
    [CmdletBinding()]
    [OutputType([string])]
    param()
    
    return $script:ScryfallApiBaseUrl
}
