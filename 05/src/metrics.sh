#!/usr/bin/env bash

format_size() {
    # Внутри скрипта размеры остаются в байтах для правильной сортировки.
    # Эта функция нужна только для понятного вывода человеку.
    awk -v bytes="$1" '
        BEGIN {
            if (bytes >= 1073741824)      printf "%.2f GB", bytes / 1073741824
            else if (bytes >= 1048576)    printf "%.2f MB", bytes / 1048576
            else if (bytes >= 1024)       printf "%.2f KB", bytes / 1024
            else                          printf "%d B", bytes
        }
    '
}

count_matches() {
    # -printf '.' печатает по одной точке на найденный объект;
    # wc -c затем превращает эти точки в количество.
    find "$TARGET_DIRECTORY" "$@" -printf '.' 2>/dev/null | wc -c | tr -d '[:space:]'
}

count_text_files() {
    local file mime count=0
    while IFS= read -r -d '' file; do
        # Команда file определяет тип по содержимому, а не по расширению.
        mime=$(file -b --mime-type -- "$file" 2>/dev/null) || continue
        [[ $mime == text/* ]] && ((count++))
    done < <(find "$TARGET_DIRECTORY" -type f -print0 2>/dev/null)
    printf '%d' "$count"
}

file_extension() {
    local filename=${1##*/}
    if [[ $filename == *.* && $filename != .* ]]; then
        printf '%s' "${filename##*.}"
    else
        printf 'no extension'
    fi
}

write_directory_sizes() {
    local directory bytes
    while IFS= read -r -d '' directory; do
        # du -sb возвращает суммарный размер папки вместе с вложенными файлами.
        bytes=$(du -sb -- "$directory" 2>/dev/null | awk '{print $1}')
        [[ $bytes =~ ^[0-9]+$ ]] && printf '%s\t%s\n' "$bytes" "$directory"
    done < <(find "$TARGET_DIRECTORY" -type d -print0 2>/dev/null)
}

write_file_sizes() {
    local file bytes
    while IFS= read -r -d '' file; do
        bytes=$(stat -c '%s' -- "$file" 2>/dev/null) || continue
        printf '%s\t%s\t%s\n' "$bytes" "$file" "$(file_extension "$file")"
    done < <(find "$TARGET_DIRECTORY" -type f -print0 2>/dev/null)
}

write_executable_sizes() {
    local file bytes hash
    while IFS= read -r -d '' file; do
        bytes=$(stat -c '%s' -- "$file" 2>/dev/null) || continue
        hash=$(md5sum -- "$file" 2>/dev/null | awk '{print $1}')
        [[ -n $hash ]] || hash='unavailable'
        printf '%s\t%s\t%s\n' "$bytes" "$file" "$hash"
    done < <(find "$TARGET_DIRECTORY" -type f -executable -print0 2>/dev/null)
}
