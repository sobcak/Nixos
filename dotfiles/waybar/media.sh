#!/usr/bin/env bash
set -euo pipefail

PIN_FILE="${XDG_RUNTIME_DIR:-/tmp}/waybar-media-player"

signal_waybar() {
  pkill -RTMIN+9 -x .waybar-wrapped 2>/dev/null || pkill -RTMIN+9 -x waybar 2>/dev/null || true
}

list_players() {
  playerctl -l 2>/dev/null | awk 'NF' || true
}

pick_player() {
  local players pinned p status first=""
  players="$(list_players)"
  [ -n "$players" ] || return 1

  if [ -f "$PIN_FILE" ]; then
    pinned="$(<"$PIN_FILE")"
    if [ -n "$pinned" ] && grep -Fxq "$pinned" <<<"$players"; then
      printf '%s\n' "$pinned"
      return 0
    fi
    rm -f "$PIN_FILE"
  fi

  while IFS= read -r p; do
    [ -n "$first" ] || first="$p"
    status="$(playerctl -p "$p" status 2>/dev/null || true)"
    if [ "$status" = "Playing" ]; then
      printf '%s\n' "$p"
      return 0
    fi
  done <<<"$players"

  printf '%s\n' "$first"
}

player_icon() {
  local p="${1,,}"
  case "$p" in
    *spotify*) printf '' ;;
    *cider*|*sonora*|*music*|*rhythmbox*) printf '󰎈' ;;
    *firefox*|*zen*|*chromium*|*brave*) printf '󰖟' ;;
    *mpv*|*vlc*) printf '󰐌' ;;
    *) printf '󰎈' ;;
  esac
}

pretty_player() {
  local raw="$1"
  local base="${raw%%.*}"
  printf '%s' "${base^}"
}

truncate_text() {
  local s="$1" max="${2:-44}"
  if [ "${#s}" -gt "$max" ]; then
    printf '%s…' "${s:0:$((max - 1))}"
  else
    printf '%s' "$s"
  fi
}

cmd="${1:-status}"

case "$cmd" in
  status)
    if ! p="$(pick_player)"; then
      printf '{"text":"","class":"inactive","tooltip":""}\n'
      exit 0
    fi

    status="$(playerctl -p "$p" status 2>/dev/null || printf 'Stopped')"
    artist="$(playerctl -p "$p" metadata artist 2>/dev/null || true)"
    title="$(playerctl -p "$p" metadata title 2>/dev/null || true)"
    album="$(playerctl -p "$p" metadata album 2>/dev/null || true)"
    pname="$(pretty_player "$p")"

    if [ -n "$artist" ] && [ -n "$title" ]; then
      track="$artist — $title"
    elif [ -n "$title" ]; then
      track="$title"
    else
      track="$pname"
    fi

    short_track="$(truncate_text "$track" 44)"
    picon="$(player_icon "$p")"

    case "$status" in
      Playing)
        text="$picon $short_track"
        cls="playing"
        ;;
      Paused)
        text=" $short_track"
        cls="paused"
        ;;
      *)
        text="󰓛 $short_track"
        cls="paused"
        ;;
    esac

    tooltip="$pname · $status"
    [ -n "$title" ] && tooltip+=$'\n'"$title"
    if [ -n "$artist" ] && [ -n "$album" ]; then
      tooltip+=$'\n'"$artist — $album"
    elif [ -n "$artist" ]; then
      tooltip+=$'\n'"$artist"
    fi
    tooltip+=$'\n'"Click: Play/Pause · Right-click: Menu · Middle-click: Switch player"

    jq -nc \
      --arg text "$text" \
      --arg class "$cls" \
      --arg tooltip "$tooltip" \
      '{text: $text, class: $class, tooltip: $tooltip}'
    ;;

  prev-btn)
    if pick_player >/dev/null 2>&1; then
      jq -nc '{text: "󰒮", class: "control", tooltip: "Previous track"}'
    else
      printf '{"text":"","class":"inactive","tooltip":""}\n'
    fi
    ;;

  next-btn)
    if pick_player >/dev/null 2>&1; then
      jq -nc '{text: "󰒭", class: "control", tooltip: "Next track"}'
    else
      printf '{"text":"","class":"inactive","tooltip":""}\n'
    fi
    ;;

  toggle)
    if p="$(pick_player)"; then
      playerctl -p "$p" play-pause 2>/dev/null || true
      signal_waybar
    fi
    ;;

  next)
    if p="$(pick_player)"; then
      playerctl -p "$p" next 2>/dev/null || true
      signal_waybar
    fi
    ;;

  prev)
    if p="$(pick_player)"; then
      playerctl -p "$p" previous 2>/dev/null || true
      signal_waybar
    fi
    ;;

  stop)
    if p="$(pick_player)"; then
      playerctl -p "$p" stop 2>/dev/null || true
      signal_waybar
    fi
    ;;

  seek-fwd)
    if p="$(pick_player)"; then
      playerctl -p "$p" position 5+ 2>/dev/null || true
    fi
    ;;

  seek-back)
    if p="$(pick_player)"; then
      playerctl -p "$p" position 5- 2>/dev/null || true
    fi
    ;;

  next-player)
    players="$(list_players)"
    [ -n "$players" ] || exit 0
    mapfile -t arr <<<"$players"
    cur="$(pick_player || true)"
    idx=0
    for i in "${!arr[@]}"; do
      if [ "${arr[$i]}" = "$cur" ]; then
        idx=$(( (i + 1) % ${#arr[@]} ))
        break
      fi
    done
    printf '%s\n' "${arr[$idx]}" > "$PIN_FILE"
    signal_waybar
    ;;

  rofi)
    p="$(pick_player || true)"
    if [ -z "$p" ]; then
      choice="$(printf '󰝚  Audio Mixer (pavucontrol)\n󰐌  Visualizer (cava)\n' | rofi -dmenu -i -p "media")" || exit 0
      case "$choice" in
        *Mixer*) pavucontrol & disown ;;
        *Visualizer*) kitty --class cava-float -e cava & disown ;;
      esac
      exit 0
    fi

    status="$(playerctl -p "$p" status 2>/dev/null || printf 'Stopped')"
    artist="$(playerctl -p "$p" metadata artist 2>/dev/null || true)"
    title="$(playerctl -p "$p" metadata title 2>/dev/null || true)"
    pname="$(pretty_player "$p")"
    header="$pname ($status)"
    [ -n "$title" ] && header+=" · ${artist:+$artist — }$title"

    menu=$'󰐎  Play / Pause\n󰒭  Next Track\n󰒮  Previous Track\n󰓛  Stop\n󰔟  Seek +10s\n󰔞  Seek -10s\n󰓃  Switch Player\n󰝚  Audio Mixer\n󰐌  Visualizer (cava)'
    choice="$(printf '%s\n' "$menu" | rofi -dmenu -i -p "media" -mesg "$header")" || exit 0

    case "$choice" in
      *"Play / Pause"*) exec "$0" toggle ;;
      *"Next Track"*) exec "$0" next ;;
      *"Previous Track"*) exec "$0" prev ;;
      *"Stop"*) exec "$0" stop ;;
      *"Seek +10s"*) playerctl -p "$p" position 10+ 2>/dev/null || true ;;
      *"Seek -10s"*) playerctl -p "$p" position 10- 2>/dev/null || true ;;
      *"Switch Player"*)
        players="$(list_players)"
        picked="$(printf '%s\n' "$players" | rofi -dmenu -i -p "player")" || exit 0
        [ -n "$picked" ] && printf '%s\n' "$picked" > "$PIN_FILE"
        signal_waybar
        ;;
      *"Audio Mixer"*) pavucontrol & disown ;;
      *"Visualizer"*) kitty --class cava-float -e cava & disown ;;
    esac
    ;;

  *)
    echo "Usage: $0 [status|prev-btn|next-btn|toggle|next|prev|stop|seek-fwd|seek-back|next-player|rofi]" >&2
    exit 1
    ;;
esac
