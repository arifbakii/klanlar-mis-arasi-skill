$ErrorActionPreference = "Stop"

$SourceDir = Join-Path $PSScriptRoot "skills\klanlar-mis-arasi"
$TargetDir = Join-Path $env:USERPROFILE ".gemini\config\skills\klanlar-mis-arasi"

if (-not (Test-Path $SourceDir)) {
    Write-Error "Kaynak klasör bulunamadı: $SourceDir"
    exit 1
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
Copy-Item -Path (Join-Path $SourceDir "SKILL.md") -Destination (Join-Path $TargetDir "SKILL.md") -Force

Write-Host "Kurulum tamamlandı!" -ForegroundColor Green
Write-Host "Skill konumu: $TargetDir\SKILL.md"
Write-Host "Artık Antigravity'de 'mis arası at' veya 'mis treni geliyor' demen yeterli."
