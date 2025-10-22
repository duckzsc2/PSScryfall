<#
.SYNOPSIS
    Gets a random Magic: The Gathering card from the Scryfall database.

.DESCRIPTION
    Retrieves a random card from the Scryfall database. Optionally, you can
    provide a query to filter the random selection to specific cards.

.PARAMETER Query
    Optional query to filter the random selection. Uses Scryfall's search syntax.

.EXAMPLE
    PS C:\> Get-ScryfallCardRandom
    
    Gets a completely random card from the database.

.EXAMPLE
    PS C:\> Get-ScryfallCardRandom -Query "t:creature cmc:3"
    
    Gets a random creature with converted mana cost 3.

.EXAMPLE
    PS C:\> Get-ScryfallCardRandom -Query "set:dom"
    
    Gets a random card from the Dominaria set.

.NOTES
    The Scryfall search syntax documentation can be found at https://scryfall.com/docs/syntax
    The Scryfall API documentation can be found at https://scryfall.com/docs/api
#>
function Get-ScryfallCardRandom {
    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory = $false)]
        [string]$Query
    )
    
    try {
        $queryParams = @{}
        
        if ($Query) {
            $queryParams.q = $Query
            Write-Verbose "Getting random card with query: $Query"
        }
        else {
            Write-Verbose "Getting completely random card"
        }
        
        $result = Invoke-ScryfallApi -Uri '/cards/random' -QueryParameters $queryParams
        
        return $result
    }
    catch {
        Write-Error "Failed to get random card: $($_.Exception.Message)"
        throw
    }
}
