<#
.SYNOPSIS
    Gets autocomplete suggestions for Magic: The Gathering card names.

.DESCRIPTION
    Retrieves autocomplete suggestions for card names based on a partial query.
    This is useful for building search interfaces or finding cards when you
    only know part of the name.

.PARAMETER Query
    The partial card name to get autocomplete suggestions for.

.PARAMETER IncludeExtras
    If true, include extra cards (tokens, planes, etc.) in the suggestions.

.EXAMPLE
    PS C:\> Get-ScryfallCardAutocomplete -Query "lightning"
    
    Gets autocomplete suggestions for cards starting with "lightning".

.EXAMPLE
    PS C:\> Get-ScryfallCardAutocomplete -Query "bolt" -IncludeExtras
    
    Gets autocomplete suggestions for cards starting with "bolt", including extra cards.

.NOTES
    The query parameter is required and should be at least 2 characters long.
    The Scryfall API documentation can be found at https://scryfall.com/docs/api
#>
function Get-ScryfallCardAutocomplete {
    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]$Query,
        
        [Parameter(Mandatory = $false)]
        [switch]$IncludeExtras
    )
    
    try {
        if ($Query.Length -lt 2) {
            throw "Query must be at least 2 characters long"
        }
        
        $queryParams = @{
            q = $Query
        }
        
        if ($IncludeExtras) {
            $queryParams.include_extras = 'true'
        }
        
        Write-Verbose "Getting autocomplete suggestions for: $Query"
        
        $result = Invoke-ScryfallApi -Uri '/cards/autocomplete' -QueryParameters $queryParams
        
        return $result
    }
    catch {
        Write-Error "Failed to get autocomplete suggestions: $($_.Exception.Message)"
        throw
    }
}
