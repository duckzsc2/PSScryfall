<#
.SYNOPSIS
    Searches for Magic: The Gathering cards using Scryfall's query syntax.

.DESCRIPTION
    Performs a search query against the Scryfall card database using their advanced
    search syntax. This function supports pagination and various sorting options.

.PARAMETER Query
    The search query using Scryfall's syntax (e.g., "t:creature o:flying", "cmc:3", "set:dom").

.PARAMETER Unique
    The strategy for omitting similar cards. Valid values are:
    - cards: Remove cards with duplicate names
    - art: Remove cards with duplicate names and artwork
    - prints: Remove cards with duplicate names and artwork, but keep different printings

.PARAMETER Order
    The method to sort returned cards. Valid values are:
    - name: Sort by name
    - set: Sort by set and collector number
    - released: Sort by release date
    - rarity: Sort by rarity
    - color: Sort by color
    - usd: Sort by USD price
    - tix: Sort by TIX price
    - eur: Sort by EUR price
    - cmc: Sort by converted mana cost
    - power: Sort by power
    - toughness: Sort by toughness
    - edhrec: Sort by EDHREC ranking
    - penny: Sort by Penny Dreadful ranking

.PARAMETER Dir
    The direction to sort. Valid values are:
    - auto: Scryfall will choose the most logical direction
    - asc: Ascending order
    - desc: Descending order

.PARAMETER IncludeExtras
    If true, extra cards (tokens, planes, etc.) will be included.

.PARAMETER Page
    The page number to retrieve (default: 1).

.PARAMETER AllPages
    If specified, retrieves all pages of results automatically instead of just the specified page.
    This will make multiple API calls to get all available results.

.PARAMETER MaxPages
    When using -AllPages, limits the maximum number of pages to retrieve. Use this to avoid
    excessive API calls for very large result sets.

.EXAMPLE
    PS C:\> Search-ScryfallCard -Query "t:creature o:flying"
    
    Searches for all creatures with flying.

.EXAMPLE
    PS C:\> Search-ScryfallCard -Query "cmc:3" -Order "cmc" -Dir "asc"
    
    Searches for all 3-mana cost cards, sorted by converted mana cost in ascending order.

.EXAMPLE
    PS C:\> Search-ScryfallCard -Query "set:dom" -Unique "prints"
    
    Searches for all cards from Dominaria set, removing duplicates but keeping different printings.

.EXAMPLE
    PS C:\> Search-ScryfallCard -Query "t:creature" -AllPages
    
    Searches for all creature cards across all pages (not just the first 175).

.EXAMPLE
    PS C:\> Search-ScryfallCard -Query "cmc:1" -AllPages -MaxPages 3
    
    Searches for all 1-mana cost cards, limited to the first 3 pages (525 cards maximum).

.NOTES
    The Scryfall search syntax documentation can be found at https://scryfall.com/docs/syntax
    This function returns a PSCustomObject with 'data' property containing the cards array
    and 'has_more' property indicating if there are more pages available.
#>
function Search-ScryfallCard {
    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory = $true, ValueFromPipeline = $true)]
        [string]$Query,
        
        [Parameter(Mandatory = $false)]
        [ValidateSet('cards', 'art', 'prints')]
        [string]$Unique,
        
        [Parameter(Mandatory = $false)]
        [ValidateSet('name', 'set', 'released', 'rarity', 'color', 'usd', 'tix', 'eur', 'cmc', 'power', 'toughness', 'edhrec', 'penny')]
        [string]$Order,
        
        [Parameter(Mandatory = $false)]
        [ValidateSet('auto', 'asc', 'desc')]
        [string]$Dir,
        
        [Parameter(Mandatory = $false)]
        [switch]$IncludeExtras,
        
        [Parameter(Mandatory = $false)]
        [int]$Page = 1,
        
        [Parameter(Mandatory = $false)]
        [switch]$AllPages,
        
        [Parameter(Mandatory = $false)]
        [int]$MaxPages = 0
    )
    
    try {
        # If AllPages is specified, delegate to Search-ScryfallCardAll
        if ($AllPages) {
            Write-Verbose "AllPages specified, delegating to Search-ScryfallCardAll"
            $params = @{
                Query = $Query
                MaxPages = $MaxPages
            }
            
            if ($Unique) { $params.Unique = $Unique }
            if ($Order) { $params.Order = $Order }
            if ($Dir) { $params.Dir = $Dir }
            if ($IncludeExtras) { $params.IncludeExtras = $true }
            
            return Search-ScryfallCardAll @params
        }
        
        $queryParams = @{
            q = $Query
            page = $Page
        }
        
        if ($Unique) {
            $queryParams.unique = $Unique
        }
        
        if ($Order) {
            $queryParams.order = $Order
        }
        
        if ($Dir) {
            $queryParams.dir = $Dir
        }
        
        if ($IncludeExtras) {
            $queryParams.include_extras = 'true'
        }
        
        Write-Verbose "Searching cards with query: $Query"
        Write-Verbose "Query parameters: $($queryParams | ConvertTo-Json -Compress)"
        
        $result = Invoke-ScryfallApi -Uri '/cards/search' -QueryParameters $queryParams
        
        return $result
    }
    catch {
        Write-Error "Failed to search cards: $($_.Exception.Message)"
        throw
    }
}
