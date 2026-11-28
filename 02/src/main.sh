#!/usr/bin/env bash

set -o pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=collectors.sh
source "$script_dir/collectors.sh"

if (( $# != 0 )); then
    printf 'Ошибка: этот скрипт запускается без параметров.\n' >&2
    exit 1
fi

report=$(collect_system_info)
printf '%s\n' "$report"

read -r -p 'Сохранить информацию в status-файл? [да/нет]: ' answer || answer=''
case $answer in
    y|Y|yes|YES|Yes|да|Да|ДА)
        filename=$(date '+%d_%m_%y_%H_%M_%S.status')
        if printf '%s\n' "$report" > "$filename"; then
            printf 'Информация сохранена в файл: %s\n' "$filename"
        else
            printf 'Ошибка: не удалось записать файл %s.\n' "$filename" >&2
            exit 1
        fi
        ;;
    *)
        printf 'Информация не сохранена.\n'
        ;;
esac
