#!/bin/bash
set -eu
set -o pipefail 2>/dev/null || true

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

ensure_linux() {
	local kernel
	kernel=$(uname -s 2>/dev/null || true)
	if [[ "$kernel" != "Linux" ]]; then
		printf 'ERROR: This script must be run on Linux/WSL (detected: %s).\n' "${kernel:-unknown}" >&2
		printf 'Tip: run via WSL, e.g. `wsl bash monitor.sh --self-test`\n' >&2
		exit 1
	fi
}

require_file() {
	local path="$1"
	if [[ ! -r "$path" ]]; then
		printf 'ERROR: Required file not readable: %s\n' "$path" >&2
		exit 1
	fi
}

cpu_usage_percent() {
	require_file "/proc/stat"

	local a b
	a=$(awk '/^cpu /{print $2,$3,$4,$5,$6,$7,$8,$9}' /proc/stat)
	sleep 1
	b=$(awk '/^cpu /{print $2,$3,$4,$5,$6,$7,$8,$9}' /proc/stat)

	awk -v a="$a" -v b="$b" '
		BEGIN {
			split(a, x, " "); split(b, y, " ");
			idle1 = x[4] + x[5]; idle2 = y[4] + y[5];
			total1 = 0; total2 = 0;
			for (i = 1; i <= 8; i++) { total1 += x[i]; total2 += y[i]; }
			dt = total2 - total1;
			di = idle2 - idle1;
			if (dt <= 0) { print 0; exit }
			usage = (1 - (di / dt)) * 100;
			if (usage < 0) usage = 0;
			if (usage > 100) usage = 100;
			printf("%.0f\n", usage);
		}
	'
}

mem_usage_percent() {
	require_file "/proc/meminfo"

	awk '
		$1=="MemTotal:"{t=$2}
		$1=="MemAvailable:"{a=$2}
		END {
			if (t<=0) { print 0; exit }
			u = t - a;
			p = (u / t) * 100;
			if (p < 0) p = 0;
			if (p > 100) p = 100;
			printf("%.0f\n", p);
		}
	' /proc/meminfo
}

disk_usage_percent_root() {
	local usage
	usage=$(df -P / | awk 'NR==2{gsub(/%/,"",$5); print $5}')
	if [[ -z "${usage}" ]]; then
		printf 'ERROR: Unable to read disk usage via df\n' >&2
		exit 1
	fi
	printf '%s\n' "$usage"
}

is_integer() {
	[[ "$1" =~ ^[0-9]+$ ]]
}

assert_percent() {
	local label="$1"
	local value="$2"

	if ! is_integer "$value"; then
		printf 'ERROR: %s is not an integer: %s\n' "$label" "$value" >&2
		exit 1
	fi
	if (( value < 0 || value > 100 )); then
		printf 'ERROR: %s out of range (0-100): %s\n' "$label" "$value" >&2
		exit 1
	fi
}

usage() {
	cat <<'EOF'
Usage:
  bash monitor.sh
  bash monitor.sh --self-test

Environment variables:
  LOG_FILE (default: monitor.log)
  CPU_THRESHOLD (default: 85)
  MEM_THRESHOLD (default: 85)
  DISK_THRESHOLD (default: 80)
EOF
}

self_test() {
	local ts cpu mem disk
	ts=$(timestamp)

	cpu=$(cpu_usage_percent)
	mem=$(mem_usage_percent)
	disk=$(disk_usage_percent_root)

	assert_percent "CPU" "$cpu"
	assert_percent "MEM" "$mem"
	assert_percent "DISK(/)" "$disk"

	log_line "[$ts] SELFTEST: OK CPU=${cpu}% MEM=${mem}% DISK(/)=${disk}%"
	printf 'SELFTEST OK: CPU=%s%% MEM=%s%% DISK(/)=%s%% (logged to %s)\n' "$cpu" "$mem" "$disk" "$LOG_FILE"
}

main() {
	local ts cpu mem disk
	ts=$(timestamp)
	cpu=$(cpu_usage_percent)
	mem=$(mem_usage_percent)
	disk=$(disk_usage_percent_root)

	log_line "[$ts] CPU=${cpu}% MEM=${mem}% DISK(/)=${disk}%"

	if (( cpu >= CPU_THRESHOLD )); then
		log_line "[$ts] ALERT: CPU usage ${cpu}% >= ${CPU_THRESHOLD}%"
	fi
	if (( mem >= MEM_THRESHOLD )); then
		log_line "[$ts] ALERT: MEM usage ${mem}% >= ${MEM_THRESHOLD}%"
	fi
	if (( disk >= DISK_THRESHOLD )); then
		log_line "[$ts] ALERT: DISK(/) usage ${disk}% >= ${DISK_THRESHOLD}%"
	fi
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
	usage
	exit 0
fi

if [[ "${1:-}" == "--self-test" ]]; then
	shift
	ensure_linux
	self_test
	exit 0
fi

ensure_linux
main "$@"

