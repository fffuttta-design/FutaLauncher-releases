# FutaLauncher installer / updater (Velopack + GitHub Releases)
# 使い方: PowerShell で次を実行
#   [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; iex (irm 'https://raw.githubusercontent.com/fffuttta-design/FutaLauncher-releases/main/install.ps1')
#
# Velopack の Setup.exe をDLして実行する。インストール先は %LocalAppData%\FutaLauncherApp。
# アプリ登録・設定（%LocalAppData%\FutaLauncher の config.json / settings.json）はそのまま引き継がれる。
# 旧・自前更新方式（%LocalAppData%\FutaLauncher\FutaLauncher.exe）からは、この1回だけ手動で入れ直す。
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$repo = 'fffuttta-design/FutaLauncher-releases'

Write-Host '==== FutaLauncher インストール / 更新 (Velopack) ====' -ForegroundColor Cyan
$rel = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'FutaLauncher-Installer' }
$asset = $rel.assets | Where-Object { $_.name -like '*Setup.exe' } | Select-Object -First 1
if (-not $asset) { throw 'Setup.exe asset not found in latest release' }
Write-Host ("最新版: {0}" -f $rel.tag_name) -ForegroundColor Green

Get-Process FutaLauncher -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

$setup = Join-Path $env:TEMP $asset.name
Write-Host 'ダウンロード中...'
Invoke-WebRequest $asset.browser_download_url -OutFile $setup -UseBasicParsing
Write-Host 'インストール中...'
Start-Process $setup -Wait
Write-Host '完了。以後の更新はアプリが自動で行います（黒い窓は出ません）。' -ForegroundColor Cyan