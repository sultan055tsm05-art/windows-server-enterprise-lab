# 03 • Диагностика

[Главная](../README.md)

## Зависание на логотипе Windows

При запуске установщика индикатор загрузки остановился более чем на пять минут. В журнале VirtualBox были строки:

```text
HM: HMR3Init: Attempting fall back to NEM: VT-x is not available
NEM: NEMR3Init: Snail execution mode is active!
NEM: Successfully set up partition
```

Гипервизор Windows был активен, VBS имел статус 2. VirtualBox запустил ВМ через NEM. Установщик загрузился при повторном запуске с одним vCPU и выключенным 3D. Независимую проверку влияния каждого параметра не проводили. Причина зависания остаётся открытой.

## Службы и системное время

```powershell
Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2} -MaxEvents 10 |
    Format-List TimeCreated, Id, ProviderName, Message
Get-Service Spooler, iphlpsvc, PrintNotify | Select-Object Name, Status, StartType
Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Kernel-General'; Id=1} -MaxEvents 5 |
    Format-List RecordId, TimeCreated, Message
```

| Событие | Вывод и решение |
|---|---|
| Service Control Manager 7023 | Spooler сообщил о нехватке памяти, iphlpsvc о неготовности устройства. При повторной проверке обе службы Running. При повторении сверить события с загрузкой системы и расходом памяти. |
| Service Control Manager 7030 | PrintNotify помечена как интерактивная. Служба остановлена и имеет ручной запуск. Ограничения системы оставлены без изменений. |
| Kernel-General 1 | Две крупные коррекции времени выполнил VBoxService.exe. Причина исходного расхождения неизвестна. При анализе последовательности полезно сверять RecordId в одном журнале. |
| User32 1074 | Одна из перезагрузок запрошена установщиком Guest Additions. В проверенной выборке событий 41 и 6008 не обнаружено. |
