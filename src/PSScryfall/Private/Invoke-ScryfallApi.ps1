<#
.SYNOPSIS
    Invokes a request to the Scryfall API with proper error handling.

.DESCRIPTION
    This private function handles all HTTP requests to the Scryfall API, including
    proper headers, error handling, and response conversion to PowerShell objects.

.PARAMETER Uri
    The API endpoint URI (relative to base URL)

.PARAMETER Method
    HTTP method (default: GET)

.PARAMETER Body
    Request body for POST/PUT requests

.PARAMETER QueryParameters
    Hashtable of query parameters to append to the URI

.EXAMPLE
    PS C:\> Invoke-ScryfallApi -Uri '/cards/search' -QueryParameters @{q='t:creature'}
    
    Searches for creature cards using the Scryfall API.
#>
function Invoke-ScryfallApi {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)]
        [string]$Uri,
        
        [Parameter(Mandatory = $false)]
        [ValidateSet('GET', 'POST', 'PUT', 'DELETE')]
        [string]$Method = 'GET',
        
        [Parameter(Mandatory = $false)]
        [string]$Body,
        
        [Parameter(Mandatory = $false)]
        [hashtable]$QueryParameters
    )
    
    try {
        # Build full URI
        $fullUri = if ($Uri.StartsWith('http')) { $Uri } else { "$script:ScryfallApiBaseUrl$Uri" }
        
        # Add query parameters if provided
        if ($QueryParameters) {
            $queryString = ($QueryParameters.GetEnumerator() | ForEach-Object { 
                "$($_.Key)=$([System.Web.HttpUtility]::UrlEncode($_.Value.ToString()))" 
            }) -join '&'
            $fullUri += "?$queryString"
        }
        
        Write-Verbose "Making $Method request to: $fullUri"
        
        # Prepare request parameters
        $requestParams = @{
            Uri = $fullUri
            Method = $Method
            Headers = $script:ScryfallHeaders
            ContentType = 'application/json'
            ErrorAction = 'Stop'
        }
        
        if ($Body) {
            $requestParams.Body = $Body
        }
        
        # Make the request
        $response = Invoke-RestMethod @requestParams
        
        # Convert to PSCustomObject if it's not already
        if ($response -is [string]) {
            try {
                $response = $response | ConvertFrom-Json
            }
            catch {
                Write-Warning "Failed to parse JSON response: $_"
            }
        }
        
        return $response
    }
    catch {
        $errorResponse = $_.Exception.Response
        
        if ($errorResponse) {
            $statusCode = [int]$errorResponse.StatusCode
            $statusDescription = $errorResponse.StatusDescription
            
            switch ($statusCode) {
                404 {
                    throw "Card or resource not found. The requested item does not exist in the Scryfall database."
                }
                429 {
                    throw "Rate limit exceeded. Please wait before making additional requests to the Scryfall API."
                }
                400 {
                    throw "Bad request. The query parameters or request format is invalid."
                }
                500 {
                    throw "Scryfall API server error. Please try again later."
                }
                default {
                    throw "HTTP $statusCode ($statusDescription): $($_.Exception.Message)"
                }
            }
        }
        else {
            throw "Network error: $($_.Exception.Message)"
        }
    }
}
