#!/usr/bin/env bash
set -euo pipefail

signal_waybar() {
  pkill -RTMIN+10 -x .waybar-wrapped 2>/dev/null || pkill -RTMIN+10 -x waybar 2>/dev/null || true
}

clean_nord() {
  tr '\r' '\n' | sed -E 's/\x1b\[[0-9;]*[a-zA-Z]//g' | sed -E '/^[[:space:]]*[-\/\\|]?[[:space:]]*$/d'
}

nord_status() {
  nordvpn status 2>/dev/null | clean_nord || true
}

field_val() {
  local key="$1" data="$2"
  awk -F': ' -v k="$key" '$1 == k {sub(/^[^:]+: /, ""); print; exit}' <<<"$data"
}

country_code() {
  local host="$1" country="$2"
  if [[ "$host" =~ ^([a-zA-Z]{2})[0-9] ]]; then
    printf '%s' "${BASH_REMATCH[1]^^}"
  elif [ -n "$country" ]; then
    printf '%s' "${country:0:2}" | tr '[:lower:]' '[:upper:]'
  fi
}

list_countries() {
  nordvpn countries 2>/dev/null | clean_nord | tr -s '[:space:]' '\n' | grep -E '^[A-Za-z_]+$' | sort -u
}

list_cities() {
  local country="$1"
  nordvpn cities "$country" 2>/dev/null | clean_nord | tr -s '[:space:]' '\n' | grep -E '^[A-Za-z_]+$' | sort -u
}

list_groups() {
  nordvpn groups 2>/dev/null | clean_nord | tr -s '[:space:]' '\n' | grep -E '^[A-Za-z0-9_]+$' | sort -u
}

pick_country_rofi() {
  local countries display picked target
  countries="$(list_countries)"
  [ -n "$countries" ] || exit 0
  display="$(sed 's/_/ /g' <<<"$countries")"
  picked="$(printf '%s\n' "$display" | rofi -dmenu -i -p "nordvpn country")" || exit 0
  [ -n "$picked" ] || exit 0
  target="${picked// /_}"
  printf '%s' "$target"
}

cmd="${1:-status}"

case "$cmd" in
  status)
    data="$(nord_status)"
    st="$(field_val "Status" "$data")"
    server="$(field_val "Server" "$data")"
    host="$(field_val "Hostname" "$data")"
    ip="$(field_val "IP" "$data")"
    country="$(field_val "Country" "$data")"
    city="$(field_val "City" "$data")"
    proto="$(field_val "Protocol" "$data")"
    transfer="$(field_val "Transfer" "$data")"
    uptime="$(field_val "Uptime" "$data")"

    case "$st" in
      Connected)
        code="$(country_code "$host" "$country")"
        text="󰒘${code:+ $code}"
        cls="connected"
        tooltip="NordVPN · Connected"
        [ -n "$server" ] && tooltip+=$'\n'"Server: $server"
        [ -n "$city" ] && tooltip+=$'\n'"Location: $city, $country"
        [ -n "$ip" ] && tooltip+=$'\n'"IP: $ip"
        [ -n "$proto" ] && tooltip+=$'\n'"Protocol: $proto"
        [ -n "$transfer" ] && tooltip+=$'\n'"Transfer: $transfer"
        [ -n "$uptime" ] && tooltip+=$'\n'"Uptime: $uptime"
        tooltip+=$'\n'"Click: Countries & menu · Right-click: Quick menu · Middle-click: Toggle"
        ;;
      Connecting|Reconnecting)
        text="󰒘 …"
        cls="connecting"
        tooltip="NordVPN · $st"
        ;;
      *)
        text="󰒙"
        cls="disconnected"
        tooltip=$'NordVPN · Disconnected\nClick: Countries & menu · Right-click: Quick menu · Middle-click: Connect'
        ;;
    esac

    jq -nc \
      --arg text "$text" \
      --arg class "$cls" \
      --arg tooltip "$tooltip" \
      '{text: $text, class: $class, tooltip: $tooltip}'
    ;;

  toggle)
    data="$(nord_status)"
    st="$(field_val "Status" "$data")"
    if [ "$st" = "Connected" ] || [ "$st" = "Connecting" ]; then
      nordvpn disconnect >/dev/null 2>&1 || true
    else
      nordvpn connect >/dev/null 2>&1 || true
    fi
    signal_waybar
    ;;

  connect)
    shift || true
    nordvpn connect "$@" >/dev/null 2>&1 || true
    signal_waybar
    ;;

  disconnect)
    nordvpn disconnect >/dev/null 2>&1 || true
    signal_waybar
    ;;

  pause)
    dur="${2:-15m}"
    nordvpn pause "$dur" >/dev/null 2>&1 || nordvpn disconnect >/dev/null 2>&1 || true
    signal_waybar
    ;;

  countries)
    target="$(pick_country_rofi)"
    [ -n "$target" ] || exit 0
    nordvpn connect "$target" >/dev/null 2>&1 || true
    signal_waybar
    ;;

  rofi)
    data="$(nord_status)"
    st="$(field_val "Status" "$data")"
    server="$(field_val "Server" "$data")"
    city="$(field_val "City" "$data")"
    country="$(field_val "Country" "$data")"

    if [ "$st" = "Connected" ]; then
      header="Connected · ${server:-$country}${city:+ ($city)}"
      menu=$'󰐊  Czech Republic\n󰖂  Pick Country (search all)\n󰍎  Pick City\n󰒘  Specialty Servers\n󰓛  Disconnect\n󰏤  Pause 15m\n󰐊  Quick Connect (fastest)'
    else
      header="Disconnected"
      menu=$'󰐊  Czech Republic\n󰖂  Pick Country (search all)\n󰍎  Pick City\n󰒘  Specialty Servers\n󰐊  Quick Connect (fastest)'
    fi

    choice="$(printf '%s\n' "$menu" | rofi -dmenu -i -p "nordvpn" -mesg "$header")" || exit 0

    case "$choice" in
      *"Czech Republic"*)
        nordvpn connect Czech_Republic >/dev/null 2>&1 || true
        signal_waybar
        ;;
      *"Pick Country"*)
        target="$(pick_country_rofi)"
        [ -n "$target" ] || exit 0
        nordvpn connect "$target" >/dev/null 2>&1 || true
        signal_waybar
        ;;
      *"Pick City"*)
        target="$(pick_country_rofi)"
        [ -n "$target" ] || exit 0
        cities="$(list_cities "$target")"
        if [ -z "$cities" ]; then
          nordvpn connect "$target" >/dev/null 2>&1 || true
        else
          city_display="$(sed 's/_/ /g' <<<"$cities")"
          picked_city="$(printf '%s\n' "$city_display" | rofi -dmenu -i -p "city (${target//_/ })")" || exit 0
          [ -n "$picked_city" ] || exit 0
          nordvpn connect "$target" "${picked_city// /_}" >/dev/null 2>&1 || true
        fi
        signal_waybar
        ;;
      *"Specialty Servers"*)
        groups="$(list_groups)"
        [ -n "$groups" ] || exit 0
        grp_display="$(sed 's/_/ /g' <<<"$groups")"
        picked_grp="$(printf '%s\n' "$grp_display" | rofi -dmenu -i -p "nordvpn group")" || exit 0
        [ -n "$picked_grp" ] || exit 0
        nordvpn connect --group "${picked_grp// /_}" >/dev/null 2>&1 || true
        signal_waybar
        ;;
      *"Disconnect"*)
        nordvpn disconnect >/dev/null 2>&1 || true
        signal_waybar
        ;;
      *"Pause 15m"*)
        nordvpn pause 15m >/dev/null 2>&1 || nordvpn disconnect >/dev/null 2>&1 || true
        signal_waybar
        ;;
      *"Quick Connect"*)
        nordvpn connect >/dev/null 2>&1 || true
        signal_waybar
        ;;
    esac
    ;;

  *)
    echo "Usage: $0 [status|toggle|connect [target]|disconnect|pause [dur]|countries|rofi]" >&2
    exit 1
    ;;
esac
