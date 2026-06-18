# itch.io 업로드용 ZIP 패키징
# 사용법: Godot에서 Web export 후 → .\export\package_itch.ps1

$ErrorActionPreference = "Stop"
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$WebDir = Join-Path $ProjectRoot "export\web"
$ZipPath = Join-Path $ProjectRoot "export\SerenityRyokanGarden_itch.zip"

if (-not (Test-Path (Join-Path $WebDir "index.html"))) {
    Write-Error "export/web/index.html 없음. Godot → Project → Export → HTML5 Web (itch.io) 먼저 실행하세요."
}

if (Test-Path $ZipPath) {
    Remove-Item $ZipPath -Force
}

$files = Get-ChildItem -Path $WebDir -File
if ($files.Count -eq 0) {
    Write-Error "export/web 폴더가 비어 있습니다."
}

Compress-Archive -Path (Join-Path $WebDir "*") -DestinationPath $ZipPath -Force

Write-Host "✅ itch.io ZIP 생성 완료"
Write-Host "   경로: $ZipPath"
Write-Host "   파일: $($files.Count)개"
Write-Host ""
Write-Host "itch.io 업로드:"
Write-Host "  1. New Project → Kind: HTML"
Write-Host "  2. Upload: CozyNeonRainCafe_itch.zip"
Write-Host "  3. Embed options → Viewport: 1280 x 720 (또는 Match canvas)"