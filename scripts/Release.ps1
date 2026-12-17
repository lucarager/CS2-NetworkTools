<#
.SYNOPSIS
Builds a release's changelog from the entries in NetworkTools.Mod/Properties/Changelog/unreleased.

.DESCRIPTION
Without -Version, checks every entry and prints the changelog the next release would get. Writes
nothing. CI runs it this way.

With -Version, writes Properties/Changelog/<Version>.md, deletes the entries it used, and sets
<Version> in NetworkTools.csproj. The next build copies both into PublishConfiguration.xml. It
doesn't commit, so the result can be reviewed with git diff first.

Entries are ordered New, Improved, Fix, and within a category by when their file was first
committed.

.PARAMETER Version
The version to release, as major.minor.patch. Must be higher than the csproj's current version.

.PARAMETER Note
Lines to put above the entries, such as "Updated for game version 1.8".

.EXAMPLE
pwsh ./scripts/Release.ps1

.EXAMPLE
pwsh ./scripts/Release.ps1 -Version 1.7.1

.EXAMPLE
pwsh ./scripts/Release.ps1 -Version 1.8.0 -Note 'Updated for game version 1.8'
#>
#Requires -Version 7.0
[CmdletBinding()]
param(
    [ValidatePattern('^\d+\.\d+\.\d+$')]
    [string] $Version,

    [string[]] $Note = @()
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$modDir = Join-Path $root 'NetworkTools.Mod'
$changelogDir = Join-Path $modDir 'Properties/Changelog'
$unreleasedDir = Join-Path $changelogDir 'unreleased'
$csproj = Join-Path $modDir 'NetworkTools.csproj'

$categories = @('New', 'Improved', 'Fix')
$entryPattern = '^- (New|Improved|Fix)( \([^)]+\))?: \S'

$problems = [System.Collections.Generic.List[object]]::new()

function Add-Problem([string] $File, [int] $Line, [string] $Message) {
    $problems.Add([pscustomobject]@{ File = $File; Line = $Line; Message = $Message })
}

function Get-RelativePath([string] $Path) {
    [System.IO.Path]::GetRelativePath($root, $Path).Replace('\', '/')
}

# The Unix time of the commit that added the file. Files not committed yet sort last.
function Get-AddedTime([string] $Path) {
    $time = git -C $root log --diff-filter=A --format=%ct -1 -- $Path 2>$null
    if ($time) { [long]$time } else { [long]::MaxValue }
}

# --- Read the entries -----------------------------------------------------------------------

$files = @(
    Get-ChildItem -Path $unreleasedDir -Filter '*.md' -File |
        Where-Object Name -ne 'README.md' |
        Sort-Object Name
)

$entries = [System.Collections.Generic.List[object]]::new()

foreach ($file in $files) {
    $relative = Get-RelativePath $file.FullName
    $added = Get-AddedTime $file.FullName
    $current = $null
    $lineNumber = 0
    $count = 0

    foreach ($line in Get-Content -LiteralPath $file.FullName) {
        $lineNumber++
        if ($line.Trim() -eq '') {
            continue
        }

        if ($line -match $entryPattern) {
            $current = [pscustomobject]@{
                Category = $Matches[1]
                Added    = $added
                File     = $file.Name
                Lines    = [System.Collections.Generic.List[string]]::new()
            }
            $current.Lines.Add($line.TrimEnd())
            $entries.Add($current)
            $count++
        }
        elseif ($line -match '^- ') {
            Add-Problem $relative $lineNumber "An entry starts with '- New:', '- Improved:' or '- Fix:', with an optional scope, e.g. '- Fix (Slope tool): ...'."
            $current = $null
        }
        elseif ($line -match '^\s+\S' -and $null -ne $current) {
            $current.Lines.Add($line.TrimEnd())
        }
        else {
            Add-Problem $relative $lineNumber "Each line is an entry ('- New: ...') or an indented line continuing the entry above it."
            $current = $null
        }
    }

    if ($count -eq 0 -and -not ($problems | Where-Object File -eq $relative)) {
        Add-Problem $relative 1 'The file has no entries.'
    }
}

if ($problems.Count -gt 0) {
    foreach ($problem in $problems) {
        if ($env:GITHUB_ACTIONS) {
            Write-Host "::error file=$($problem.File),line=$($problem.Line)::$($problem.Message)"
        }
        else {
            Write-Host "$($problem.File):$($problem.Line): $($problem.Message)" -ForegroundColor Red
        }
    }
    Write-Host "See NetworkTools.Mod/Properties/Changelog/unreleased/README.md for the format."
    exit 1
}

# --- Compose the changelog -------------------------------------------------------------------

$sorted = @(
    $entries | Sort-Object -Stable `
        @{ Expression = { [array]::IndexOf($categories, $_.Category) } },
        Added,
        File
)

$title = if ($Version) { $Version } else { 'Unreleased' }
$output = [System.Collections.Generic.List[string]]::new()
$output.Add("# $title")
$output.Add('')
foreach ($line in $Note) {
    $output.Add($line)
    $output.Add('')
}
foreach ($entry in $sorted) {
    $output.AddRange($entry.Lines)
}
$text = (($output -join "`n").TrimEnd()) + "`n"

if (-not $Version) {
    Write-Host "$($files.Count) file(s), $($entries.Count) entries. The next changelog:"
    Write-Host ''
    Write-Host $text
    exit 0
}

# --- Release -------------------------------------------------------------------------------

if ($entries.Count -eq 0 -and $Note.Count -eq 0) {
    Write-Host 'Nothing to release: no entries in unreleased/ and no -Note.' -ForegroundColor Red
    exit 1
}

$target = Join-Path $changelogDir "$Version.md"
if (Test-Path -LiteralPath $target) {
    Write-Host "$(Get-RelativePath $target) already exists." -ForegroundColor Red
    exit 1
}

$projectBytes = [System.IO.File]::ReadAllBytes($csproj)
$hasBom = $projectBytes.Length -ge 3 -and $projectBytes[0] -eq 0xEF -and $projectBytes[1] -eq 0xBB -and $projectBytes[2] -eq 0xBF
$project = [System.IO.File]::ReadAllText($csproj)
$versionMatch = [regex]::Match($project, '<Version>([^<]+)</Version>')
if (-not $versionMatch.Success) {
    Write-Host "No <Version> in $(Get-RelativePath $csproj)." -ForegroundColor Red
    exit 1
}
$currentVersion = $versionMatch.Groups[1].Value
if ([version]$Version -le [version]$currentVersion) {
    Write-Host "$Version isn't higher than the current version, $currentVersion." -ForegroundColor Red
    exit 1
}

$utf8 = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText($target, $text, $utf8)

$project = $project.Remove($versionMatch.Groups[1].Index, $versionMatch.Groups[1].Length).Insert($versionMatch.Groups[1].Index, $Version)
[System.IO.File]::WriteAllText($csproj, $project, [System.Text.UTF8Encoding]::new($hasBom))

foreach ($file in $files) {
    git -C $root ls-files --error-unmatch -- $file.FullName *> $null
    if ($LASTEXITCODE -eq 0) {
        git -C $root rm -q -- $file.FullName
    }
    else {
        Remove-Item -LiteralPath $file.FullName
    }
}

Write-Host "Prepared $Version (was $currentVersion): $($entries.Count) entries from $($files.Count) file(s)."
Write-Host "  Wrote   $(Get-RelativePath $target)"
Write-Host "  Updated $(Get-RelativePath $csproj)"
Write-Host ''
Write-Host 'Next: review with git diff, build Release and publish, then commit:'
Write-Host "  git add NetworkTools.Mod/NetworkTools.csproj NetworkTools.Mod/Properties && git commit -m 'chore: release $Version' && git tag v$Version"
