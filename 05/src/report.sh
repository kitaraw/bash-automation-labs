#!/usr/bin/env bash

print_top_directories() {
    local bytes path number=0
    printf 'TOP 5 folders of maximum size arranged in descending order (path and size):\n'
    while IFS=$'\t' read -r bytes path; do
        ((number++))
        printf '%d - %s, %s\n' "$number" "$path/" "$(format_size "$bytes")"
        (( number == 5 )) && break
    done < <(write_directory_sizes | sort -nr -k1,1 -k2,2)
    (( number > 0 )) || printf 'No folders found.\n'
}

print_top_files() {
    local bytes path type number=0
    printf 'TOP 10 files of maximum size arranged in descending order (path, size and type):\n'
    while IFS=$'\t' read -r bytes path type; do
        ((number++))
        printf '%d - %s, %s, %s\n' "$number" "$path" "$(format_size "$bytes")" "$type"
        (( number == 10 )) && break
    done < <(write_file_sizes | sort -nr -k1,1 -k2,2)
    (( number > 0 )) || printf 'No files found.\n'
}

print_top_executables() {
    local bytes path hash number=0
    printf 'TOP 10 executable files of the maximum size arranged in descending order (path, size and MD5 hash of file):\n'
    while IFS=$'\t' read -r bytes path hash; do
        ((number++))
        printf '%d - %s, %s, %s\n' "$number" "$path" "$(format_size "$bytes")" "$hash"
        (( number == 10 )) && break
    done < <(write_executable_sizes | sort -nr -k1,1 -k2,2)
    (( number > 0 )) || printf 'No executable files found.\n'
}

print_report() {
    local folders files config_files text_files executable_files log_files archive_files symbolic_links
    folders=$(count_matches -type d)
    files=$(count_matches -type f)
    config_files=$(count_matches -type f -name '*.conf')
    text_files=$(count_text_files)
    executable_files=$(count_matches -type f -executable)
    log_files=$(count_matches -type f -name '*.log')
    archive_files=$(count_matches -type f \( -iname '*.zip' -o -iname '*.tar' -o -iname '*.gz' -o -iname '*.bz2' -o -iname '*.xz' -o -iname '*.7z' -o -iname '*.rar' -o -iname '*.tgz' -o -iname '*.tbz' -o -iname '*.tbz2' -o -iname '*.txz' \))
    symbolic_links=$(count_matches -type l)

    printf 'Total number of folders (including all nested ones) = %s\n' "$folders"
    print_top_directories
    printf 'Total number of files = %s\n' "$files"
    printf 'Number of:\n'
    printf 'Configuration files (with the .conf extension) = %s\n' "$config_files"
    printf 'Text files = %s\n' "$text_files"
    printf 'Executable files = %s\n' "$executable_files"
    printf 'Log files (with the extension .log) = %s\n' "$log_files"
    printf 'Archive files = %s\n' "$archive_files"
    printf 'Symbolic links = %s\n' "$symbolic_links"
    print_top_files
    print_top_executables
}
