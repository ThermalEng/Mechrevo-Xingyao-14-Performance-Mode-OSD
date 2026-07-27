#!/bin/bash
# 机械革命星耀14 热键监控 + OSD 显示
# 监听 huawei-wmi 性能模式切换事件 (Fn+X)

NOTIFY_ID_FILE="/tmp/mechrevo-osd-notify-id"
SYNC_LINUX_PROFILE=false

# 扫描码到模式的映射（仅两档）
# 0x0041 = Balanced
# 0x0042 = Performance
get_mode_info() {
    case "$1" in
        "0x0041") echo "balanced|Balanced|Balance between performance and power" ;;
        "0x0042") echo "performance|Performance|Maximum performance" ;;
        *) echo "" ;;
    esac
}

get_icon() {
    case "$1" in
        "balanced") echo "power-profile-balanced-symbolic" ;;
        "performance") echo "power-profile-performance-symbolic" ;;
    esac
}

supports_linux_profile_sync() {
    local profiles
    local required_profile

    command -v powerprofilesctl &> /dev/null || return 1
    profiles=$(LC_ALL=C powerprofilesctl list 2>/dev/null) || return 1

    for required_profile in balanced performance; do
        grep -Eq "^[[:space:]]*\\*?[[:space:]]*${required_profile}:" <<< "$profiles" || return 1
    done
}

supports_linux_profile_sync && SYNC_LINUX_PROFILE=true

show_osd() {
    local code="$1"
    local info=$(get_mode_info "$code")

    # 过滤非模式切换的扫描码
    [[ -z "$info" ]] && return

    local mode=$(echo "$info" | cut -d'|' -f1)
    local name=$(echo "$info" | cut -d'|' -f2)
    local desc=$(echo "$info" | cut -d'|' -f3)
    local icon=$(get_icon "$mode")

    # 读取上次的通知 ID
    local replace_arg=""
    if [[ -f "$NOTIFY_ID_FILE" ]]; then
        local old_id=$(cat "$NOTIFY_ID_FILE" 2>/dev/null)
        [[ "$old_id" =~ ^[0-9]+$ ]] && replace_arg="-r $old_id"
    fi

    # 发送通知并保存新 ID
    local new_id=$(notify-send -a "Power Mode" -u normal -t 2000 -i "$icon" -p $replace_arg "$name" "$desc")
    echo "$new_id" > "$NOTIFY_ID_FILE"
}

sync_linux_profile() {
    local code="$1"

    $SYNC_LINUX_PROFILE || return

    case "$code" in
        "0x0041") powerprofilesctl set balanced ;;
        "0x0042") powerprofilesctl set performance ;;
    esac
}

# 监听内核日志中的性能模式切换事件
journalctl -f -k | grep --line-buffered "Unknown key pressed" | while read line; do
    code=$(echo "$line" | grep -oP 'code: 0x[0-9a-fA-F]+' | cut -d' ' -f2)
    if [[ -n "$code" ]]; then
        sync_linux_profile "$code"
        show_osd "$code"
    fi
done
