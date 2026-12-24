#Requires -RunAsAdministrator
param (
    [string]$IsoPath = (Join-Path $PSScriptRoot "win11.iso")
)

$DeploymentTools = "C:\Program Files (x86)\Windows Kits\10\Assessment and Deployment Kit\Deployment Tools"
$oscdimgPath = Join-Path -Path $DeploymentTools -ChildPath "amd64\Oscdimg\oscdimg.exe"
$bootbinsPath = Join-Path -Path $DeploymentTools -ChildPath "amd64\Oscdimg"

Clear-Host
Write-Host "ClearifyOS WinPE Builder" 
Write-Host "ver 0.1 build 4" -ForegroundColor DarkGray

if (-not (Test-Path -Path $IsoPath -PathType Leaf)) {
    Write-Host "Файл образа $IsoPath не найден" -ForegroundColor Red
    Write-Host "Скопируйте образ Windows в корень скрипта, переименовав его в win11.iso, или укажите путь к образу через -IsoPath" -ForegroundColor Red
    exit 1
}

Write-Host "Выбранный образ: $IsoPath" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Проверка зависимостей Windows ADK" -ForegroundColor White
Write-Host "Проверка oscdimg.."


if (-not (Get-Command "oscdimg" -ErrorAction SilentlyContinue)) {
    Write-Host "oscdimg не найден в PATH" -ForegroundColor DarkGray
    if (Test-Path -Path "$oscdimgPath") {
       Write-Host "oscdimg найден в $oscdimgPath" -ForegroundColor Green
       $oscdimg = $oscdimgPath
    } else {
        Write-Host "oscdimg не найден. Работа скрипта остановлена." -ForegroundColor Red
        Write-Host "Установите официальный пакет Windows ADK от Microsoft, а также надстройку для Windows PE"
        Write-Host "https://learn.microsoft.com/ru-ru/windows-hardware/get-started/adk-install"
        exit 1
    }
} else {
    Write-Host "oscdimg установлен!" -ForegroundColor Green
    $oscdimg = (Get-Command "oscdimg" -ErrorAction SilentlyContinue).Source
}

Write-Host "Проверка bootbins.."
$bootbinsFiles = @(
    "efisys.bin"
    "efisys_EX.bin"
    "efisys_noprompt.bin"
    "efisys_noprompt_EX.bin"
    "etfsboot.com"
)

foreach ($bootbin in $bootbinsFiles) {
    $BinPath = Join-Path -Path $bootbinsPath -ChildPath $bootbin
    
    if (Test-Path -Path $BinPath) {
        Write-Host "$bootbin найден в $BinPath" -ForegroundColor Green
    } else {
        Write-Host "$bootbin не найден. Работа скрипта остановлена." -ForegroundColor Red
        Write-Host "Установите официальный пакет Windows ADK от Microsoft, а также надстройку для Windows PE"
        Write-Host "https://learn.microsoft.com/ru-ru/windows-hardware/get-started/adk-install"
        exit 1
    }
}

Write-Host ""
Write-Host "Монтирование образа и поиск boot.wim" -ForegroundColor White

$FullIsoPath = (Resolve-Path -Path $IsoPath).Path
$MountResult = Mount-DiskImage -ImagePath $FullIsoPath -PassThru -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3
$DriveLetter = ($MountResult | Get-Volume).DriveLetter

if (-not $DriveLetter) {
    Write-Host "Ошибка: не удалось получить букву диска для смонтированного ISO!" -ForegroundColor Red
    Write-Host "Возможно образ повреждён" -ForegroundColor Red
    Dismount-DiskImage -ImagePath $FullIsoPath -ErrorAction SilentlyContinue
    exit 1
}

$IsoRoot = "${DriveLetter}:\"
Write-Host "ISO смонтирован как диск $IsoRoot" -ForegroundColor Green

$BootWimPath = Join-Path -Path $IsoRoot -ChildPath "sources\boot.wim"

if (-not (Test-Path -Path $BootWimPath)) {
    Write-Host "Файл boot.wim не найден в $BootWimPath. Образ будет размонтирован." -ForegroundColor Red
    Dismount-DiskImage -ImagePath $FullIsoPath -ErrorAction SilentlyContinue
    exit 1
}

Write-Host "boot.wim найден по пути: $BootWimPath" -ForegroundColor Green

# Dev Only
# New-Item -ItemType Directory -Path tmp
# $tempDir = Join-Path -Path $PSScriptRoot -ChildPath tmp
# Write-Host $tempDir

# Copy-Item -Path $BootWimPath -Destination $PSScriptRoot