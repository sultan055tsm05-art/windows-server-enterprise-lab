# 04 · Первый контроллер домена KAI

**31 декабря 2026 — 1 января 2027** · Windows Server 2019 · VirtualBox

На DC01 создан лес с единственным доменом `corp.kai.test`. До повышения сервер входил в WORKGROUP. Теперь вход выполнен под учётной записью домена KAI. DC01 хранит записываемую копию каталога и является глобальным каталогом. Второй контроллер пока в плане.

## Развёртывание

Перед установкой создан снимок 01-DC01-Pre-AD. Статический IPv4 сервера — 10.10.10.10/24, шлюз — 10.10.10.1. В лаборатории использована следующая последовательность для первого сервера. Повторно запускать её на действующем контроллере нельзя.

```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
$ADConfig = @{
    DomainName = 'corp.kai.test'
    DomainNetbiosName = 'KAI'
    ForestMode = 'WinThreshold'
    DomainMode = 'WinThreshold'
    InstallDNS = $true
    SafeModeAdministratorPassword = Read-Host 'DSRM password' -AsSecureString
}
Test-ADDSForestInstallation @ADConfig | Format-List *
```

При первой проверке возникла ошибка пароля DSRM. После повторного ввода пароля проверка вернула Success. Предупреждение о делегировании DNS ожидаемо для отдельного леса без управляемой родительской зоны kai.test. Только после успешной проверки выполнена команда повышения с перезагрузкой.

```powershell
Install-ADDSForest @ADConfig
```

## Проверенные результаты

| Проверка | Наблюдение |
|---|---|
| Get-ADForest, Get-ADDomain | Windows2016Forest и Windows2016Domain, NetBIOS KAI |
| netdom query fsmo | Schema Master, Domain Naming Master, PDC Emulator, RID Master и Infrastructure Master на DC01 |
| Get-DnsServerZone | corp.kai.test с областью Domain и _msdcs.corp.kai.test с областью Forest. Обе зоны интегрированы в AD, динамические обновления Secure |
| Resolve-DnsName | A для DC01 указывает на 10.10.10.10. SRV для LDAP и Kerberos указывают на DC01, порты 389 и 88 |
| DNS-клиент | IPv4 10.10.10.10, IPv6 ::1. Внешнее разрешение проверено запросом google.com. Перенаправитель DNS — домашний маршрутизатор |
| nltest /dsgetdc:corp.kai.test | Обнаружен DC01 с флагами GC, KDC, WRITABLE и PDC |
| Get-SmbShare | SYSVOL и NETLOGON в состоянии Online |
| dcdiag | DnsBasic и DnsRecordRegistration пройдены. DFSREvent требует повторной проверки |
| repadmin | Партнёров нет. Межсерверную репликацию можно проверить после добавления DC02 |

## Источник времени

После повышения W32Time показывала Local CMOS Clock. На PDC корневого домена проверена доступность time.windows.com и задан внешний источник для стенда.

```powershell
w32tm /stripchart /computer:time.windows.com /dataonly /samples:5
w32tm /config /manualpeerlist:"time.windows.com,0x8" /syncfromflags:manual /reliable:yes /update
Restart-Service W32Time
w32tm /resync /rediscover
w32tm /query /status
```

01.01.2027 в 00:26:14 зафиксирована успешная синхронизация с time.windows.com. Клиент DC01 показал Stratum 5, партнёр — Stratum 4.

## Расследование DFSREvent

31 декабря служба зарегистрировала ошибки WMI (6104) и связи с AD (1202). В 22:25 зафиксированы успешная регистрация WMI (6102) и связь с DC01 (1206). В 22:25:51 появилось предупреждение 6016, в 22:25:54 инициализирован SYSVOL (4602), в 22:30:52 обновлена конфигурация (6018).

На 01.01.2027 в 01:26 тест DFSREvent ещё не пройден. Старые записи попадают в окно 24 часов. Проверить состояние SYSVOL и новые события, затем повторить тест после выхода последнего предупреждения из окна. Журнал сохранить. Не делать вывод о работоспособности межсерверной репликации по локальной проверке.

[Скрипт для повторной диагностики DC01](../powershell/Test-DC01.ps1) · [Справка Microsoft по DCDiag](https://learn.microsoft.com/en-us/windows-server/administration/windows-commands/dcdiag)
