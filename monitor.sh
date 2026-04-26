#!/bin/bash
set -euo pipefail

LOG_FILE=${LOG_FILE:-"monitor.log"}
CPU_THRESHOLD=${CPU_THRESHOLD:-85}
MEM_THRESHOLD=${MEM_THRESHOLD:-85}
DISK_THRESHOLD=${DISK_THRESHOLD:-80}

timestamp() {
	date "+%Y-%m-%d %H:%M:%S"
}

log_line() {
	local line="$1"
	printf '%s\n' "$line" | tee -a "$LOG_FILE" >/dev/null
}

require_file() {
	local path="$1"
	if [[ ! -r "$path" ]]; then
		printf 'ERROR: Required file not readable: %s\n' "$path" >&2
		exit 1
	fi
}

