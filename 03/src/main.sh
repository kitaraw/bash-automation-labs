#!/usr/bin/env bash

set -o pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=collectors.sh
source "$script_dir/collectors.sh"
# shellcheck source=colors.sh
source "$script_dir/colors.sh"

if (( $# != 4 )); then
    printf 'Ошибка: нужно передать четыре номера цветов от 1 до 6.\n' >&2
    exit 1
fi
for color in "$@"; do
    if ! validate_color "$color"; then
        printf 'Ошибка: каждый цвет должен быть целым числом от 1 до 6.\n' >&2
        exit 1
    fi
done
if [[ $1 == "$2" ]]; then
    printf 'Ошибка: фон и текст первого столбца не могут быть одного цвета. Запустите скрипт с другими значениями.\n' >&2
    exit 1
fi
if [[ $3 == "$4" ]]; then
    printf 'Ошибка: фон и текст второго столбца не могут быть одного цвета. Запустите скрипт с другими значениями.\n' >&2
    exit 1
fi

print_colored_report "$1" "$2" "$3" "$4"
