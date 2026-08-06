param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[0-9]+$')]
    [string]$FrontendId,

    [Parameter(Mandatory = $true)]
    [string]$Page
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Get-Location).Path
$frontendRoot = Join-Path $repoRoot "_frontend-$FrontendId"
$contentRoot = Join-Path $frontendRoot 'content'
$contractPath = Join-Path $frontendRoot 'publishing-contract.prompt.md'

if (-not (Test-Path -LiteralPath $frontendRoot -PathType Container)) {
    throw "Frontend not found: _frontend-$FrontendId"
}
if (-not (Test-Path -LiteralPath $contentRoot -PathType Container)) {
    throw "EDITED content directory not found: _frontend-$FrontendId/content"
}
if (-not (Test-Path -LiteralPath $contractPath -PathType Leaf)) {
    throw "Publishing contract not found: _frontend-$FrontendId/publishing-contract.prompt.md"
}

$normalizedPage = $Page.Replace('\', '/').TrimStart('./')
if ($normalizedPage.StartsWith("_frontend-$FrontendId/")) {
    $normalizedPage = $normalizedPage.Substring("_frontend-$FrontendId/".Length)
}
if ($normalizedPage.StartsWith('content/')) {
    $normalizedPage = $normalizedPage.Substring('content/'.Length)
}

$candidates = @()
$explicitPath = Join-Path $contentRoot $normalizedPage
if (Test-Path -LiteralPath $explicitPath -PathType Leaf) {
    $candidates = @(Get-Item -LiteralPath $explicitPath)
} else {
    $requestedLeaf = [System.IO.Path]::GetFileName($normalizedPage)
    $requestedStem = [System.IO.Path]::GetFileNameWithoutExtension($requestedLeaf)
    $candidates = @(
        Get-ChildItem -LiteralPath $contentRoot -File -Recurse |
            Where-Object {
                $_.Extension -in @('.qmd', '.md') -and
                ($_.Name -eq $requestedLeaf -or $_.BaseName -eq $requestedStem)
            }
    )
}

if ($candidates.Count -eq 0) {
    throw "No EDITED page matched '$Page' in _frontend-$FrontendId/content."
}
if ($candidates.Count -gt 1) {
    throw "Page name '$Page' is ambiguous. Use one exact path: $((
        $candidates |
            ForEach-Object { $_.FullName.Substring($frontendRoot.Length + 1).Replace('\\', '/') }
    ) -join ', ')"
}

$pageFile = $candidates[0]
$pageText = Get-Content -LiteralPath $pageFile.FullName -Raw
if ([regex]::IsMatch($pageText, '<meta\s+http-equiv=["'']refresh["'']')) {
    throw "The matched page is a REDIRECT stub. Refresh its RAW target with /update-frontend instead."
}

$relativePage = $pageFile.FullName.Substring($frontendRoot.Length + 1).Replace('\', '/')
$hash = (Get-FileHash -LiteralPath $pageFile.FullName -Algorithm SHA256).Hash.ToLowerInvariant()

[ordered]@{
    frontend_id = $FrontendId
    frontend_path = "_frontend-$FrontendId"
    edited_page = $relativePage
    edited_sha256 = $hash
    contract_path = "_frontend-$FrontendId/publishing-contract.prompt.md"
    intent_log_path = "_frontend-$FrontendId/README.md"
    bytes = $pageFile.Length
    last_write_time = $pageFile.LastWriteTime.ToString('o')
} | ConvertTo-Json
