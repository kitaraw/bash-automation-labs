#!/usr/bin/env bash

set -o pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=validation.sh
source "$script_dir/validation.sh"

validate_text_argument "$@" || exit 1
printf '%s\n' "$1"
