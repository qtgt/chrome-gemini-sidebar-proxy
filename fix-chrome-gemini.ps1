<#
Chrome 的 Local State 里有两处地区标记和一处 glic 开关，把前两个改成 us、后一个改成 true，
侧边栏才有机会出来。Chrome 退出时会写回这个文件，所以改完要锁成只读。
第一次运行会在同目录留一份 Local State.bak，-Restore 用备份覆盖回去并解锁。
#>
param(
    [switch]$Restore
)

$ErrorActionPreference = "Stop"
$localState = Join-Path $env:LOCALAPPDATA "Google\Chrome\User Data\Local State"
$backup = "$localState.bak"

if (-not (Test-Path -LiteralPath $localState -PathType Leaf)) {
    Write-Host "[错误] 没找到 Chrome 的 Local State: $localState" -ForegroundColor Red
    exit 1
}

if ($Restore) {
    if (-not (Test-Path -LiteralPath $backup -PathType Leaf)) {
        Write-Host "[错误] 没有备份文件: $backup" -ForegroundColor Red
        exit 1
    }
    Set-ItemProperty -LiteralPath $localState -Name IsReadOnly -Value $false
    Copy-Item -LiteralPath $backup -Destination $localState -Force
    Write-Host "[完成] 已用备份还原 Local State" -ForegroundColor Green
    exit 0
}

Write-Host "[1/3] 关闭 Chrome..."
Get-Process -Name "chrome" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

Write-Host "[2/3] 备份并修改 Local State..."
if (-not (Test-Path -LiteralPath $backup -PathType Leaf)) {
    Copy-Item -LiteralPath $localState -Destination $backup -Force
    Write-Host "    备份 -> Local State.bak" -ForegroundColor DarkGray
}
Set-ItemProperty -LiteralPath $localState -Name IsReadOnly -Value $false
$text = [System.IO.File]::ReadAllText($localState, [System.Text.Encoding]::UTF8)
$text = $text -replace '"variations_country"\s*:\s*"[^"]*"', '"variations_country":"us"'
$text = $text -replace '"variations_permanent_consistency_country"\s*:\s*"[^"]*"', '"variations_permanent_consistency_country":"us"'
$text = $text -replace '"is_glic_eligible"\s*:\s*false', '"is_glic_eligible":true'
[System.IO.File]::WriteAllText($localState, $text, (New-Object System.Text.UTF8Encoding($false)))

Write-Host "[3/3] 设为只读..."
Set-ItemProperty -LiteralPath $localState -Name IsReadOnly -Value $true
Write-Host "[完成] 改好了，开着代理重新打开 Chrome" -ForegroundColor Green
