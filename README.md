# Backup Trigger for Plex

A small PowerShell script that tells Plex Media Server to back up its database now, through the Butler API. Plex's own scheduled backup runs every three days at most; with this script and Task Scheduler you can back up daily, or more often.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7
- Network access to the Plex server (port 32400)
- A Plex token for an admin account on the server. Plex's support article [Finding an authentication token](https://support.plex.tv/articles/204059436-finding-an-authentication-token-x-plex-token/) shows how to get one.

## Usage

```powershell
.\plex_backup.ps1 -PlexHost 192.168.1.50 -PlexToken <your token>
```

| Parameter | Default | Description |
| --- | --- | --- |
| `-PlexHost` | `127.0.0.1` | Hostname or IP address of the Plex server |
| `-Port` | `32400` | Plex port |
| `-PlexToken` | `PLEX_TOKEN` environment variable | Plex token |
| `-LogFile` | `plex_backup.log` next to the script | Log file; each run appends one line |

The script sends `POST /butler/BackupDatabase` with the token in the `X-Plex-Token` header, writes the result to the log and the console, and exits with code 1 if the request fails. Plex writes the backup to the folder set under Settings > Scheduled Tasks.

## Running it on a schedule

In Task Scheduler, create a task with a daily trigger (04:00, say) and this action:

- Program: `powershell.exe`
- Arguments: `-NoProfile -ExecutionPolicy Bypass -File "C:\scripts\plex_backup.ps1" -PlexHost 192.168.1.50 -PlexToken <your token>`

Or create it from an elevated PowerShell prompt:

```powershell
$action  = New-ScheduledTaskAction -Execute "powershell.exe" -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\scripts\plex_backup.ps1" -PlexHost 192.168.1.50 -PlexToken <your token>'
$trigger = New-ScheduledTaskTrigger -Daily -At 4am
Register-ScheduledTask -TaskName "Plex database backup" -Action $action -Trigger $trigger -User "SYSTEM"
```

Because the script exits with code 1 on failure, Task Scheduler's Last Run Result shows when a backup didn't start.

## License

[MIT](LICENSE)
