#!/usr/bin/env bash
set -euo pipefail

signal_waybar() {
  pkill -RTMIN+8 -x .waybar-wrapped 2>/dev/null || pkill -RTMIN+8 -x waybar 2>/dev/null || true
}

ensure_running() {
  if sunsetr status --json >/dev/null 2>&1; then
    return 0
  fi
  sunsetr -b >/dev/null 2>&1 &
  for _ in $(seq 1 20); do
    sleep 0.1
    if sunsetr status --json >/dev/null 2>&1; then
      return 0
    fi
  done
  return 1
}

is_active() {
  local preset="$1" period="$2" temp="$3"
  if [ "$preset" = "night" ]; then
    return 0
  elif [ "$preset" = "day" ]; then
    return 1
  elif [ "$period" = "night" ] || [ "$period" = "sunset" ] || [ "$temp" -lt 6000 ]; then
    return 0
  else
    return 1
  fi
}

cmd="${1:-status}"

case "$cmd" in
  status)
    json="$(sunsetr status --json 2>/dev/null || true)"
    if [ -z "$json" ]; then
      jq -nc \
        --arg text "󰖙" \
        --arg class "off" \
        --arg tooltip $'Night Light: Off (stopped)\nClick: Choose mode\nRight-click: Quick toggle' \
        '{text: $text, class: $class, tooltip: $tooltip}'
      exit 0
    fi

    preset="$(jq -r '.active_preset // "default"' <<<"$json")"
    period="$(jq -r '.period // "day"' <<<"$json")"
    temp="$(jq -r '(.current_temp // 6500) | round' <<<"$json")"
    gamma="$(jq -r '(.current_gamma // 100) | round' <<<"$json")"

    case "$preset" in
      default) mode="Auto" ;;
      night|day) mode="Manual" ;;
      *) mode="$preset" ;;
    esac

    if is_active "$preset" "$period" "$temp"; then
      icon="󰖔"
      cls="on"
      tooltip="Night Light: On (${mode} · ${temp}K / ${gamma}%)"$'\n'"Click: Choose mode"$'\n'"Right-click: Quick toggle"
    else
      icon="󰖙"
      cls="off"
      tooltip="Night Light: Off (${mode} · ${temp}K / ${gamma}%)"$'\n'"Click: Choose mode"$'\n'"Right-click: Quick toggle"
    fi

    jq -nc \
      --arg text "$icon" \
      --arg class "$cls" \
      --arg tooltip "$tooltip" \
      '{text: $text, class: $class, tooltip: $tooltip}'
    ;;

  set)
    target="${2:-default}"
    ensure_running
    sunsetr preset "$target" >/dev/null 2>&1
    signal_waybar
    ;;

  toggle)
    ensure_running
    json="$(sunsetr status --json 2>/dev/null || true)"
    preset="$(jq -r '.active_preset // "default"' <<<"$json")"
    period="$(jq -r '.period // "day"' <<<"$json")"
    temp="$(jq -r '(.current_temp // 6500) | round' <<<"$json")"

    if is_active "$preset" "$period" "$temp"; then
      sunsetr preset day >/dev/null 2>&1
    else
      sunsetr preset night >/dev/null 2>&1
    fi
    signal_waybar
    ;;

  *)
    echo "Usage: $0 [status|toggle|set <night|day|default>]" >&2
    exit 1
    ;;
esac
