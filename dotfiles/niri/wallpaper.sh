#!/usr/bin/env bash
set -euo pipefail

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/we-layerd/config.toml"
WORKSHOP_DIR="${HOME}/.local/share/Steam/steamapps/workshop/content/431960"

is_running() {
  systemctl --user is-active --quiet we-layerd.service 2>/dev/null
}

ensure_unit_clean() {
  # NixOS services.we-layerd.enable installs & enables the unit under /etc/systemd/user/.
  # Shadowing symlinks in ~/.config/systemd/user/ pinned directly to /nix/store paths
  # go dangling after nix.gc and make `systemctl --user start we-layerd.service` fail.
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
  local f target changed=0
  for f in "$dir/we-layerd.service" "$dir/graphical-session.target.wants/we-layerd.service"; do
    if [ -L "$f" ]; then
      target="$(readlink "$f" || true)"
      if [ ! -e "$f" ] || [[ "$target" == /nix/store/* ]]; then
        rm -f "$f"
        changed=1
      fi
    fi
  done
  if [ "$changed" -eq 1 ]; then
    systemctl --user daemon-reload >/dev/null 2>&1 || true
  fi
}

start_service() {
  ensure_unit_clean
  local err
  if ! err="$(systemctl --user start we-layerd.service 2>&1)"; then
    if command -v notify-send >/dev/null 2>&1; then
      notify-send -u critical "Wallpaper failed to start" "$err"
    fi
    printf '%s\n' "$err" >&2
    return 1
  fi
}

is_paused() {
  we-layerd ctl status 2>/dev/null | grep -Eq '^[[:space:]]*paused[[:space:]]*=[[:space:]]*true'
}

focused_output() {
  local out=""
  if command -v niri >/dev/null 2>&1; then
    out="$(niri msg --json focused-output 2>/dev/null | jq -r '.name // empty' || true)"
  fi
  if [ -z "$out" ]; then
    out="$(we-layerd outputs 2>/dev/null | jq -r '.[0] // empty' || true)"
  fi
  printf '%s' "$out"
}

all_outputs() {
  we-layerd outputs 2>/dev/null | jq -r '.[]' 2>/dev/null || focused_output
}

current_wallpaper_id() {
  local out="$1"
  [ -f "$CONFIG" ] || return 0
  python3 - "$CONFIG" "$out" <<'PY'
import re, sys
cfg, out = sys.argv[1], sys.argv[2]
text = open(cfg, encoding="utf-8").read()
pat = re.compile(rf'^\[outputs\.(?:"{re.escape(out)}"|{re.escape(out)})\]\s*$', re.M)
m = pat.search(text)
if not m:
    sys.exit(0)
rest = text[m.end():]
nxt = re.search(r'^\[', rest, re.M)
block = rest[:nxt.start()] if nxt else rest
wm = re.search(r'^\s*wallpaper_id\s*=\s*"([^"]+)"', block, re.M)
if wm:
    print(wm.group(1))
PY
}

wallpaper_title() {
  local id="$1"
  local pj="${WORKSHOP_DIR}/${id}/project.json"
  if [ -f "$pj" ]; then
    jq -r '.title // empty' "$pj" 2>/dev/null || printf '%s' "$id"
  else
    printf '%s' "$id"
  fi
}

list_wallpapers() {
  [ -d "$WORKSHOP_DIR" ] || return 0
  python3 - "$WORKSHOP_DIR" <<'PY'
import json, os, sys
root = sys.argv[1]
items = []
for name in os.listdir(root):
    full = os.path.join(root, name)
    pj = os.path.join(full, "project.json")
    if not os.path.isfile(pj):
        continue
    try:
        data = json.load(open(pj, encoding="utf-8"))
        title = (data.get("title") or name).replace("\t", " ").replace("\n", " ").strip()
        wtype = (data.get("type") or "").strip().lower()
    except Exception:
        title, wtype = name, ""
    items.append((title.lower(), title, wtype, name))
for _, title, wtype, wid in sorted(items):
    tag = f" [{wtype}]" if wtype else ""
    print(f"{title}{tag}\t{wid}")
PY
}

apply_wallpaper() {
  local wid="$1"
  shift
  local outputs=("$@")
  local src="${WORKSHOP_DIR}/${wid}"
  [ -d "$src" ] || exit 1

  mkdir -p "$(dirname "$CONFIG")"
  [ -f "$CONFIG" ] || : > "$CONFIG"

  python3 - "$CONFIG" "$wid" "$src" "${outputs[@]}" <<'PY'
import re, sys
cfg, wid, src, *outs = sys.argv[1:]
text = open(cfg, encoding="utf-8").read()

for out in outs:
    header = f'[outputs."{out}"]' if not re.fullmatch(r'[A-Za-z0-9_-]+', out) else f'[outputs.{out}]'
    pat = re.compile(rf'^\[outputs\.(?:"{re.escape(out)}"|{re.escape(out)})\]\s*$', re.M)
    m = pat.search(text)
    new_block = f'{header}\nsource = "{src}"\nwallpaper_id = "{wid}"\n'
    if m:
        rest = text[m.end():]
        nxt = re.search(r'^\[', rest, re.M)
        end = m.end() + (nxt.start() if nxt else len(rest))
        sep = "\n" if end < len(text) else ""
        text = text[:m.start()] + new_block + sep + text[end:]
    else:
        if text and not text.endswith("\n"):
            text += "\n"
        if text:
            text += "\n"
        text += new_block

open(cfg, "w", encoding="utf-8").write(text)
PY

  if is_running; then
    we-layerd switch --config "$CONFIG" >/dev/null 2>&1 || {
      ensure_unit_clean
      systemctl --user restart we-layerd.service
    }
  else
    start_service
  fi
}

pick_and_apply() {
  local scope="${1:-focused}"
  local list display picked wid
  list="$(list_wallpapers)"
  [ -n "$list" ] || exit 0

  display="$(awk -F'\t' '{print $1}' <<<"$list")"
  picked="$(printf '%s\n' "$display" | rofi -dmenu -i -p "wallpaper")" || exit 0
  [ -n "$picked" ] || exit 0

  wid="$(awk -F'\t' -v p="$picked" '$1 == p {print $2; exit}' <<<"$list")"
  [ -n "$wid" ] || exit 0

  if [ "$scope" = "all" ]; then
    mapfile -t outs < <(all_outputs)
    apply_wallpaper "$wid" "${outs[@]}"
  else
    apply_wallpaper "$wid" "$(focused_output)"
  fi
}

cmd="${1:-rofi}"

case "$cmd" in
  rofi)
    out="$(focused_output)"
    mapfile -t outs < <(all_outputs)
    if is_running; then
      cur_id="$(current_wallpaper_id "$out")"
      cur_title="$( [ -n "$cur_id" ] && wallpaper_title "$cur_id" || printf 'Active' )"
      if is_paused; then
        header="Paused (${out}) · ${cur_title}"
        pause_item="󰐊  Resume Wallpaper"
      else
        header="Running (${out}) · ${cur_title}"
        pause_item="󰏤  Pause Wallpaper"
      fi
      power_item="󰶐  Turn Off (Void #000000)"
    else
      header="Off (Void #000000)"
      pause_item=""
      power_item="󰸉  Turn On Wallpapers"
    fi

    menu="󰸉  Switch Wallpaper (${out})"
    if [ "${#outs[@]}" -gt 1 ]; then
      menu+=$'\n'"󰍺  Switch Wallpaper (All Monitors)"
    fi
    menu+=$'\n'"󰒝  Random Wallpaper"
    menu+=$'\n'"󰒓  Open we-gui (Visual Browser)"
    [ -n "$pause_item" ] && menu+=$'\n'"$pause_item"
    menu+=$'\n'"$power_item"

    choice="$(printf '%s\n' "$menu" | rofi -dmenu -i -p "wallpaper" -mesg "$header")" || exit 0

    case "$choice" in
      *"All Monitors"*)
        pick_and_apply all
        ;;
      *"Switch Wallpaper"*)
        pick_and_apply focused
        ;;
      *"Random Wallpaper"*)
        wid="$(list_wallpapers | awk -F'\t' '{print $2}' | shuf -n 1)"
        [ -n "$wid" ] && apply_wallpaper "$wid" "$out"
        ;;
      *"Open we-gui"*)
        we-gui >/dev/null 2>&1 & disown
        ;;
      *"Pause Wallpaper"*)
        we-layerd ctl pause >/dev/null 2>&1 || true
        ;;
      *"Resume Wallpaper"*)
        we-layerd ctl resume >/dev/null 2>&1 || true
        ;;
      *"Turn Off"*)
        systemctl --user stop we-layerd.service
        ;;
      *"Turn On"*)
        start_service
        ;;
    esac
    ;;

  toggle)
    if is_running; then
      systemctl --user stop we-layerd.service
    else
      start_service
    fi
    ;;

  pause)
    if is_running; then
      if is_paused; then
        we-layerd ctl resume >/dev/null 2>&1 || true
      else
        we-layerd ctl pause >/dev/null 2>&1 || true
      fi
    fi
    ;;

  random)
    out="$(focused_output)"
    wid="$(list_wallpapers | awk -F'\t' '{print $2}' | shuf -n 1)"
    [ -n "$wid" ] && apply_wallpaper "$wid" "$out"
    ;;

  *)
    echo "Usage: $0 [rofi|toggle|pause|random]" >&2
    exit 1
    ;;
esac
