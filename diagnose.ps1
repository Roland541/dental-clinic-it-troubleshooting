param([string]$SqlHost = "localhost", [int]$SqlPort = 1433)
netsh wlan show interfaces
Get-Service | Where-Object { $_.DisplayName -match "3Shape|Scanner" } | Select-Object Name, Status, StartType
Test-NetConnection -ComputerName $SqlHost -Port $SqlPort | Select-Object ComputerName, RemotePort, PingSucceeded, TcpTestSucceeded
