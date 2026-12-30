# Run in Windows PowerShell on DC01. Read-only checks before AD DS promotion.
$nic = 'Ethernet'
Get-CimInstance Win32_ComputerSystem | Select-Object Name, Domain, PartOfDomain | Format-List
Get-TimeZone | Format-List Id, BaseUtcOffset
Get-Service VBoxService, W32Time, EventLog | Format-Table Name, Status
Get-WindowsFeature AD-Domain-Services, DNS, DHCP | Format-Table Name, InstallState
Get-NetIPInterface -InterfaceAlias $nic -AddressFamily IPv4 | Format-Table InterfaceAlias, Dhcp, ConnectionState
Get-NetIPAddress -InterfaceAlias $nic -AddressFamily IPv4 | Format-Table IPAddress, PrefixLength, AddressState
Get-NetIPConfiguration -InterfaceAlias $nic | Format-List IPv4DefaultGateway, DNSServer
Test-Connection 10.10.10.1 -Count 4
Resolve-DnsName google.com -Type A
Test-NetConnection google.com -Port 443
