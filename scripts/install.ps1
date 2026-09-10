# Install ctf-agent-skills for opencode / claude-code / codex / generic agents.
#   install.ps1            -> global, auto-detects which agents are configured
#   install.ps1 -All       -> global, installs for every supported agent
#   install.ps1 -Project C:\path\to\ctf-folder
#                          -> project-scoped: copies into <path>\.agents\skills
#                             and <path>\.claude\skills (Codex, opencode,
#                             Claude Code discover these from the folder)
#   -Uninstall removes the skills again (same targeting: -All / -Project apply)

param(
    [switch]$All,
    [switch]$Force,
    [string]$Project,
    [switch]$Uninstall
)

$ErrorActionPreference = "Stop"
$skillsSource = Join-Path $PSScriptRoot "..\skills"

$targets = @()
if ($Project) {
    if (-not (Test-Path -LiteralPath $Project)) {
        throw "Project path not found: $Project"
    }
    $targets = @(
        (Join-Path $Project ".agents\skills"),
        (Join-Path $Project ".claude\skills")
    )
} elseif ($All) {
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
    if ($Uninstall) {
        if (-not (Test-Path -LiteralPath $target)) {
            Write-Host "not found (skip): $target"
            continue
        }
        foreach ($skill in Get-ChildItem -LiteralPath $skillsSource -Directory) {
            $dest = Join-Path $target $skill.Name
            if (Test-Path -LiteralPath $dest) {
                Remove-Item -LiteralPath $dest -Recurse -Force
                Write-Host "removed: $dest"
            }
        }
        if (-not (Get-ChildItem -LiteralPath $target -ErrorAction SilentlyContinue)) {
            Remove-Item -LiteralPath $target -Force
            Write-Host "removed empty dir: $target"
            if ($Project) {
                $parent = Split-Path $target -Parent
                if (-not (Get-ChildItem -LiteralPath $parent -ErrorAction SilentlyContinue)) {
                    Remove-Item -LiteralPath $parent -Force
                    Write-Host "removed empty dir: $parent"
                }
            }
        }
        continue
    }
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

if ($Uninstall) { Write-Host "Done." } else { Write-Host "Done. Restart your agent to pick up new skills." }
