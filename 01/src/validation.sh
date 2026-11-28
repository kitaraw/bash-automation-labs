#!/usr/bin/env bash

is_number() {
    [[ $1 =~ ^[+-]?([0-9]+([.,][0-9]*)?|[.,][0-9]+)([eE][+-]?[0-9]+)?$ ]]
}

validate_text_argument() {
    if (( $# != 1 )); then
        printf 'Ошибка: нужен ровно один текстовый параметр.\n' >&2
        return 1
    fi

    if [[ -z $1 ]]; then
        printf 'Ошибка: текстовый параметр не должен быть пустым.\n' >&2
        return 1
    fi

    if is_number "$1"; then
        printf 'Ошибка: передано число. Нужен текстовый параметр.\n' >&2
        return 1
    fi
}
