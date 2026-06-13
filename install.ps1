# FutaLauncher installer / updater (GitHub Releases, Drive-free)
# 使い方: PowerShell で次を実行
#   [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; iex (irm 'https://raw.githubusercontent.com/fffuttta-design/FutaLauncher-releases/main/install.ps1')
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$repo = 'fffuttta-design/FutaLauncher-releases'
$dir  = Join-Path $env:LOCALAPPDATA 'FutaLauncher'
$exe  = Join-Path $dir 'FutaLauncher.exe'

Write-Host '==== FutaLauncher インストール / 更新 (GitHub) ====' -ForegroundColor Cyan
$rel = Invoke-RestMethod "https://api.github.com/repos/$repo/releases/latest" -Headers @{ 'User-Agent' = 'FutaLauncher-Installer' }
$asset = $rel.assets | Where-Object { $_.name -eq 'FutaLauncher.exe' } | Select-Object -First 1
if (-not $asset) { throw 'FutaLauncher.exe asset not found in latest release' }
Write-Host ("最新版: {0}" -f $rel.tag_name) -ForegroundColor Green

Write-Host '動作中の FutaLauncher を終了します...'
Get-Process FutaLauncher -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

New-Item -ItemType Directory -Force -Path $dir | Out-Null
Write-Host 'ダウンロード中...'
Invoke-WebRequest $asset.browser_download_url -OutFile $exe -UseBasicParsing
Write-Host ("導入完了: {0}" -f $exe) -ForegroundColor Green

# デスクトップにショートカット作成（次回からこれで起動）
try {
    $lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'FutaLauncher.lnk'
    $w = New-Object -ComObject WScript.Shell
    $s = $w.CreateShortcut($lnk)
    $s.TargetPath = $exe
    $s.WorkingDirectory = $dir
    $s.Save()
    Write-Host ("ショートカット作成: {0}" -f $lnk) -ForegroundColor DarkGray
} catch { }

Start-Process $exe
Write-Host '起動しました。以後の更新は全自動（GitHub経由）です。' -ForegroundColor Cyan