#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: logarchive_to_csv.sh <logarchive_dir> <output_csv>

Converts all .logarchive directories under <logarchive_dir> to a single CSV.
Columns: timestamp, subsystem, category, process, pid, message

Notes:
- Requires macOS 'log' tool.
- Uses python3 (system) to parse JSON and emit CSV safely.
USAGE
}

if [[ ${1:-} == "-h" || ${1:-} == "--help" ]]; then
  usage
  exit 0
fi

if [[ $# -ne 2 ]]; then
  usage
  exit 1
fi

LOGARCHIVE_DIR=$1
OUT_CSV=$2

if [[ ! -d "$LOGARCHIVE_DIR" ]]; then
  echo "Error: directory not found: $LOGARCHIVE_DIR" >&2
  exit 1
fi

# Find .logarchive directories
mapfile -t ARCHIVES < <(find "$LOGARCHIVE_DIR" -type d -name "*.logarchive" -prune | sort)

if [[ ${#ARCHIVES[@]} -eq 0 ]]; then
  echo "Error: no .logarchive directories found under: $LOGARCHIVE_DIR" >&2
  exit 1
fi

# Write CSV header
printf 'timestamp,subsystem,category,process,pid,message\n' > "$OUT_CSV"

# Process each archive and append CSV rows
for archive in "${ARCHIVES[@]}"; do
  log show --archive "$archive" --style json --timezone utc 2>/dev/null \
  | /usr/bin/python3 - <<'PY'
import sys, json, csv

writer = csv.writer(sys.stdout)
for line in sys.stdin:
    line = line.strip()
    if not line:
        continue
    try:
        obj = json.loads(line)
    except json.JSONDecodeError:
        continue
    # Extract fields with safe defaults
    ts = obj.get("timestamp", "")
    subsystem = obj.get("subsystem", "")
    category = obj.get("category", "")
    process = obj.get("process", "")
    pid = obj.get("pid", "")
    message = obj.get("eventMessage", "")
    writer.writerow([ts, subsystem, category, process, pid, message])
PY
  >> "$OUT_CSV"
done

echo "Wrote: $OUT_CSV"
