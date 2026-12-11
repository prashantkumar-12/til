<#
  til.ps1 - add today's "Today I Learned" note, rebuild the index, commit and push.

  Usage:
    .\til.ps1 -Topic python -Title "List comprehensions with if-else" -Note "Use [a if c else b for x in xs]..."
    .\til.ps1 -Topic git -Title "Undo last commit"          # opens the new file in Notepad to write the note
    .\til.ps1 -NoPush                                       # rebuild index and commit only
#>
param(
    [string]$Topic,
    [string]$Title,
    [string]$Note,
    [switch]$NoPush
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

function Get-Slug([string]$s) {
    (($s.ToLower() -replace '[^a-z0-9]+', '-').Trim('-'))
}

if ($Topic -and $Title) {
    $topicSlug = Get-Slug $Topic
    $date = Get-Date -Format 'yyyy-MM-dd'
    $dir = Join-Path $PSScriptRoot $topicSlug
    New-Item -ItemType Directory -Force $dir | Out-Null
    $file = Join-Path $dir ("$date-" + (Get-Slug $Title) + '.md')

    $body = if ($Note) { $Note } else { '_Write what you learned here._' }
    $content = "# $Title`n`n_Date: $date | Topic: $Topic`_`n`n$body`n"
    Set-Content -Path $file -Value $content -Encoding utf8

    if (-not $Note) { Start-Process notepad.exe $file -Wait }
    Write-Host "Created $file"
}

# Rebuild README index from all notes
$notes = Get-ChildItem -Recurse -Filter *.md | Where-Object { $_.Name -ne 'README.md' -and $_.DirectoryName -ne $PSScriptRoot }
$lines = @(
    '# Today I Learned',
    '',
    'Small things I learn every day: code, tools, tricks. One note a day.',
    '',
    "**Total notes: $($notes.Count)**",
    ''
)
foreach ($group in ($notes | Group-Object { $_.Directory.Name } | Sort-Object Name)) {
    $lines += "## $($group.Name)"
    $lines += ''
    foreach ($n in ($group.Group | Sort-Object Name -Descending)) {
        $first = (Get-Content $n.FullName -TotalCount 1) -replace '^#\s*', ''
        $rel = "$($group.Name)/$($n.Name)"
        $lines += "- [$first]($rel) - $($n.Name.Substring(0,10))"
    }
    $lines += ''
}
Set-Content -Path (Join-Path $PSScriptRoot 'README.md') -Value ($lines -join "`n") -Encoding utf8

git add -A
if (git status --porcelain) {
    $msg = if ($Title) { "TIL: $Title" } else { 'Update TIL index' }
    git commit -m $msg
    if (-not $NoPush) { git push }
} else {
    Write-Host 'Nothing new to commit.'
}
