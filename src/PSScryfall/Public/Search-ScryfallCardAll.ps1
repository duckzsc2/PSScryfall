<#
.SYNOPSIS
    Searches for Magic: The Gathering cards using Scryfall's query syntax with automatic pagination.

.DESCRIPTION
    Performs a search query against the Scryfall card database using their advanced
    search syntax. This function automatically handles pagination to retrieve all
    results across multiple pages, not just the first 175 cards.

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

.PARAMETER MaxPages
    Maximum number of pages to retrieve (default: unlimited). Use this to limit results
    for very large queries to avoid excessive API calls.

.PARAMETER ProgressAction
    ScriptBlock to execute for progress reporting. Receives current page and total pages.

.EXAMPLE
    PS C:\> Search-ScryfallCardAll -Query "t:creature o:flying"
    
    Searches for all creatures with flying across all pages.

.EXAMPLE
    PS C:\> Search-ScryfallCardAll -Query "cmc:3" -Order "cmc" -Dir "asc" -MaxPages 5
    
    Searches for all 3-mana cost cards, sorted by converted mana cost in ascending order,
    limited to the first 5 pages (875 cards maximum).

.EXAMPLE
    PS C:\> Search-ScryfallCardAll -Query "set:dom" -Unique "prints" -ProgressAction { param($current, $total) Write-Host "Page $current of $total" }
    
    Searches for all cards from Dominaria set, removing duplicates but keeping different printings,
    with progress reporting.

.NOTES
    The Scryfall search syntax documentation can be found at https://scryfall.com/docs/syntax
    This function returns a PSCustomObject with 'data' property containing all cards from all pages
    and metadata about the search results.
    
    WARNING: This function can make many API calls for large result sets. Consider using MaxPages
    parameter to limit results for very broad queries.
#>
function Search-ScryfallCardAll {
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
        [int]$MaxPages = 0,
        
        [Parameter(Mandatory = $false)]
        [scriptblock]$ProgressAction
    )
    
    try {
        $allCards = @()
        $currentPage = 1
        $totalPages = 0
        $totalCards = 0
        $hasMore = $true
        
        Write-Verbose "Starting paginated search for query: $Query"
        
        while ($hasMore -and ($MaxPages -eq 0 -or $currentPage -le $MaxPages)) {
            Write-Verbose "Fetching page $currentPage"
            
            # Execute progress action if provided
            if ($ProgressAction) {
                $ProgressAction.Invoke($currentPage, $totalPages)
            }
            
            # Get current page
            $pageParams = @{
                Query = $Query
                Page = $currentPage
            }
            
            if ($Unique) { $pageParams.Unique = $Unique }
            if ($Order) { $pageParams.Order = $Order }
            if ($Dir) { $pageParams.Dir = $Dir }
            if ($IncludeExtras) { $pageParams.IncludeExtras = $true }
            
            $pageResult = Search-ScryfallCard @pageParams
            
            # Extract cards from current page
            if ($pageResult.data) {
                $allCards += $pageResult.data
            }
            
            # Update pagination metadata
            $hasMore = $pageResult.has_more
            $totalCards = $pageResult.total_cards
            
            # Calculate total pages if we have total_cards
            if ($totalCards -gt 0 -and $totalPages -eq 0) {
                $totalPages = [Math]::Ceiling($totalCards / 175)
                Write-Verbose "Total cards: $totalCards, Total pages: $totalPages"
            }
            
            # Check if we've reached the end
            if (-not $hasMore) {
                Write-Verbose "No more pages available"
                break
            }
            
            $currentPage++
            
            # Add a small delay to be respectful to the API
            Start-Sleep -Milliseconds 100
        }
        
        Write-Verbose "Retrieved $($allCards.Count) cards from $($currentPage - 1) pages"
        
        # Return result in the same format as Search-ScryfallCard but with all cards
        $result = [PSCustomObject]@{
            object = "list"
            total_cards = $totalCards
            has_more = $false
            next_page = $null
            data = $allCards
            pages_retrieved = $currentPage - 1
            max_pages_limit = if ($MaxPages -gt 0) { $MaxPages } else { $null }
        }
        
        return $result
    }
    catch {
        Write-Error "Failed to search cards with pagination: $($_.Exception.Message)"
        throw
    }
}
