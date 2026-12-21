# ClearifyOS PE Builder

### Скрипт сборки кастомной WinPE на основе любого boot.wim образа Windows 11

# Запуск
Запуск скрипта без аргументов (.iso файл должен лежать в корне скрипта с названием win11.iso)
```powershell
./builder.ps1
```
Также можно указать конкретный образ
```powershell
./builder.ps1 -IsoPath "C:\path\to\iso.iso"
```