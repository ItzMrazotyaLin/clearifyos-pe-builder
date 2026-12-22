param (
    [string]$IsoPath = (Join-Path $PSScriptRoot "win11.iso")
)

#Requires -RunAsAdministrator

Clear-Host
Write-Host "ClearifyOS WinPE Builder" 
Write-Host "ver 0.1 build 1" -ForegroundColor DarkGray

if (-not (Test-Path -Path $IsoPath -PathType Leaf)) {
    Write-Host "Файл образа $IsoPath не найден" -ForegroundColor Red
    Write-Host "Скопируйте образ Windows в корень скрипта, переименовав его в win11.iso, или укажите путь к образу через -IsoPath" -ForegroundColor Red
    exit 1
}

Write-Host "Найден образ: $IsoPath" -ForegroundColor Green

if (-not (Get-Command "oscdimg" -ErrorAction SilentlyContinue)) {
    Write-Host "oscdimg не найден в PATH" -ForegroundColor DarkGray
    if (Test-Path -Path "C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe") {
       Write-Host "oscdimg наден в C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg" -ForegroundColor Green
       $oscdimg = "C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools\amd64\Oscdimg\oscdimg.exe"
    } else {
        Write-Host "oscdimg не найден. Пожалуйста, установите пакет Windows ADK."
        exit 1
    }
} else {
    Write-Host "oscdimg установлен!" -ForegroundColor Green
    $oscdimg = (Get-Command "oscdimg" -ErrorAction SilentlyContinue).Source
}