# Read-only lab checks. Run locally in elevated Windows PowerShell on DC01.
if ($env:COMPUTERNAME -ne 'DC01') { throw 'Run on DC01.' }
Get-ADDomain | Format-List DNSRoot,DomainMode,PDCEmulator
Get-ADForest | Format-List ForestMode,GlobalCatalogs
netdom query fsmo
Get-SmbShare -Name SYSVOL,NETLOGON | Format-Table Name,ShareState
Get-CimInstance -Namespace root\MicrosoftDFS -ClassName DfsrReplicatedFolderInfo -Filter "ReplicatedFolderName='SYSVOL Share'" |
    Format-List ReplicatedFolderName,State
Get-WinEvent -FilterHashtable @{LogName='DFS Replication'; StartTime=(Get-Date).AddHours(-24)} |
    Where-Object { $_.Level -in 1,2,3 -or $_.Id -in 4602,6018,6102,1206 } |
    Format-Table TimeCreated,Id,LevelDisplayName
Get-ADGroup -Filter * | Group-Object GroupScope,GroupCategory | Format-Table Count,Name
Get-ADComputer -Filter * | Format-Table Name,DNSHostName,Enabled
Get-ADOrganizationalUnit -Filter * | Format-Table Name,DistinguishedName
w32tm /query /source
dcdiag /test:DFSREvent /test:SysVolCheck /test:NetLogons
dcdiag /test:DNS /DnsRecordRegistration
