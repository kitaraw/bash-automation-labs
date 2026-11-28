#!/usr/bin/env bash

# В файле собран только код получения данных. Вывод и сохранение находятся
# в main.sh — так их проще читать и менять отдельно.

format_gigabytes() {
    # В /proc/meminfo память указана в килобайтах.
    awk -v kib="$1" 'BEGIN { printf "%.3f GB", kib / 1024 / 1024 }'
}

format_megabytes() {
    # df ниже возвращает байты, поэтому переводим их в мегабайты.
    awk -v bytes="$1" 'BEGIN { printf "%.2f MB", bytes / 1024 / 1024 }'
}

mask_from_prefix() {
    # IP-адрес обычно хранится вместе с длиной маски, например 192.168.1.2/24.
    # Эта функция превращает 24 в привычную запись 255.255.255.0.
    local prefix=$1
    local part
    local index
    local mask=''

    for ((index = 0; index < 4; index++)); do
        if (( prefix >= 8 )); then
            part=255
        elif (( prefix <= 0 )); then
            part=0
        else
            part=$(( (255 << (8 - prefix)) & 255 ))
        fi

        if (( index > 0 )); then
            mask+='.'
        fi
        mask+="$part"
        ((prefix -= 8))
    done

    printf '%s' "$mask"
}

get_network_values() {
    local address_with_prefix
    local ip_address
    local prefix
    local subnet_mask
    local gateway

    # Берём первый глобальный IPv4-адрес. В WSL это адрес виртуального адаптера.
    address_with_prefix=$(ip -o -4 addr show scope global 2>/dev/null | awk 'NR == 1 { print $4 }')

    if [[ -n $address_with_prefix ]]; then
        ip_address=${address_with_prefix%/*}
        prefix=${address_with_prefix#*/}
        subnet_mask=$(mask_from_prefix "$prefix")
    else
        ip_address='N/A'
        subnet_mask='N/A'
    fi

    gateway=$(ip route show default 2>/dev/null | awk 'NR == 1 { print $3 }')
    [[ -n $gateway ]] || gateway='N/A'

    # Значения разделены |, чтобы main-функция могла разложить их в переменные.
    printf '%s|%s|%s' "$ip_address" "$subnet_mask" "$gateway"
}

get_timezone() {
    local zone
    local offset
    local sign
    local hours
    local minutes

    zone=$(timedatectl show --property=Timezone --value 2>/dev/null)
    if [[ -z $zone || $zone == n/a ]]; then
        zone=$(readlink -f /etc/localtime 2>/dev/null | sed 's#^.*/zoneinfo/##')
    fi
    [[ -n $zone ]] || zone='N/A'

    offset=$(date '+%z')
    if [[ $offset =~ ^([+-])([0-9]{2})([0-9]{2})$ ]]; then
        sign=${BASH_REMATCH[1]}
        # 10# нужен Bash, чтобы 08 не считал восьмеричным числом.
        hours=$((10#${BASH_REMATCH[2]}))
        minutes=${BASH_REMATCH[3]}

        if [[ $minutes == '00' ]]; then
            printf '%s UTC %s%d' "$zone" "$sign" "$hours"
        else
            printf '%s UTC %s%d:%s' "$zone" "$sign" "$hours" "$minutes"
        fi
    else
        printf '%s UTC N/A' "$zone"
    fi
}

collect_system_info() {
    local hostname_value
    local os_value
    local current_date
    local uptime_value
    local uptime_seconds
    local total_memory
    local free_memory
    local used_memory
    local root_total
    local root_used
    local root_free
    local network_values
    local ip_address
    local subnet_mask
    local gateway

    hostname_value=$(hostname)
    os_value=$(sed -n 's/^PRETTY_NAME="\(.*\)"$/\1/p' /etc/os-release | head -n 1)
    current_date=$(LC_TIME=C date '+%d %B %Y, %T')
    uptime_value=$(uptime -p)
    uptime_seconds=$(awk '{ print int($1) }' /proc/uptime)

    total_memory=$(awk '/^MemTotal:/ { print $2 }' /proc/meminfo)
    # MemAvailable — память, которую можно отдать программам без проблем.
    free_memory=$(awk '/^MemAvailable:/ { print $2 }' /proc/meminfo)
    used_memory=$((total_memory - free_memory))

    read -r root_total root_used root_free < <(
        df -B1 --output=size,used,avail / | awk 'NR == 2 { print $1, $2, $3 }'
    )

    network_values=$(get_network_values)
    IFS='|' read -r ip_address subnet_mask gateway <<< "$network_values"

    printf 'HOSTNAME = %s\n' "$hostname_value"
    printf 'TIMEZONE = %s\n' "$(get_timezone)"
    printf 'USER = %s\n' "$(whoami)"
    printf 'OS = %s\n' "$os_value"
    printf 'DATE = %s\n' "$current_date"
    printf 'UPTIME = %s\n' "$uptime_value"
    printf 'UPTIME_SEC = %s\n' "$uptime_seconds"
    printf 'IP = %s\n' "$ip_address"
    printf 'MASK = %s\n' "$subnet_mask"
    printf 'GATEWAY = %s\n' "$gateway"
    printf 'RAM_TOTAL = %s\n' "$(format_gigabytes "$total_memory")"
    printf 'RAM_USED = %s\n' "$(format_gigabytes "$used_memory")"
    printf 'RAM_FREE = %s\n' "$(format_gigabytes "$free_memory")"
    printf 'SPACE_ROOT = %s\n' "$(format_megabytes "$root_total")"
    printf 'SPACE_ROOT_USED = %s\n' "$(format_megabytes "$root_used")"
    printf 'SPACE_ROOT_FREE = %s\n' "$(format_megabytes "$root_free")"
}
