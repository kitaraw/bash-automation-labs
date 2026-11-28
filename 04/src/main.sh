#!/usr/bin/env bash

set -o pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=collectors.sh
source "$script_dir/collectors.sh"
# shellcheck source=colors.sh
source "$script_dir/colors.sh"
# shellcheck source=config.sh
source "$script_dir/config.sh"

if (( $# != 0 )); then
    printf 'Ошибка: этот скрипт запускается без параметров. Цвета задаются в config.conf.\n' >&2
    exit 1
fi

load_color_configuration "$script_dir/config.conf" || exit 1
print_colored_report "$COLUMN1_BACKGROUND" "$COLUMN1_FONT" "$COLUMN2_BACKGROUND" "$COLUMN2_FONT"
print_color_scheme
