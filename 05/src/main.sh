#!/usr/bin/env bash

set -o pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=validation.sh
source "$script_dir/validation.sh"
# shellcheck source=metrics.sh
source "$script_dir/metrics.sh"
# shellcheck source=report.sh
source "$script_dir/report.sh"

start_nanoseconds=$(date +%s%N)
validate_directory_argument "$@" || exit 1
print_report
end_nanoseconds=$(date +%s%N)
elapsed=$(awk -v start="$start_nanoseconds" -v end="$end_nanoseconds" 'BEGIN { printf "%.3f", (end - start) / 1000000000 }')
printf 'Script execution time (in seconds) = %s\n' "$elapsed"
