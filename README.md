# Logarchive to CSV

Convert macOS `.logarchive` bundles (from `log collect`) to a single CSV.

## Requirements
- macOS `log` tool
- `python3`

## Running
```bash
./logarchive_to_csv.sh /path/to/logarchives /path/to/output.csv
```

The script scans the input directory recursively for `*.logarchive` directories and appends all entries into a single CSV with columns:

`timestamp, subsystem, category, process, pid, message`

## Notes
- Timestamps are emitted in UTC.
- Output is overwritten if the CSV already exists.

## Example
```bash
./logarchive_to_csv.sh ./archives ./logs.csv
```
