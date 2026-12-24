param (
    [string]$IsoPath = (Join-Path $PSScriptRoot "win11.iso")
)

#Requires -RunAsAdministrator

Clear-Host
Write-Host "ClearifyOS WinPE Builder" 
Write-Host "ver 0.1 build 3" -ForegroundColor DarkGray

if (-not (Test-Path -Path $IsoPath -PathType Leaf)) {
    Write-Host "Файл образа $IsoPath не найден" -ForegroundColor Red
    Write-Host "Скопируйте образ Windows в корень скрипта, переименовав его в win11.iso, или укажите путь к образу через -IsoPath" -ForegroundColor Red
    exit 1
}

Write-Host "Выбранный образ: $IsoPath" -ForegroundColor DarkGray
Write-Host ""
Write-Host "Проверка зависимостей" -ForegroundColor White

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

Write-Host ""
Write-Host "Монитрование образа и поиск boot.wim" -ForegroundColor White

$FullIsoPath = (Resolve-Path -Path $IsoPath).Path
$MountResult = Mount-DiskImage -ImagePath $FullIsoPath -PassThru -ErrorAction SilentlyContinue
$DriveLetter = ($MountResult | Get-Volume).DriveLetter
Start-Sleep -Seconds 3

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
    Dismount-DiskImage -ImagePath $IsoPath -ErrorAction SilentlyContinue
    exit 1
}

Write-Host "boot.wim найден по пути: $BootWimPath" -ForegroundColor Green


# Copy-Item -Path $BootWimPath -Destination $PSScriptRoot