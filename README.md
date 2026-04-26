# System Monitor
A Bash script that monitors CPU, RAM and disk usage.
Logs results with timestamps and alerts when usage exceeds thresholds.

## How to run
Run on Linux (or WSL):

Example in WSL (if the repo is on C:):

cd /The/location/of/the/Script/ /mnt/c/Users/PC/Music/Projekt

bash monitor.sh

From Windows PowerShell you can also run it through WSL:

wsl bash monitor.sh

Quick verification (writes a SELFTEST line to the log):

bash monitor.sh --self-test

Output is appended to `monitor.log` in the current directory.

If you see `/bin/bash^M` or `bash\r` errors, your file has Windows line endings (CRLF). Convert it to LF (e.g. `dos2unix monitor.sh`).

### Thresholds
Default thresholds are:

- CPU: 85%
- MEM: 85%
- DISK: 80%

Override them via environment variables:

CPU_THRESHOLD=90 MEM_THRESHOLD=90 DISK_THRESHOLD=80 LOG_FILE=monitor.log bash monitor.sh

## Technologies
Bash, Linux