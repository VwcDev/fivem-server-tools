# fivem-server-tools

Small batch scripts I use to run FiveM servers on Windows. No installs, no dependencies beyond what Windows already ships (cmd + PowerShell 5.1).

| Script | What it does |
| --- | --- |
| `start.bat` | Starts FXServer and restarts it if it stops. Gives up after repeated quick crashes instead of looping forever, logs every start/stop to `restarts.log`. |
| `update-artifacts.bat` | Downloads the **recommended** (or `latest`) FXServer build from the official Cfx changelog API, backs up your current build, installs the new one. Skips the download if you're already on that version. |
| `backup-db.bat` | `mysqldump` → zipped `.sql` in `backups\`, deletes backups older than N days. Finds mysqldump on its own for XAMPP / Laragon / MariaDB / MySQL installs. |
| `clear-cache.bat` | Deletes the server `cache` folder (refuses to run while FXServer is up). |
| `new-resource.bat` | Scaffolds a resource for **qb-core**, **qbx_core** or standalone: fxmanifest, config, client/server entry points and a test command. |

## Setup

```bat
git clone https://github.com/VwcDev/fivem-server-tools
cd fivem-server-tools
copy config.example.bat config.bat
notepad config.bat
```

Set your paths and DB login once in `config.bat`. Every script reads it. `config.bat` is ignored by git.

## Usage

```bat
start.bat
update-artifacts.bat            :: recommended build
update-artifacts.bat latest
backup-db.bat
clear-cache.bat
clear-cache.bat "D:\servers\rp\server-data"

new-resource.bat my_garage qbx
new-resource.bat my_hud qb "C:\FXServer\server-data\resources\[local]"
new-resource.bat my_tool standalone
```

### Automatic backups

Run `backup-db.bat` every 6 hours with Task Scheduler:

```bat
schtasks /create /tn "FiveM DB backup" /sc hourly /mo 6 /tr "\"C:\path\to\fivem-server-tools\backup-db.bat\""
```

### Notes

- `update-artifacts.bat` writes the installed build number to `version.txt` inside your FXServer folder. The first run on an existing install will always update once because it doesn't know what you have.
- If you run txAdmin, it already handles restarts. Use the other scripts, skip `start.bat`.
- `backup-db.bat` passes the password through `MYSQL_PWD` so it doesn't show up in the process list.

## License

MIT
