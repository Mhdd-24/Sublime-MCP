# Install Package Control homepage packages from screenshot lists (Trending / New / Popular + RTS markdown).
$ErrorActionPreference = 'Continue'
$packagesDir = Join-Path $env:APPDATA 'Sublime Text\Packages'
$installedDir = Join-Path $env:APPDATA 'Sublime Text\Installed Packages'
$userDir = Join-Path $packagesDir 'User'
$pcSettings = Join-Path $userDir 'Package Control.sublime-settings'

$toInstall = @(
    # Trending
    'Browser Sync', 'View In Browser', 'Mermaid', 'SublimeLinter', 'Anaconda', 'rainbow_csv',
    'LiveReload', 'Alignment', 'Material Theme', 'Rust Enhanced',
    # New
    'Humalis', 'ShotLedger', 'CalorieMath', 'Unicode NFD Highlighter', 'Converter Studio',
    'Color Scheme - Steadfast', 'ArkTS', 'RTL Preview', 'Copy Path', 'ZotInstruct',
    # Popular (excluding Package Control — already present)
    'Theme - Brogrammer', 'SublimeCodeIntel', 'Japanize', 'SublimeREPL', 'Sass', 'Terminus', 'Vue',
    'DocBlockr', 'SublimeLinter-jshint',
    # RTS / setup guide
    'MarkdownPreview', 'MarkdownLivePreview', 'Package Control'
)

function Test-PackagePresent([string]$name) {
    $unpacked = Join-Path $packagesDir $name
    if ((Test-Path $unpacked) -and $name -ne 'User') { return $true }
  $pkgFile = Join-Path $installedDir ($name + '.sublime-package')
    if (Test-Path $pkgFile) { return $true }
    return $false
}

function Get-PcPackage([string]$name) {
    $url = 'https://packagecontrol.io/packages/' + [uri]::EscapeDataString($name) + '.json'
    try {
        return Invoke-RestMethod -Uri $url -TimeoutSec 45
    } catch {
        return $null
    }
}

function Install-FromGithub([string]$name, [string]$homepage) {
    if ($homepage -notmatch 'github\.com') { return "no-github" }
    if ($homepage -match 'github\.com/([^/]+/[^/#?]+)') {
        $repo = $Matches[1]
        $dest = Join-Path $packagesDir $name
        if (Test-Path (Join-Path $dest '.git')) {
            git -C $dest pull --ff-only 2>&1 | Out-Null
            return 'updated'
        }
        if (Test-Path $dest) { return 'exists' }
        git clone --depth 1 "https://github.com/$repo.git" $dest 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) { return 'cloned' }
        return 'clone-failed'
    }
    return 'bad-url'
}

$results = @()
$installedNames = New-Object System.Collections.Generic.List[string]

foreach ($name in ($toInstall | Select-Object -Unique)) {
    if (Test-PackagePresent $name) {
        $results += [pscustomobject]@{ Package = $name; Status = 'already-present' }
        $installedNames.Add($name)
        continue
    }

    $meta = Get-PcPackage $name
    if (-not $meta) {
        $results += [pscustomobject]@{ Package = $name; Status = 'not-found-on-pc' }
        continue
    }
    if ($meta.is_missing) {
        $results += [pscustomobject]@{ Package = $name; Status = 'missing-on-channel' }
        continue
    }

    $pcName = $meta.name
    $st = Install-FromGithub -name $pcName -homepage $meta.homepage
    if ($st -in 'cloned', 'updated', 'exists') {
        $installedNames.Add($pcName)
        $results += [pscustomobject]@{ Package = $pcName; Status = $st }
    } else {
        $results += [pscustomobject]@{ Package = $pcName; Status = $st }
    }
    Start-Sleep -Milliseconds 200
}

# Merge into Package Control installed_packages
$existing = @{ bootstrapped = $true; installed_packages = @(); in_process_packages = @() }
if (Test-Path $pcSettings) {
    try { $existing = Get-Content $pcSettings -Raw | ConvertFrom-Json } catch { }
}
$merged = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
foreach ($n in $existing.installed_packages) { [void]$merged.Add($n) }
foreach ($n in $installedNames) { [void]$merged.Add($n) }
[void]$merged.Add('Package Control')

$out = [ordered]@{
    bootstrapped = $true
    installed_packages = @($merged | Sort-Object)
    in_process_packages = @()
}
$json = ($out | ConvertTo-Json -Depth 5)
# Sublime prefers tabs for these files — minimal fix
$json = $json -replace ': ', "`t`: " -replace ',', ",`n"
Set-Content -Path $pcSettings -Value $json -Encoding UTF8

$results | Format-Table -AutoSize
Write-Host "`nPackage Control registered: $($merged.Count) packages"