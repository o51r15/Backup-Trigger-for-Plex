<#
.SYNOPSIS
Starts a Plex Media Server database backup through the Butler API.

.EXAMPLE
.\plex_backup.ps1 -PlexHost 192.168.1.50 -PlexToken abc123
#>
param(
    [string]$PlexHost = "127.0.0.1",
    [int]$Port = 32400,
    [string]$PlexToken = $env:PLEX_TOKEN,
    [string]$LogFile = (Join-Path $PSScriptRoot "plex_backup.log")
)

if (-not $PlexToken) {
    Write-Error "No Plex token. Pass -PlexToken or set the PLEX_TOKEN environment variable."
    exit 1
}

$Url = "http://${PlexHost}:${Port}/butler/BackupDatabase"
$Time = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

try {
    Invoke-RestMethod -Uri $Url -Method Post -Headers @{ "X-Plex-Token" = $PlexToken } -ErrorAction Stop | Out-Null
    $Message = "$Time SUCCESS: database backup started"
    $ExitCode = 0
}
catch {
    $Message = "$Time ERROR: $($_.Exception.Message)"
    $ExitCode = 1
}

Add-Content -Path $LogFile -Value $Message
Write-Host $Message
exit $ExitCode
