#!/usr/bin/env bash

validate_directory_argument() {
    if (( $# != 1 )); then
        printf 'Ошибка: нужен один путь к каталогу, оканчивающийся на /.\n' >&2
        return 1
    fi

    if [[ $1 != */ ]]; then
        printf 'Ошибка: путь к каталогу должен оканчиваться на /.\n' >&2
        return 1
    fi

    if [[ ! -d $1 ]]; then
        printf 'Ошибка: каталог не существует: %s\n' "$1" >&2
        return 1
    fi

    if [[ ! -r $1 || ! -x $1 ]]; then
        printf 'Ошибка: нет прав на чтение или просмотр каталога: %s\n' "$1" >&2
        return 1
    fi

    TARGET_DIRECTORY=$(realpath -e -- "$1") || {
        printf 'Ошибка: не удалось получить полный путь к каталогу: %s\n' "$1" >&2
        return 1
    }
}
