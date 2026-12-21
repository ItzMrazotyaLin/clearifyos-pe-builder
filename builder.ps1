param (
    [string]$IsoPath = (Join-Path $PSScriptRoot "win11.iso")
)

Clear-Host
Write-Host "ClearifyOS WinPE Builder" 
Write-Host "ver 0.1 build 1" -ForegroundColor DarkGray

if (-not (Test-Path -Path $IsoPath -PathType Leaf)) {
    Write-Host "Файл образа $IsoPath не найден" -ForegroundColor Red
    Write-Host "Скопируйте образ Windows в корень скрипта, переименовав его в win11.iso, или укажите путь к образу через -IsoPath" -ForegroundColor Red
    exit 1
}

Write-Host "Найден образ: $IsoPath" -ForegroundColor Green
