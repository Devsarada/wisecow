#!/bin/bash
# System Health Monitor
# Checks CPU, memory, disk and process count.
# Prints an alert and logs it if any value goes over its limit.

# Limits (you can override them, e.g. CPU_THRESHOLD=50 ./system_health.sh)
CPU_THRESHOLD=${CPU_THRESHOLD:-80}
MEM_THRESHOLD=${MEM_THRESHOLD:-80}
DISK_THRESHOLD=${DISK_THRESHOLD:-80}
PROC_THRESHOLD=${PROC_THRESHOLD:-300}
LOG_FILE="$HOME/system_health.log"

# Print a message with the time, on screen and in the log file
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1" | tee -a "$LOG_FILE"
}

# Compare a value with its limit
check() {
    local name=$1 value=$2 limit=$3 unit=$4
    if [ "$value" -gt "$limit" ]; then
        log "ALERT: $name is ${value}${unit} (limit ${limit}${unit})"
    else
        log "OK:    $name is ${value}${unit}"
    fi
}

log "===== System Health Check ====="

# CPU usage = 100 - idle (from vmstat, measured over 1 second)
cpu=$(vmstat 1 2 | tail -1 | awk '{print 100 - $15}')
check "CPU usage" "$cpu" "$CPU_THRESHOLD" "%"

# Memory usage = used / total * 100
mem=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
check "Memory usage" "$mem" "$MEM_THRESHOLD" "%"

# Disk usage of the root (/) partition
disk=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
check "Disk usage" "$disk" "$DISK_THRESHOLD" "%"

# Number of running processes
procs=$(ps -e --no-headers | wc -l)
check "Process count" "$procs" "$PROC_THRESHOLD" ""

# Top 5 processes by CPU, as extra information
log "Top 5 processes by CPU:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -6 | tee -a "$LOG_FILE"

log "===== Check finished ====="
