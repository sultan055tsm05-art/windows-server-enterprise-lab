# 01 • Подготовка DC01

[Главная](../README.md) · [Сеть](02-network.md)

В VirtualBox 7.2.12 создана ВМ DC1 с 4 ГБ ОЗУ и динамическим диском VDI на 60 ГБ. После [зависания установщика](03-troubleshooting.md) для стенда оставлен один виртуальный процессор.

![Выбор Windows Server 2019 Standard Evaluation с рабочим столом](../screenshots/edition.webp)

Установлена редакция с рабочим столом, версия ОС 10.0.17763. После установки Guest Additions служба VBoxService перешла в состояние Running. Создан снимок `00-Clean-Installation`.

## Инвентаризация

В Windows PowerShell внутри ВМ выполнены проверки.

```powershell
Get-ComputerInfo | Select-Object WindowsProductName, OsVersion, CsName, CsDomain, CsPartOfDomain
Get-WindowsFeature AD-Domain-Services, DNS, DHCP, FS-FileServer, Web-Server
Get-Service VBoxService, EventLog, W32Time, MpsSvc
```

Первичная проверка показала WORKGROUP и CsPartOfDomain = False. У всех пяти запрошенных ролей и служб ролей состояние Available. Служба Dhcp на этом этапе работала как клиент.

## Изменения

На этапе подготовки локальный администратор выполнил следующие команды внутри ВМ. Последняя перезагружает сервер.

```powershell
Set-TimeZone -Id "Qyzylorda Standard Time"
Rename-Computer -NewName "DC01"
Restart-Computer
```

После входа команда hostname вернула DC01. Проверка Get-TimeZone показала UTC+05:00. Источником времени в выводе w32tm был time.windows.com. После настройки сети создан снимок `01-DC01-Pre-AD`.

Снимок позволяет вернуть состояние этой ВМ до установки доменных служб. Параметры общей сети VirtualBox проверяются на хосте отдельно.
