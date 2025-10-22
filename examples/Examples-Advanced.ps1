# PSScryfall Advanced Examples
# This script shows more advanced usage patterns of the PSScryfall module

Import-Module ".\src\PSScryfall" -Force

Write-Host "PSScryfall Advanced Examples" -ForegroundColor Green
Write-Host "===========================" -ForegroundColor Green

# Example 1: Find all planeswalkers from recent sets
Write-Host "`n1. Finding planeswalkers from recent sets..." -ForegroundColor Cyan
try {
    $planeswalkers = Search-ScryfallCard -Query "t:planeswalker set:dom" -Order "released" -Dir "desc"
    Write-Host "Found $($planeswalkers.data.Count) planeswalkers from Dominaria onwards" -ForegroundColor Green
    
    foreach ($pw in $planeswalkers.data[0..4]) {
        Write-Host "   $($pw.name) ($($pw.set_name))" -ForegroundColor Gray
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# Example 2: Find cards with specific mana costs
Write-Host "`n2. Finding cards that cost exactly {2}{R}..." -ForegroundColor Cyan
try {
    $cards = Search-ScryfallCard -Query "mana:{2}{R}"
    Write-Host "Found $($cards.data.Count) cards that cost {2}{R}" -ForegroundColor Green
    
    foreach ($card in $cards.data[0..4]) {
        Write-Host "   $($card.name) - $($card.oracle_text.Substring(0, [Math]::Min(50, $card.oracle_text.Length)))..." -ForegroundColor Gray
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# Example 3: Find Commander-legal cards
Write-Host "`n3. Finding Commander-legal cards..." -ForegroundColor Cyan
try {
    $commanderCards = Search-ScryfallCard -Query "format:commander" -Order "edhrec" -Dir "desc"
    Write-Host "Found $($commanderCards.data.Count) Commander-legal cards" -ForegroundColor Green
    
    foreach ($card in $commanderCards.data[0..4]) {
        Write-Host "   $($card.name) (EDHREC Rank: $($card.edhrec_rank))" -ForegroundColor Gray
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# Example 4: Find cards by rarity
Write-Host "`n4. Finding mythic rare cards..." -ForegroundColor Cyan
try {
    $mythics = Search-ScryfallCard -Query "r:mythic" -Order "name" -Dir "asc"
    Write-Host "Found $($mythics.data.Count) mythic rare cards" -ForegroundColor Green
    
    foreach ($card in $mythics.data[0..4]) {
        Write-Host "   $($card.name) ($($card.set_name))" -ForegroundColor Gray
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# Example 5: Find cards with specific abilities
Write-Host "`n5. Finding cards with 'draw a card'..." -ForegroundColor Cyan
try {
    $drawCards = Search-ScryfallCard -Query 'o:"draw a card"' -Order "cmc" -Dir "asc"
    Write-Host "Found $($drawCards.data.Count) cards that draw a card" -ForegroundColor Green
    
    foreach ($card in $drawCards.data[0..4]) {
        Write-Host "   $($card.name) (CMC: $($card.cmc))" -ForegroundColor Gray
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

Write-Host "`nAdvanced examples completed!" -ForegroundColor Green
Write-Host "`nFor more search syntax, visit: https://scryfall.com/docs/syntax" -ForegroundColor Yellow

# Example 6: Pagination - Getting all results instead of just the first page
Write-Host "`n6. Pagination Examples..." -ForegroundColor Cyan

# Example 6a: Using Search-ScryfallCardAll to get all creature cards
Write-Host "`n6a. Getting ALL creature cards (not just first 175)..." -ForegroundColor Cyan
try {
    $allCreatures = Search-ScryfallCardAll -Query "t:creature" -MaxPages 3 -ProgressAction { 
        param($current, $total) 
        Write-Host "   Fetching page $current of $total..." -ForegroundColor Gray 
    }
    Write-Host "Retrieved $($allCreatures.data.Count) creature cards from $($allCreatures.pages_retrieved) pages" -ForegroundColor Green
    Write-Host "Total available: $($allCreatures.total_cards) cards" -ForegroundColor Yellow
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# Example 6b: Using -AllPages parameter with Search-ScryfallCard
Write-Host "`n6b. Using -AllPages parameter with Search-ScryfallCard..." -ForegroundColor Cyan
try {
    $allInstants = Search-ScryfallCard -Query "t:instant" -AllPages -MaxPages 2
    Write-Host "Retrieved $($allInstants.data.Count) instant cards from $($allInstants.pages_retrieved) pages" -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

# Example 6c: Comparing single page vs all pages
Write-Host "`n6c. Comparing single page vs all pages..." -ForegroundColor Cyan
try {
    $singlePage = Search-ScryfallCard -Query "t:artifact"
    $allPages = Search-ScryfallCard -Query "t:artifact" -AllPages -MaxPages 2
    
    Write-Host "Single page result: $($singlePage.data.Count) cards" -ForegroundColor Yellow
    Write-Host "All pages result: $($allPages.data.Count) cards" -ForegroundColor Yellow
    Write-Host "Total available: $($allPages.total_cards) cards" -ForegroundColor Yellow
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}

Write-Host "`nPagination examples completed!" -ForegroundColor Green