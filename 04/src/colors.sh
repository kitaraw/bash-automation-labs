#!/usr/bin/env bash

validate_color() {
    [[ $1 =~ ^[1-6]$ ]]
}

color_name() {
    case $1 in
        1) printf 'white' ;;
        2) printf 'red' ;;
        3) printf 'green' ;;
        4) printf 'blue' ;;
        5) printf 'purple' ;;
        6) printf 'black' ;;
    esac
}

font_code() {
    case $1 in
        1) printf '37' ;; # white
        2) printf '31' ;; # red
        3) printf '32' ;; # green
        4) printf '34' ;; # blue
        5) printf '35' ;; # purple
        6) printf '30' ;; # black
    esac
}

background_code() {
    case $1 in
        1) printf '47' ;;
        2) printf '41' ;;
        3) printf '42' ;;
        4) printf '44' ;;
        5) printf '45' ;;
        6) printf '40' ;;
    esac
}

print_colored_report() {
    local label_background=$1
    local label_font=$2
    local value_background=$3
    local value_font=$4
    local line
    local label
    local value

    while IFS= read -r line; do
        label=${line%% = *}
        value=${line#* = }

        printf '\033[%s;%sm%s\033[0m = \033[%s;%sm%s\033[0m\n' \
            "$(background_code "$label_background")" \
            "$(font_code "$label_font")" \
            "$label" \
            "$(background_code "$value_background")" \
            "$(font_code "$value_font")" \
            "$value"
    done < <(collect_system_info)
}
