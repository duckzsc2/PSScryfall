<#
.SYNOPSIS
    Gets a Magic: The Gathering card by its Scryfall ID or other identifiers.

.DESCRIPTION
    Retrieves a specific card from the Scryfall database using various identifier types.
    You can search by Scryfall ID, Multiverse ID, MTGO ID, Arena ID, or TCGPlayer ID.

.PARAMETER Id
    The Scryfall ID of the card to retrieve.

.PARAMETER MultiverseId
    The Multiverse ID of the card to retrieve.

.PARAMETER MtgoId
    The MTGO ID of the card to retrieve.

.PARAMETER ArenaId
    The Arena ID of the card to retrieve.

.PARAMETER TcgPlayerId
    The TCGPlayer ID of the card to retrieve.

.EXAMPLE
    PS C:\> Get-ScryfallCard -Id "f2eb06047-4a29-4d63-a1c4-07ea476c607b"
    
    Gets a card by its Scryfall ID.

.EXAMPLE
    PS C:\> Get-ScryfallCard -MultiverseId 3
    
    Gets Black Lotus by its Multiverse ID.

.EXAMPLE
    PS C:\> Get-ScryfallCard -ArenaId 67330
    
    Gets a card by its Arena ID.

.NOTES
    This function requires exactly one identifier parameter to be specified.
    The Scryfall API documentation can be found at https://scryfall.com/docs/api
#>
function Get-ScryfallCard {
    [CmdletBinding(DefaultParameterSetName = 'ScryfallId')]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory = $true, ParameterSetName = 'ScryfallId')]
        [string]$Id,
        
        [Parameter(Mandatory = $true, ParameterSetName = 'MultiverseId')]
        [int]$MultiverseId,
        
        [Parameter(Mandatory = $true, ParameterSetName = 'MtgoId')]
        [int]$MtgoId,
        
        [Parameter(Mandatory = $true, ParameterSetName = 'ArenaId')]
        [int]$ArenaId,
        
        [Parameter(Mandatory = $true, ParameterSetName = 'TcgPlayerId')]
        [int]$TcgPlayerId
    )
    
    try {
        $uri = switch ($PSCmdlet.ParameterSetName) {
            'ScryfallId' { "/cards/$Id" }
            'MultiverseId' { "/cards/multiverse/$MultiverseId" }
            'MtgoId' { "/cards/mtgo/$MtgoId" }
            'ArenaId' { "/cards/arena/$ArenaId" }
            'TcgPlayerId' { "/cards/tcgplayer/$TcgPlayerId" }
        }
        
        Write-Verbose "Retrieving card using $($PSCmdlet.ParameterSetName): $($PSBoundParameters[$PSCmdlet.ParameterSetName])"
        
        $result = Invoke-ScryfallApi -Uri $uri
        
        return $result
    }
    catch {
        Write-Error "Failed to retrieve card: $($_.Exception.Message)"
        throw
    }
}
