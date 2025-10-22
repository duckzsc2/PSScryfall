<#
.SYNOPSIS
    Gets a Magic: The Gathering card by its exact or fuzzy name.

.DESCRIPTION
    Retrieves a specific card from the Scryfall database using exact name matching
    or fuzzy name matching. Exact matching requires the full card name, while
    fuzzy matching can find cards with similar names.

.PARAMETER Exact
    The exact name of the card to retrieve. Case-insensitive but must match exactly.

.PARAMETER Fuzzy
    A fuzzy name search for the card. Scryfall will find the closest match.

.PARAMETER Set
    Optional set code to narrow down the search when using fuzzy matching.

.EXAMPLE
    PS C:\> Get-ScryfallCardNamed -Exact "Black Lotus"
    
    Gets Black Lotus by exact name match.

.EXAMPLE
    PS C:\> Get-ScryfallCardNamed -Fuzzy "lightning bolt"
    
    Gets Lightning Bolt using fuzzy name matching.

.EXAMPLE
    PS C:\> Get-ScryfallCardNamed -Fuzzy "bolt" -Set "lea"
    
    Gets Lightning Bolt from Limited Edition Alpha using fuzzy matching with set filter.

.NOTES
    Either -Exact or -Fuzzy must be specified, but not both.
    The Scryfall API documentation can be found at https://scryfall.com/docs/api
#>
function Get-ScryfallCardNamed {
    [CmdletBinding(DefaultParameterSetName = 'Exact')]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'Exact')]
        [string]$Exact,
        
        [Parameter(Mandatory = $true, ParameterSetName = 'Fuzzy')]
        [string]$Fuzzy,
        
        [Parameter(Mandatory = $false, ParameterSetName = 'Fuzzy')]
        [string]$Set
    )
    
    try {
        $queryParams = @{}
        
        if ($PSCmdlet.ParameterSetName -eq 'Exact') {
            $queryParams.exact = $Exact
            Write-Verbose "Retrieving card with exact name: $Exact"
        }
        else {
            $queryParams.fuzzy = $Fuzzy
            Write-Verbose "Retrieving card with fuzzy name: $Fuzzy"
            
            if ($Set) {
                $queryParams.set = $Set
                Write-Verbose "Filtering by set: $Set"
            }
        }
        
        $result = Invoke-ScryfallApi -Uri '/cards/named' -QueryParameters $queryParams
        
        return $result
    }
    catch {
        Write-Error "Failed to retrieve named card: $($_.Exception.Message)"
        throw
    }
}
