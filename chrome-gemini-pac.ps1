# 读同目录的 gemini-sidebar.pac，转成 data: URL 写进 Chrome 的 ProxyMode / ProxyPacUrl 策略。
# 默认写 HKCU；-Scope HKLM 写全局（需要管理员）；-Launch 只带参数启动一次，不改注册表；
# -Remove 只删这两个值，Chrome 里别的策略不动。
param(
    [string]$Proxy = "127.0.0.1:8080",
    [ValidateSet("HKCU", "HKLM")]
    [string]$Scope = "HKCU",
    [switch]$Launch,
    [switch]$Remove
)

$ErrorActionPreference = "Stop"
$pacFile = Join-Path $PSScriptRoot "gemini-sidebar.pac"
if ($Scope -eq "HKLM") {
    $regPath = "HKLM:\SOFTWARE\Policies\Google\Chrome"
} else {
    $regPath = "HKCU:\Software\Policies\Google\Chrome"
}

if ($Remove) {
    if (-not (Test-Path $regPath)) {
        Write-Host "[跳过] 没有 $regPath"
        exit 0
    }
    foreach ($name in @("ProxyMode", "ProxyPacUrl")) {
        if (Get-ItemProperty -Path $regPath -Name $name -ErrorAction SilentlyContinue) {
            Remove-ItemProperty -Path $regPath -Name $name
            Write-Host "[完成] 删掉 $Scope 下的 $name"
        }
    }
    Write-Host "[完成] 代理策略清掉了，Chrome 里其他策略没动"
    exit 0
}

if (-not (Test-Path -LiteralPath $pacFile -PathType Leaf)) {
    Write-Host "[错误] 找不到 $pacFile" -ForegroundColor Red
    exit 1
}
$pac = Get-Content -LiteralPath $pacFile -Raw -Encoding UTF8
$pac = $pac -replace "PROXY [0-9a-zA-Z\.\-]+:\d+", "PROXY $Proxy"
$b64 = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($pac))
$dataUrl = "data:application/x-ns-proxy-autoconfig;base64,$b64"

if ($Launch) {
    Write-Host "[1/1] 带 PAC 启动 Chrome..."
    Start-Process "chrome.exe" "--proxy-pac-url=`"$dataUrl`""
    Write-Host "[完成] 这次启动的 Chrome 按 PAC 走代理，关了不影响下一次"
    exit 0
}

if ($Scope -eq "HKLM") {
    $principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
    if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "[错误] 写 HKLM 得用管理员身份开 PowerShell" -ForegroundColor Red
        exit 1
    }
}

if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
Set-ItemProperty -Path $regPath -Name ProxyMode -Value "pac_script"
Set-ItemProperty -Path $regPath -Name ProxyPacUrl -Value $dataUrl
Write-Host "[完成] 已写入 $Scope 的 Chrome 策略（代理 $Proxy），重启 Chrome 生效"
