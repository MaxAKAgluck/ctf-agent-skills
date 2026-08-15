# Install ctf-agent-skills for opencode / claude-code / generic agents.
# Copies each skill folder into the skills directories that exist,
# or all of them with -All.

param(
    [switch]$All,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$skillsSource = Join-Path $PSScriptRoot "..\skills"

$targets = @()
if ($All) {
    $targets = @(
        (Join-Path $env:USERPROFILE ".config\opencode\skills"),
        (Join-Path $env:USERPROFILE ".claude\skills"),
        (Join-Path $env:USERPROFILE ".agents\skills")
    )
} else {
    $candidates = @(
        (Join-Path $env:USERPROFILE ".config\opencode\skills"),
        (Join-Path $env:USERPROFILE ".claude\skills"),
        (Join-Path $env:USERPROFILE ".agents\skills")
    )
    foreach ($c in $candidates) {
        $parent = Split-Path $c -Parent
        if (Test-Path -LiteralPath $parent) { $targets += $c }
    }
    if ($targets.Count -eq 0) {
        Write-Host "No existing agent config found. Installing for opencode."
        $targets = @((Join-Path $env:USERPROFILE ".config\opencode\skills"))
    }
}

foreach ($target in $targets) {
    if (-not (Test-Path -LiteralPath $target)) {
        New-Item -ItemType Directory -Path $target -Force | Out-Null
    }
    foreach ($skill in Get-ChildItem -LiteralPath $skillsSource -Directory) {
        $dest = Join-Path $target $skill.Name
        if ((Test-Path -LiteralPath $dest) -and -not $Force) {
            Write-Host "skip (exists, use -Force): $dest"
            continue
        }
        if (Test-Path -LiteralPath $dest) {
            Remove-Item -LiteralPath $dest -Recurse -Force
        }
        Copy-Item -LiteralPath $skill.FullName -Destination $dest -Recurse
        Write-Host "installed: $dest"
    }
}

Write-Host "Done. Restart your agent to pick up new skills."
