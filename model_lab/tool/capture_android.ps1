[CmdletBinding()]
param(
    [switch]$Start,
    [string]$Serial,
    [string]$Adb = 'adb',
    [string]$Package = 'com.traversation.traversation_model_lab',
    [string]$EnginePackage,
    [ValidateRange(1,600)][int]$Seconds = 60,
    [ValidateRange(1,10)][int]$IntervalSeconds = 1,
    [string]$OutputDirectory = (Join-Path $PSScriptRoot '../results')
)
$ErrorActionPreference = 'Stop'
if (!$Start) {
    Write-Output 'PLAN ONLY: no ADB command has run.'
    Write-Output 'After explicit device-test authorization, pass -Start -Serial ACTUAL_SERIAL.'
    Write-Output 'Collects only package meminfo, battery temperature and thermalservice.'
    Write-Output 'Launch, model download, inference and audio playback remain manual.'
    return
}
if ($Serial -notmatch '^[A-Za-z0-9._:-]+$') { throw 'An explicit valid device serial is required.' }
foreach ($name in @($Package, $EnginePackage)) {
    if ($name -and $name -notmatch '^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$') {
        throw 'Invalid package identifier.'
    }
}
$captureDirectory = Join-Path $OutputDirectory ([DateTime]::UtcNow.ToString('yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $captureDirectory -Force | Out-Null
$metadata = @{ startedAtUtc=[DateTime]::UtcNow.ToString('o'); serial=$Serial;
    package=$Package; enginePackage=$EnginePackage; intervalSeconds=$IntervalSeconds;
    scope='manual on-device experiment; battery temperature is not SoC temperature' }
$metadata | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $captureDirectory 'session.json') -Encoding utf8
$timer = [Diagnostics.Stopwatch]::StartNew()
$index = 0
while ($timer.Elapsed.TotalSeconds -lt $Seconds) {
    $prefix = Join-Path $captureDirectory ('{0:D4}' -f $index)
    & $Adb -s $Serial shell dumpsys meminfo $Package | Set-Content -LiteralPath ($prefix+'.app-meminfo.txt') -Encoding utf8
    if ($LASTEXITCODE -ne 0) { throw 'ADB app meminfo failed. Capture stopped.' }
    if ($EnginePackage) {
        & $Adb -s $Serial shell dumpsys meminfo $EnginePackage | Set-Content -LiteralPath ($prefix+'.tts-meminfo.txt') -Encoding utf8
        if ($LASTEXITCODE -ne 0) { throw 'ADB engine meminfo failed. Capture stopped.' }
    }
    & $Adb -s $Serial shell dumpsys thermalservice | Set-Content -LiteralPath ($prefix+'.thermal.txt') -Encoding utf8
    & $Adb -s $Serial shell dumpsys battery | Set-Content -LiteralPath ($prefix+'.battery.txt') -Encoding utf8
    @{sample=$index; elapsedMs=$timer.ElapsedMilliseconds; atUtc=[DateTime]::UtcNow.ToString('o')} |
        ConvertTo-Json -Compress | Add-Content -LiteralPath (Join-Path $captureDirectory 'samples.jsonl') -Encoding utf8
    $index++
    Start-Sleep -Seconds $IntervalSeconds
}
Write-Output $captureDirectory
