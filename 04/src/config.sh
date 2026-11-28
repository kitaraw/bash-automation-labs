#!/usr/bin/env bash

# Значения по умолчанию из README: чёрный/белый и красный/синий.
set_default_colors() {
    COLUMN1_BACKGROUND=6
    COLUMN1_FONT=1
    COLUMN2_BACKGROUND=2
    COLUMN2_FONT=4

    COLUMN1_BACKGROUND_SOURCE=default
    COLUMN1_FONT_SOURCE=default
    COLUMN2_BACKGROUND_SOURCE=default
    COLUMN2_FONT_SOURCE=default
}

read_color_setting() {
    local key=$1
    local default_value=$2
    local value_variable=$3
    local source_variable=$4
    local value

    # В конфиге используется простая строка, например column1_background=2.
    value=$(grep "^${key}=" "$CONFIG_FILE" | tail -n 1 | cut -d '=' -f 2- | tr -d '[:space:]')

    if [[ -z $value ]]; then
        # Если строки нет или значение пустое, оставляем цвет по умолчанию.
        printf -v "$value_variable" '%s' "$default_value"
        printf -v "$source_variable" '%s' 'default'
        return
    fi

    if ! validate_color "$value"; then
        printf 'Ошибка: значение %s в config.conf должно быть числом от 1 до 6.\n' "$key" >&2
        return 1
    fi

    printf -v "$value_variable" '%s' "$value"
    printf -v "$source_variable" '%s' 'configured'
}

load_color_configuration() {
    CONFIG_FILE=$1

    if [[ ! -r $CONFIG_FILE ]]; then
        printf 'Ошибка: не удалось прочитать config.conf: %s\n' "$CONFIG_FILE" >&2
        return 1
    fi

    set_default_colors
    read_color_setting 'column1_background' 6 COLUMN1_BACKGROUND COLUMN1_BACKGROUND_SOURCE || return 1
    read_color_setting 'column1_font_color' 1 COLUMN1_FONT COLUMN1_FONT_SOURCE || return 1
    read_color_setting 'column2_background' 2 COLUMN2_BACKGROUND COLUMN2_BACKGROUND_SOURCE || return 1
    read_color_setting 'column2_font_color' 4 COLUMN2_FONT COLUMN2_FONT_SOURCE || return 1

    if [[ $COLUMN1_BACKGROUND == "$COLUMN1_FONT" ]]; then
        printf 'Ошибка: фон и текст первого столбца не могут быть одного цвета.\n' >&2
        return 1
    fi

    if [[ $COLUMN2_BACKGROUND == "$COLUMN2_FONT" ]]; then
        printf 'Ошибка: фон и текст второго столбца не могут быть одного цвета.\n' >&2
        return 1
    fi
}

print_color_setting() {
    local title=$1
    local value=$2
    local source=$3

    if [[ $source == default ]]; then
        printf '%s = default (%s)\n' "$title" "$(color_name "$value")"
    else
        printf '%s = %s (%s)\n' "$title" "$value" "$(color_name "$value")"
    fi
}

print_color_scheme() {
    # Формат этого блока задан в условии, поэтому он оставлен на английском.
    printf '\n'
    print_color_setting 'Column 1 background' "$COLUMN1_BACKGROUND" "$COLUMN1_BACKGROUND_SOURCE"
    print_color_setting 'Column 1 font color' "$COLUMN1_FONT" "$COLUMN1_FONT_SOURCE"
    print_color_setting 'Column 2 background' "$COLUMN2_BACKGROUND" "$COLUMN2_BACKGROUND_SOURCE"
    print_color_setting 'Column 2 font color' "$COLUMN2_FONT" "$COLUMN2_FONT_SOURCE"
}
