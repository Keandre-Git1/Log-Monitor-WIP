# System Monitor
A Bash script that monitors CPU, RAM and disk usage.
Logs results with timestamps and alerts when usage exceeds thresholds.

## How to run
Run on Linux (or WSL):

bash monitor.sh

Output is appended to `monitor.log` in the current directory.

### Thresholds
Default thresholds are:

- CPU: 85%
- MEM: 85%
- DISK: 80%

Override them via environment variables:

CPU_THRESHOLD=90 MEM_THRESHOLD=90 DISK_THRESHOLD=80 LOG_FILE=monitor.log bash monitor.sh

## Technologies
Bash, Linux