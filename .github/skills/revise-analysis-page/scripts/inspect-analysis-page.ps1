param(
    [Parameter(Mandatory = $true)]
    [string]$Page
)

$ErrorActionPreference = 'Stop'

$repoRoot = (Get-Location).Path
$analysisRoot = Join-Path $repoRoot 'analysis'

if (-not (Test-Path -LiteralPath $analysisRoot -PathType Container)) {
    throw 'Analysis directory not found: analysis/'
}

$normalizedPage = $Page.Replace('\', '/').TrimStart('./')
if ($normalizedPage.StartsWith('analysis/')) {
    $normalizedPage = $normalizedPage.Substring('analysis/'.Length)
}

$candidates = @()
$explicitPath = Join-Path $analysisRoot $normalizedPage
if (Test-Path -LiteralPath $explicitPath -PathType Leaf) {
    $candidates = @(Get-Item -LiteralPath $explicitPath)
} else {
    $requestedLeaf = [System.IO.Path]::GetFileName($normalizedPage)
    $requestedStem = [System.IO.Path]::GetFileNameWithoutExtension($requestedLeaf)
    $candidates = @(
        Get-ChildItem -LiteralPath $analysisRoot -Filter '*.qmd' -File -Recurse |
            Where-Object {
                $_.Name -eq $requestedLeaf -or $_.BaseName -eq $requestedStem
            }
    )
}

if ($candidates.Count -eq 0) {
    throw "No analysis QMD matched '$Page' in analysis/."
}
if ($candidates.Count -gt 1) {
    throw "Analysis page '$Page' is ambiguous. Use one exact path: $((
        $candidates |
            ForEach-Object { $_.FullName.Substring($repoRoot.Length + 1).Replace('\', '/') }
    ) -join ', ')"
}

$pageFile = $candidates[0]
$relativePage = $pageFile.FullName.Substring($repoRoot.Length + 1).Replace('\', '/')
if ($relativePage.StartsWith('analysis/eda-1/')) {
    throw 'analysis/eda-1 is a protected style reference and cannot be revised.'
}

$analysisDir = $pageFile.Directory.FullName
$scriptPath = Join-Path $analysisDir ($pageFile.BaseName + '.R')
$contractPath = Join-Path $analysisDir 'report-contract.prompt.md'
$intentPath = Join-Path $analysisDir 'README.md'

$scriptExists = Test-Path -LiteralPath $scriptPath -PathType Leaf
$contractExists = Test-Path -LiteralPath $contractPath -PathType Leaf
$intentExists = Test-Path -LiteralPath $intentPath -PathType Leaf
$pageHash = (Get-FileHash -LiteralPath $pageFile.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
$scriptHash = if ($scriptExists) {
    (Get-FileHash -LiteralPath $scriptPath -Algorithm SHA256).Hash.ToLowerInvariant()
} else {
    $null
}

[ordered]@{
    analysis_page = $relativePage
    qmd_sha256 = $pageHash
    r_script = if ($scriptExists) {
        $scriptPath.Substring($repoRoot.Length + 1).Replace('\', '/')
    } else {
        $null
    }
    r_sha256 = $scriptHash
    contract_path = if ($contractExists) {
        $contractPath.Substring($repoRoot.Length + 1).Replace('\', '/')
    } else {
        $null
    }
    intent_path = if ($intentExists) {
        $intentPath.Substring($repoRoot.Length + 1).Replace('\', '/')
    } else {
        $null
    }
    qmd_bytes = $pageFile.Length
    qmd_last_write_time = $pageFile.LastWriteTime.ToString('o')
} | ConvertTo-Json
