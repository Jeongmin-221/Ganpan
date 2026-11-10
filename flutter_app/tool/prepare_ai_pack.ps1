# Prepares the Play on-demand AI pack `hy_mt2_translation` for an AAB build.
#
# Places the existing, verified HY-C model in the pack's asset folder as a
# hard link (same NTFS volume: no second 1.13 GB copy). The folder is
# git-ignored. Nothing is downloaded.
#
#   powershell -File tool/prepare_ai_pack.ps1 -Source <path to Hy-MT2-1.8B-Q4_K_M.gguf>
#   powershell -File tool/prepare_ai_pack.ps1 -Remove   # drop the link again
param(
    [string]$Source,
    [switch]$Remove
)
$ErrorActionPreference = 'Stop'
$name = 'Hy-MT2-1.8B-Q4_K_M.gguf'
$bytes = 1133080448
$sha = 'dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699'
$target = Join-Path $PSScriptRoot "..\android\hy_mt2_translation\src\main\assets\models\$name"

if ($Remove) {
    # Removing a hard link never touches the source file's data.
    if (Test-Path $target) { Remove-Item -LiteralPath $target -Confirm:$false }
    Write-Output 'AI pack model link removed.'
    exit 0
}
if (-not $Source -or -not (Test-Path -LiteralPath $Source)) {
    throw 'Pass -Source with the path of the existing verified model file.'
}
$file = Get-Item -LiteralPath $Source
if ($file.Length -ne $bytes) { throw "Size mismatch: $($file.Length) (expected $bytes)" }
$hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLower()
if ($hash -ne $sha) { throw "SHA-256 mismatch: $hash" }

New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
if (Test-Path -LiteralPath $target) {
    if ((Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLower() -eq $sha) {
        Write-Output 'AI pack model already prepared.'
        exit 0
    }
    throw "A different file already exists at $target"
}
New-Item -ItemType HardLink -Path $target -Target $file.FullName | Out-Null
Write-Output "AI pack model linked: $target"
