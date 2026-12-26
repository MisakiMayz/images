<#
.SYNOPSIS
  上传图片到 GitHub 图床仓库 MisakiMayz/images，并输出 Markdown 链接。

.DESCRIPTION
  复制图片到 img/ 目录，按内容哈希生成不重复文件名，自动 git add / commit / push。
  默认输出 jsDelivr CDN 的 Markdown 链接，使用 -Raw 输出 raw.githubusercontent.com 链接。

.EXAMPLE
  .\upload.ps1 .\photo.png
.EXAMPLE
  .\upload.ps1 .\a.png .\b.jpg -Copy
.EXAMPLE
  .\upload.ps1 .\photo.png -Raw -Message "add photo"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
    [string[]]$Path,
    [string]$Message = "",
    [switch]$Raw,
    [switch]$Copy,
    [switch]$NoPush
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location -LiteralPath $repo

$imgDir = Join-Path $repo "img"
if (-not (Test-Path -LiteralPath $imgDir)) {
    New-Item -ItemType Directory -Path $imgDir -Force | Out-Null
}

$branch = (& git rev-parse --abbrev-ref HEAD 2>$null | Select-Object -First 1)
$branch = if ($branch) { $branch.Trim() } else { "" }
if (-not $branch -or $branch -eq "HEAD") { $branch = "main" }

$baseRaw = "https://raw.githubusercontent.com/MisakiMayz/images/$branch"
$baseCdn = "https://cdn.jsdelivr.net/gh/MisakiMayz/images@$branch"

$added = New-Object System.Collections.Generic.List[string]
$results = New-Object System.Collections.Generic.List[object]

foreach ($p in $Path) {
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) {
        Write-Warning "File not found, skipped: $p"
        continue
    }
    $item = Get-Item -LiteralPath $p
    $ext = $item.Extension.ToLowerInvariant()
    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $item.FullName).Hash.ToLowerInvariant()
    $short = $hash.Substring(0, 12)
    $base = [IO.Path]::GetFileNameWithoutExtension($item.Name)
    $base = ($base -replace '[^A-Za-z0-9._-]+', '-').Trim('-')
    if (-not $base) { $base = "image" }
    $file = "$base-$short$ext"
    $dest = Join-Path $imgDir $file
    $rel = "img/$file"

    $isNew = $false
    if (-not (Test-Path -LiteralPath $dest)) {
        Copy-Item -LiteralPath $item.FullName -Destination $dest
        $isNew = $true
    }
    $alreadyStaged = (& git ls-files --error-unmatch $rel 2>$null)
    if ($isNew -or -not $alreadyStaged) {
        if (-not $added.Contains($rel)) { $added.Add($rel) }
    }

    $url = if ($Raw) { "$baseRaw/$rel" } else { "$baseCdn/$rel" }
    $md = "![$base]($url)"
    $results.Add([pscustomobject]@{ File = $rel; Url = $url; Markdown = $md })
}

if ($added.Count -eq 0 -and $results.Count -eq 0) {
    Write-Warning "No files uploaded."
    exit 1
}

if ($added.Count -gt 0) {
    & git add -- $added
    if ($LASTEXITCODE -ne 0) { throw "git add failed." }

    if (-not $Message) {
        $names = $added | ForEach-Object { Split-Path $_ -Leaf }
        $Message = "Add image(s): " + ($names -join ", ")
    }
    & git commit -m $Message
    if ($LASTEXITCODE -ne 0) { throw "git commit failed." }

    if (-not $NoPush) {
        & git push origin $branch
        if ($LASTEXITCODE -ne 0) { throw "git push failed." }
    }
} else {
    Write-Host "Files already in repository; no new commit needed." -ForegroundColor Yellow
}

foreach ($r in $results) {
    Write-Output $r.Markdown
}

if ($Copy -and $results.Count -gt 0) {
    ($results | ForEach-Object { $_.Markdown }) -join "`n" | Set-Clipboard
    Write-Host "Markdown copied to clipboard." -ForegroundColor Green
}
