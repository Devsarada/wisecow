#!/bin/bash
# Application Health Checker
# Checks a URL's HTTP status code and reports whether the app is UP or DOWN.
# Usage: ./app_health.sh <url>

URL="${1:-http://localhost:4499}"   # default is Wisecow
TIMEOUT=5
LOG_FILE="$HOME/app_health.log"

# Get only the HTTP status code (000 means no response)
status=$(curl -s -o /dev/null -w "%{http_code}" --max-time "$TIMEOUT" "$URL")
time_now=$(date '+%Y-%m-%d %H:%M:%S')

# 2xx and 3xx mean the app is working
if [ "$status" -ge 200 ] && [ "$status" -lt 400 ]; then
    result="UP"
    message="$URL is UP (HTTP $status)"
elif [ "$status" = "000" ]; then
    result="DOWN"
    message="$URL is DOWN (no response / timeout)"
else
    result="DOWN"
    message="$URL is DOWN (HTTP $status)"
fi

echo "$time_now $message" | tee -a "$LOG_FILE"

# Exit code: 0 = up, 1 = down (useful for cron or CI)
[ "$result" = "UP" ] && exit 0 || exit 1
