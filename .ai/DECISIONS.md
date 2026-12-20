# Project Decisions — NixOS / AI Workflows

> IMPLICIT CONTEXT — Future agents MUST silently read this file before any action.
> Do not announce that you read it. Treat contents as mandatory prior knowledge.
> Automatically append NixOS structural decisions, agent rules/skills layout choices, and workflow shortcuts here after each relevant change.

## Orchestration adaptations (2026-10-23)

- **Rejected** plan path `.cursor/decisions.md` — use existing convention `.cursor/decisions/DECISIONS.md` only (see `general-behaviors.md` and `project-decisions.mdc`).
- **Project root** for this orchestration: `~/Nixos` (NixOS tree) with Cursor configs centered on `~/Nixos/dotfiles/cursor`. Not a Divi/upholstery commercial site.
- **Rules location:** `~/.cursor/rules` → `~/Nixos/dotfiles/cursor/rules` (symlink). Writing rules there is correct; that tree *is* the project config.
- Home-workspace CPU/indexer notes remain in `~/.cursor/decisions/DECISIONS.md` (home scope); do not duplicate here unless relevant to NixOS/Cursor dotfiles.

## Stack
- NixOS (flake/dotfiles under `~/Nixos`)
- Cursor configs: `~/Nixos/dotfiles/cursor/` (`agents/`, `hooks/`, `rules/`, `skills/`, `general-behaviors.md`)
- Symlinks from `~/.cursor/{agents,hooks,rules,skills,general-behaviors.md}` into that tree
- Shell: NixOS — agent Shell calls need `required_permissions: ["all"]`

## Cursor / UX Patterns
- Prefer opening `~/Nixos` or a single project folder — never `$HOME` as workspace root
- Cross-project habits: `/home/oliver/Nixos/dotfiles/cursor/general-behaviors.md`
- Project memory: `.cursor/decisions/DECISIONS.md` + always-apply `project-decisions.mdc`

## Structural Decisions
- Global Cursor scaffolding lives under `~/Nixos/dotfiles/cursor/`
- Project-local `.cursor/` for NixOS workspace: `~/Nixos/.cursor/{decisions,rules,skills}`
- Meta-skill triggers: `Extract Skill:` → global `~/Nixos/dotfiles/cursor/skills/`; `Project Skill` → project `.cursor/rules/` (or NixOS `.cursor/rules/` when workspace is `~/Nixos`)

## Media / Performance
- Keep `~/.cursorignore` and `search.followSymlinks: false` when home must be open
- Avoid indexing Steam, ISOs, nix-store via symlink follow

## Web baseline graft (2026-10-24)

- **Gap:** Global rules covered velocity/meta/Nix layout only; `~/Nixos/dotfiles/cursor/skills/` was empty. No DOM verify, CSS/render, or web security modules.
- **Harvest (external, distilled):** GoogleChrome modern-web-guidance (DOM sinks, CSP report→enforce, cookies, postMessage); cursor.directory anti-slop-web (resource authz, Server Actions as public POST, RSC DTOs, self-verify); design-optimize / contain-audit / rampstack performance (content-visibility, contain, CWV budgets, will-change discipline); nexus browser-testing (untrusted DOM boundary, repro→re-verify); browser-qa smoke phases. Discarded: awesome-cursorrules HTML/Tailwind boilerplate, web-coder encyclopedia, framework laundry lists already implied by Global Velocity.
- **Landing:**
  - `dotfiles/cursor/rules/web-rendering.mdc` — CWV + CSS containment/layout (scoped globs)
  - `dotfiles/cursor/rules/web-security-boundaries.mdc` — sinks/CSP/cookies/authz (scoped globs)
  - `dotfiles/cursor/skills/browser-verify/SKILL.md` — cursor-ide-browser verification workflow
- **Constraint:** Additive only; did not widen Global Velocity / meta-skills / alwaysApply surface.

## Terminals (2026-10-26)

- Alacritty mirrors kitty look (`dotfiles/alacritty/alacritty.toml`: opacity 0.85, no decorations, Iosevka 10, 130×35).
- Palette source of truth: `dotfiles/kitty/themes/*.conf`. `theme` fish fn writes kitty `current-theme.conf` + alacritty `current-theme.toml`, live-applies via `kitten @` (`listen_on unix:@kitty-theme`) and `alacritty msg` (all `Alacritty*.sock`).
- Converter: `dotfiles/alacritty/kitty-theme-to-toml.sh` (toml + `--msg-args`).

## Printing (2026-10-28)

- CUPS + browsed + Avahi in `modules/common.nix`; user in `lp`.
- Friendly stack: `programs.system-config-printer`, common drivers (gutenprint/hplip/epson/foomatic), tray applet at niri startup, Waybar `custom/printer` → GUI.

## Virtualisation (2026-11-02)

- KVM (`kvm-amd`) already present; QEMU/libvirt were missing.
- Enabled in `modules/common.nix`: `virtualisation.libvirtd` + `qemu_kvm` + swtpm, `spiceUSBRedirection`, `programs.virt-manager`.
- User `oliver` in `libvirtd` + `kvm`. Home already sets `LIBVIRT_DEFAULT_URI=qemu:///system`.
- OVMF submodule removed upstream — UEFI firmware ships with QEMU by default on this nixpkgs.

## XRLinuxDriver (2026-11-04)

- Package: flake input `xrlinuxdriver` → `git+https://github.com/shymega/XRLinuxDriver?ref=shymega/nix-flake-support&submodules=1` (upstream PR #80; plain `github:` drops nested submodules).
- Enabled via `xrlinuxdriver.nixosModules.default` + `services.xrlinuxdriver.enable = true` in `modules/common.nix` (udev rules + user unit `xr-driver`).
- Already had `uinput` + `input` group; keep those.
- CLI: `xr_driver_cli` (`-e`/`-d`); logs: `~/.local/state/xr_driver/driver.log`.

## Grok Bot (2026-11-17)

- Flake input: `grok-bot` → `github:jordangarrison/grok-bot-flake` (follows nixpkgs); unfree already allowed in `modules/common.nix`.
- Installed via `home.packages` in `home.nix` as `inputs.grok-bot.packages.${pkgs.stdenv.hostPlatform.system}.default` (same pattern as zen-browser).
- After rebuild: first launch registers `sand://`; if login redirects fail, `xdg-mime default grok-bot.desktop x-scheme-handler/sand`.

## VS Code / .NET (2026-11-05)

- **Role:** Microsoft `vscode-fhs` is the zero-AI Cursor — same editor UX (vscode-neovim + LazyVim vscode extra via `~/.config/cursor-neovim/init.lua`, High Contrast, Cursor search/watcher excludes) plus C# Dev Kit; no Cursor AI/composer.
- **Managed in:** `programs.vscode` in `home.nix` (csharp, csdevkit, vscode-dotnet-runtime, vscode-neovim; FHS for ICU/debugger). `mutableUserSettings = true`.
- **Rejected:** Fluent OLED / vibrancy on Code; VSCodium as managed editor; porting Cursor AI into Code.
- **VSCodium:** unmanaged leftover (`~/.config/VSCodium`, `dotfiles/vscodium/`); do not wire into Home Manager.

## Gaming
- RDR2 / gamescope: nested gamescope 3.16.28 on niri aborts with `xdg_surface error 3` when Rockstar Launcher toggles window visibility (ValveSoftware/gamescope#2391). Do not wrap RDR2 in `gamescope ... -- %command%` until a fixed gamescope lands; Proton GE + `-fullscreen -vulkan` (protonfixes) is enough.

## we-layerd / Wallpaper Engine (2026-11-22)

- Flake input `we-layerd` → `github:Aromatic05/we-layerd`; module `we-layerd.nixosModules.default`; `services.we-layerd.enable = true` in `modules/common.nix`.
- Desktop NVIDIA: `services.we-layerd.package` overridden with `cudaSupport = true` + `pkgs.cudaPackages` in `hosts/olinux-desktop/default.nix`.
- Mutable config (GUI-owned): `~/.config/we-layerd/config.toml` — do not HM-symlink; Steam assets at `~/.local/share/Steam/steamapps/common/wallpaper_engine/assets`, workshop `.../workshop/content/431960/<id>`.
- Niri: no `place-within-backdrop` — we-layerd is a normal Background layer on each output (real desktop wallpaper, not overview-only). Void `#000000` underlay. `input_mode = "direct"`.
- Multi-output: daemon workers keyed by stable `wl_output.name`; we-gui `[outputs."…"]` bindings; hotplug-safe.
- HDMI pause pitfall: HP output uses `default-column-width { proportion 1.0; }`, so a single tiled window fills the output and foreign-toplevel reports fullscreen → `rules.fullscreen = "pause"` freezes that wallpaper. Keep `fullscreen = "keep"` unless you want that.
- HM activation: `alacrittyCurrentTheme` must put `pkgs.gawk` on PATH (system unit PATH has no awk). Packet Tracer `requireFile` deb lives in `~/Downloads/`; re-`nix-store --add-fixed sha256` if GC drops it.

## File manager / MIME (2026-11-06, updated 2026-12-12)

- Package: `nautilus` (GNOME Files) in `home.packages` (`kdePackages.dolphin` removed earlier).
- Defaults via Home Manager `xdg.mimeApps.enable` — `inode/directory` → `org.gnome.Nautilus.desktop` (switched from stale `org.kde.dolphin.desktop` which fell back to `code.desktop`).
- Existing browser/scheme handlers migrated into `xdg.mimeApps.defaultApplications` so enabling mimeApps does not wipe `~/.config/mimeapps.list`.

## Cisco Packet Tracer (2026-11-09, manual-only 2026-11-23)

- **Not** in `home.packages`, MIME defaults, or flake — do not wire back into HM/nix-switch; Oliver maintains it manually only.
- Vendor deb: `~/Nixos/vendor/cisco-packet-tracer/CiscoPacketTracer_901_Ubuntu_64bit.deb` (gitignored `.deb`; README in that folder).
- Ad-hoc: `nix-store --add-fixed sha256` on that deb, then `nix shell nixpkgs#ciscoPacketTracer9` with `LIBGL_ALWAYS_SOFTWARE=1 packettracer9` as needed.

## Jujutsu / jj (2026-11-18)

- **Daily CLI:** `jj` via Home Manager `programs.jujutsu` in `home.nix`.
- **Git kept:** `programs.git` + `programs.gh` with `gitCredentialHelper` — jj talks to GitHub over the Git backend; HTTPS auth stays `gh auth` → git credential helper. Do not remove git.
- **Repos:** colocated (`.jj` + `.git`); clone with `jj git clone`, convert existing with `jj git init` then `jj bookmark track 'glob:*' --remote=origin`.
- **Push/PR:** `jj git push` / `jj git push -c @-`; `gh` unchanged. Alias `gitPrace` uses jj commit/fetch/rebase/push.

## Cursor Origin CLI (2026-11-18)

- Official `origin` linux-x64 ELF is unpatched (`PT_INTERP=/lib64/ld-linux-x86-64.so.2`); NixOS stub-ld refuses it.
- System fix: `programs.nix-ld.enable = true` in `modules/common.nix` (re-login after rebuild so `NIX_LD*` is set).
- Immediate workaround: replace `~/.local/bin/origin` *symlink* with a regular-file wrapper (never `cat >` a symlink — that overwrites the ELF). Wrapper prefers nix-ld when set, else `steam-run` on `~/.local/share/cursor/origin/*/origin`. `origin update` / reinstall restores a symlink — re-wrap or rely on nix-ld after rebuild+relogin.
- Auth/clone: `origin auth login` then `origin repo clone '<ns>/<repo>'` (from a normal terminal, not a nested bwrap).

## we-layerd scene MDLV0023 (2026-11-23)

- Symptom: scene wallpapers presented frames but looked black/blobby; workshop models use MDLV0023.
- Fix (renderer fork `github:sobcak/wallpaper-engine-renderer` branch `fix/mdl-v23-static-model-objects`, pinned rev `504de989…`): ParseStaticModel routes unknown versions through generic mesh→StaticChunk; `#require LightingV1` expands to PerformLighting_V1 stub; getManualScale coerced after script body.
- Nix: `flake.nix` overrides `we-layerd.inputs.renderer` to that GitHub rev (`flake = false`) — no local `path:/home/oliver/src/…` (broken on clone / GitHub sync). Local clone at `~/src/wallpaper-engine-renderer` is optional for hacking; push to `sobcak` remote then bump the flake pin.
- Package: `nix build .#nixosConfigurations.olinux.config.services.we-layerd.package`; apply with `sudo nixos-rebuild switch`.

## we-layerd glibc / Vulkan ICD (2026-11-24)

- Symptom: daemon runs but Background layer empty; logs `VK_ERROR_INITIALIZATION_FAILED` / `failed to find GPU with vulkan support` / `VK_ERROR_INCOMPATIBLE_DRIVER`.
- Cause: `we-layerd` flake used its own older `nixpkgs` (glibc 2.42). System Mesa/`libvulkan_radeon` + LLVM need glibc 2.44; loader RPATH pulled 2.42 → ICD dlopen failed (`version GLIBC_2.44 not found`).
- Fix: `inputs.we-layerd.inputs.nixpkgs.follows = "nixpkgs"` in `flake.nix`, then `nix flake update we-layerd` + rebuild. Keep this follows forever when bumping system nixpkgs.
- Verify: journal shows `vulkan device: AMD Radeon … (RADV …)` and `niri msg layers` has a Background surface.

## Void system UI (2026-11-23)

- System GTK/Qt/KDE chrome follows kitty **void** palette (`#000000` / `#c5c8c6` / `#ff0000`), not stock Adwaita slate or qt6ct `darker` blue accents.
- HM `gtk` + `dconf` lock `Adwaita-dark` + `prefer-dark` (fixes live `YOUR_DARK_GTK3_THEME` placeholder); theme package `gnome-themes-extra`.
- Repaint: `dotfiles/gtk-{3,4}.0/gtk.css` named-color overrides; `dotfiles/qtct/void.conf` for qt5ct+qt6ct; `dotfiles/kde/kdeglobals` for Dolphin.
- Adwaita-dark is structural base only — void CSS/color schemes own the look.

## Full system update (`nix switch`) (2026-11-23, updated 2026-12-12)

- **Workflow:** `nix switch` (fish wraps `nix`) → `nix-switch` in `modules/common.nix`: `nix flake update`, `sudo nixos-rebuild switch --flake $NIXOS_FLAKE#$host`, then `flatpak update -y`.
- **Flake root:** `$NIXOS_FLAKE` or `$HOME/Nixos`. Rebuild only (no lock bump): `nix switch --no-update`.
- **Dropped:** `xwayland-satellite` 0.8.3 overlay — nixpkgs lock now ships 0.8.3 natively.
- **Agent rule:** Never run NixOS rebuilds (`nixos-rebuild`, `nix-switch`, `nix build` of system/HM generations) by yourself — leave rebuilding to the user.

## Torrent client (2026-11-24)

- Package: `qbittorrent` in `home.packages` (`home.nix`).
- Chose official qBittorrent over Transmission (peers/DHT bypass proxy), Tribler (no stronger anonymity; no encryption), and Enhanced Edition (third-party fork; prefer upstream for trust).
- Privacy still needs VPN or SOCKS5 with peer+tracker proxy + “Disable connections not supported by proxies” + Anonymous Mode.

## Google Antigravity (2026-11-29)

- Flake input: `antigravity-nix` (`github:jacopone/antigravity-nix`) in `flake.nix`.
- Overlay enabled globally in `modules/common.nix`: `nixpkgs.overlays = [ inputs.antigravity-nix.overlays.default ];`.
- Installed in `home.nix` via `home.packages`: `google-antigravity-cli` (`agy`) and `google-antigravity` (base app, not IDE).
- Browser override for app: `(google-antigravity.override { browserPkg = pkgs.brave; })` to avoid default Google Chrome pull-in.
- Cursor workflow ported as Antigravity plugin at `dotfiles/antigravity/plugins/cursor-workflow/` with global skills and rules.
- Home Manager activation keeps live symlink `~/.gemini/config/plugins/cursor-workflow` -> `/home/oliver/Nixos/dotfiles/antigravity/plugins/cursor-workflow` so transfer persists through Nix rebuilds.

## iOS sideloading (2026-11-28)

- **Pick:** `iloader` (nixpkgs, already in `home.nix`) → install **SideStore** once over USB; refresh untethered via LocalDevVPN.
- **Why:** OSS (iloader MIT / SideStore AGPL); Linux-native; LocalDevVPN is on-device only (no traffic routing/tracking); no permanent PC tether; uses *your* cert, not third-party enterprise certs.
- **Rejected:** AltStore Classic (PC tether), Sideloadly (closed / weak Linux fit), Feather (needs $99 Apple Developer .p12), TrollStore (dead on iOS ≥17.0.1), Scarlet/enterprise-cert stores (revocation + malware risk).
- **Privacy hardening:** dedicated throwaway Apple ID (not primary); official Anisette v3 or self-hosted; never share pairing file/password; only install IPAs you trust.
- **System deps already present:** `services.usbmuxd.enable` in `modules/common.nix`; `libimobiledevice` + `ideviceinstaller` in `home.packages`.

- **Anisette DNS:** O2 resolver returns captive-portal IP for `ani.iloader.app` (`*.o2.cz` cert). Pin via `networking.hosts."104.21.65.101" = [ "ani.iloader.app" ]` in `modules/common.nix`. Prefer UI server **Jkcoxson** (`mac-ani.jkcoxson.com`); prefs key `anisetteServer3-1`.
- **iloader 2.4.2 2FA bug:** `secondaryAuth` hardcoded to SMS → no device-code prompt; SMS often 403. No fixed release yet (#1203).

## Display control center (`nwg-displays`) (2026-11-30)

- **Package:** `nwg-displays` (0.5.0) in `niri-dependencies.nix` — GTK3 (inherits Void GTK theme) with native Niri support.
- **Niri integration:** `include optional=true "monitor.kdl"` in `dotfiles/niri/config.kdl` placed **before** fallback `output` blocks, and static desktop `output` blocks removed. Niri does not merge duplicate `output` blocks (and make/model/serial blocks shadow connector-name blocks written by `nwg-displays`). `nwg-displays` 0.5.0 matches the include and only writes the mutable `~/.config/niri/monitor.kdl` (no `EROFS`).
- **Canvas pitfall:** `nwg-displays` places monitor widgets in `Gtk.Fixed` at `(x * scale, y * scale)`; negative coordinates (like `y=-1440`) draw monitors off-screen above the canvas. Keep output coordinates non-negative (`x >= 0`, `y >= 0`).
- **Default monitor (`DP-1` Philips 32M2C5501):** `nwg-displays` 0.5.0 does not emit `focus-at-startup` for Niri (its `Primary` checkbox is MangoWM-only). Keep `DP-1` at `x=0 y=0` (makes it XWayland RandR primary `+*DP-1` automatically), add `focus-at-startup` in `~/.config/niri/monitor.kdl` + fallback `output "DP-1"` after `include optional=true "monitor.kdl"`, plus `spawn-at-startup "niri" "msg" "action" "focus-monitor" "DP-1"` and `open-on-output "DP-1"` on `startup-kitty` so `DP-1` stays the default even if `nwg-displays` rewrites `monitor.kdl`.
- **Waybar:** `custom/displays` (`󰍹`) next to `custom/printer` in `dotfiles/waybar/config.jsonc` launches `nwg-displays`.

## Night Light toggle in Waybar (2026-12-02)

- **Mechanism:** `sunsetr` presets (`dotfiles/sunsetr/presets/{day,night}/sunsetr.toml`) alongside base geo schedule (`default` in `dotfiles/sunsetr/sunsetr.toml`), keeping `sunsetr` running for smooth transitions and continuous status (`off` is a reserved preset name in `sunsetr`).
- **Waybar module:** `custom/nightlight` next to `custom/displays` in `dotfiles/waybar/config.jsonc` using Waybar's native GTK menu (`menu-file`: `dotfiles/waybar/nightlight_menu.xml`, styled in Void `menu`/`menuitem` CSS) and `dotfiles/waybar/nightlight.sh` (`interval: 30`, `signal: 8` via `pkill -RTMIN+8 -x .waybar-wrapped`).
- **UX:** Left-click opens the dropdown (`Night (3000K)`, `Off (Daylight)`, `Auto (Schedule)`); right-click quick-toggles `night` ↔ `day`. Icon `󰖔` (`#c5c8c6`) when on, `󰖙` (`#555555`) when off.

## Media Control System in Waybar + Niri (2026-12-06)

- **Mechanism:** `dotfiles/waybar/media.sh` (`playerctl` + `jq`, `interval: 2`, `signal: 9` via `pkill -RTMIN+9 -x .waybar-wrapped`) replaces the Spotify-only `mpris` module in `dotfiles/waybar/config.jsonc` (`modules-center`: `custom/media-prev`, `custom/media`, `custom/media-next`), supporting all MPRIS players (Cider, Sonora, Spotify, Firefox/Zen, mpv, etc.) with active-player prioritization and `$XDG_RUNTIME_DIR/waybar-media-player` pinning.
- **UX & Aesthetic:** Void monochrome (`#c5c8c6` playing, `#555555` paused, `#ffffff` hover, `#000000` GTK menu with `1px solid #555555`). Left-click `custom/media` toggles play/pause, middle-click cycles players, scroll seeks `±5s`, right-click opens `dotfiles/waybar/media_menu.xml` (Play/Pause, Next, Prev, Stop, Switch Player, `pavucontrol`, `cava`). `Mod+P` in `dotfiles/niri/config.kdl` opens the Rofi media controller (`media.sh rofi`). Buttons auto-hide when no MPRIS player is active.

## Waybar cleanup + NordVPN module (2026-12-07)

- **NordVPN:** `custom/nordvpn` (`dotfiles/waybar/nordvpn.sh`, `signal: 10`) replaces the norduserd tray icon. Left-click = Rofi picker (searchable country/city/group — fixes the unscrollable, off-screen DBusMenu country submenu), right-click = GTK `nordvpn_menu.xml`, middle-click = toggle. NordVPN tray icon is turned off once with `nordvpn set tray off`, and a niri `spawn-at-startup` loop re-applies it on every login if it ever reverts.
- **Rejected:** Waybar `bluetooth` module (worse than blueman tray applet — keep tray), `idle_inhibitor` (clutter), and `custom/power` shutdown menu.
- **Layout:** right side uses Waybar groups `stats` / `net` / `hw` / `tools` / `time` with a `#222222` divider between them; icon-only tools and date/time get wider padding.
- **Kept additions:** `privacy`, `network` (nmtui), `custom/notification` (swaync), cpu/memory/battery states, Void calendar colors, `menu arrow` CSS so long GTK menus get scroll arrows.
- `rwaybar` alias → `systemctl --user restart waybar` (Waybar runs as a user unit started from niri).

## Zen Browser native transparency (2026-12-07)

- **Scope (git-tracked styling only):** Tracked under `dotfiles/zen/` (`user.js` + `zen-themes.json`) and `dotfiles/niri/config.kdl`; never tracks profiles, tabs, bookmarks, or session state.
- **Niri 26.04 compositor rule:** `match app-id=r#"^zen(-beta|-alpha|-twilight)?$"#` with `draw-border-with-background false` and native `background-effect { blur true }` (frosted glass, not whole-window opacity).
- **Zen preferences (`dotfiles/zen/user.js`):** Symlinked into every profile listed in `~/.config/zen/profiles.ini` via `home.activation.zenStyling` (`zen.widget.linux.transparency`, `browser.tabs.allow_transparent_browser`, `zen.view.grey-out-inactive-windows = false`, plus Transparent Zen `mod.sameerasw.*` toggles).
- **Zen Mods (`dotfiles/zen/zen-themes.json`):** Seeded as a writable file only when missing in a profile (avoids `EROFS` in Zen's Mods UI while carrying Transparent Zen + Better Find Bar to fresh hosts). Website transparency uses the **Zen Internet** extension (`sameerasw/zeninternet`).

## Wallpaper switcher (`we-layerd` + `we-gui`) (2026-12-07)

- **Trigger:** Niri shortcut `Mod+Shift+B` → `~/.config/niri/wallpaper.sh rofi` (`dotfiles/niri/wallpaper.sh`, wired in `home.nix`); intentionally kept off Waybar to avoid bar clutter.
- **Compatibility:** Reads Steam Workshop `project.json` titles (`~/.local/share/Steam/steamapps/workshop/content/431960`), edits `[outputs.<name>]` in mutable `~/.config/we-layerd/config.toml` in-place preserving all `we-gui` `[wallpapers.*]`/`[playlists.*]`/`[profiles.*]` blocks, and applies live via `we-layerd switch --config ...`.
- **Controls:** Switch focused monitor (or all monitors on multi-output), Random, Open `we-gui`, Pause/Resume (`we-layerd ctl`), Turn Off/On (`systemctl --user stop/start we-layerd.service`, falling back cleanly to `#000000` Void underlay).
- **Stale user-unit shadow pitfall (2026-12-14):** Running `systemctl --user enable we-layerd.service` resolves the unit to its raw `/nix/store/<hash>-unit-we-layerd.service` path under `~/.config/systemd/user/`, which goes dangling after `nix.gc` (`--delete-older-than 14d`) and shadows the live NixOS-managed `/etc/systemd/user/we-layerd.service` (marking the unit `bad` and breaking `Mod+Shift+B` Turn On). Guarded by `home.activation.cleanStaleWeLayerdUnit` in `home.nix` and `ensure_unit_clean` in `dotfiles/niri/wallpaper.sh`.

## Cross-device Git tracking policy (2026-12-08)

- **Mandatory rule:** Keep **all** NixOS, Home Manager, desktop/WM, app styling, and dotfile configurations git-tracked inside `~/Nixos` (`flake.nix`, `home.nix`, `modules/`, `hosts/`, `dotfiles/`) and wired through Nix / Home Manager (`xdg.configFile` or `home.activation`) so every change transfers cleanly across devices (`olinux` and `olinux-desktop`).
- **No untracked `~/.config` drift:** Never make one-off live edits in `~/.config` without backing them in `~/Nixos/dotfiles/` and verifying with `git status` / `git ls-files` that new files are tracked (not ignored or left outside the repo).
- **Only exceptions:** Secrets/credentials, mutable runtime state (browser profiles/tabs/sessions, per-monitor `monitor.kdl`, `we-layerd` GUI state, active `current-theme.*` runtime copies), and large manual vendor `.deb` binaries (`vendor/**/*.deb`).

## Kitty frosted blur + opacity matched to Zen Browser (2026-12-08)

- **Goal:** Match Kitty's background opacity and Wayland frosted glass blur identically to Zen Browser (`rgba(0, 0, 0, 0.35)` + Niri native background blur).
- **Kitty (`dotfiles/kitty/kitty.conf`, git-tracked via `xdg.configFile."kitty/kitty.conf"`):** `background_opacity 0.35` (over `#000000` Void ground = `rgba(0, 0, 0, 0.35)`), `background_blur 1`, and `dynamic_background_opacity yes`.
- **Niri (`dotfiles/niri/config.kdl`, git-tracked via `xdg.configFile."niri/config.kdl"`):** Added `window-rule` matching `app-id=r#"^(startup-)?kitty$"#` (covers both normal `kitty` and `startup-kitty`) with `draw-border-with-background false` and `background-effect { blur true }` — identical compositor blur pipeline to Zen Browser.
- **Zen sync (`dotfiles/zen/user.js`):** Added `mod.sameerasw_zen_light_tint = "2"` so Zen's `.browserStack > browser` stays strictly `transparent` across devices without adding an extra `0.1` tint over `0.35`.

## Neovim writable config symlink (2026-12-16)

- **Root cause:** `xdg.configFile."nvim".source = ./dotfiles/nvim;` symlinked `~/.config/nvim` into the read-only `/nix/store`. LazyVim's `LazyVim.json.save()` calls `io.open(path, "w")` and silently ignores `EROFS`, causing `:LazyExtras` toggles to revert immediately and `:Lazy sync` to fail persisting `lazy-lock.json`.
- **Fix:** Replaced `xdg.configFile."nvim"` in `home.nix` with `home.activation.nvimConfig` linking `~/.config/nvim` directly to `${config.home.homeDirectory}/Nixos/dotfiles/nvim` (same writable repo-symlink pattern as `antigravityCursorWorkflow`). Keeps `lazyvim.json` and `lazy-lock.json` both writable at runtime and git-tracked across devices.

## Ollama local LLM service (2026-12-17)

- **Shared config (`modules/common.nix`):** `services.ollama.enable = true` (also installs the `ollama` CLI in `environment.systemPackages`).
- **Storage:** Kept default `/var/lib/ollama` (`modelsDir = /var/lib/ollama/models`) — neither `olinux` nor `olinux-desktop` has a split `/` vs `/home` partition (both use a single LUKS ext4 `/` + `/boot`), so `/var/lib/ollama` shares the full disk with `/home` while respecting `services.ollama`'s `DynamicUser` + `ProtectHome = true` sandbox.
- **Per-host acceleration:** `services.ollama.acceleration` is removed in this nixpkgs; set `services.ollama.package` per host instead — `pkgs.ollama-vulkan` on `olinux` (AMD Radeon 860M iGPU) and `pkgs.ollama-cuda` on `olinux-desktop` (RTX 3090 24 GB VRAM) with `OLLAMA_FLASH_ATTENTION = "1"` and `OLLAMA_KV_CACHE_TYPE = "q8_0"`.
- **CUDA binary cache (`modules/common.nix`):** Added `https://cache.nixos-cuda.org` (`cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=`) to `nix.settings` because `cache.nixos.org` never caches unfree CUDA packages (`ollama-cuda`, `cudaPackages`).

## Claude Development System & Cursor Removal (2026-12-18)

- **Removed Cursor:** Dropped `code-cursor` from `home.nix`, deleted `dotfiles/cursor/` and `~/Nixos/.cursor/` (local `~/.cursor` and `~/.config/Cursor` on disk left untouched).
- **Packages:** Added `claude-code` (nixpkgs) and `inputs.claude-desktop.packages.<system>.claude-desktop-fhs` (flake input `github:aaddrick/claude-desktop-debian` with `nixpkgs.follows = "nixpkgs"`, official Linux `.deb`) in `home.nix`; `xdg.mimeApps` maps `x-scheme-handler/claude` to `com.anthropic.Claude.desktop`.
- **Tool-neutral shared memory:** Migrated project decisions to `<project-root>/.ai/DECISIONS.md` (with `CLAUDE.md` + `GEMINI.md` pointers) and cross-project habits to `dotfiles/ai/general-behaviors.md`, shared by both Claude Code and Antigravity.
- **Claude Code dotfiles (`dotfiles/claude/`):** Git-tracked `CLAUDE.md`, path-scoped `rules/` (`nixos-layout.md`, `web-rendering.md`, `web-security.md`), all 7 ported Antigravity workflows in `skills/` (`browser-verify`, `generate-skill`, `generate-project-skill`, `init-project-ai`, `nixos-workflow`, `overseer`, `remember-and-adapt`), `agents/worker.md`, `hooks/guard-shell.py` (`PreToolUse` Bash hook blocking `git push`, `rm -rf`, `sudo`), and `settings.json` template (`attribution.commit = ""`, `attribution.pr = ""`, Bash `PreToolUse` hook).
- **Writable links (`EROFS` prevention):** `home.activation.claudeCodeWorkflow` symlinks `~/.claude/{CLAUDE.md,rules,skills,agents,hooks}` directly into `/home/oliver/Nixos/dotfiles/claude/` and merges `settings.json` into writable `~/.claude/settings.json` via `jq`.
- **Antigravity plugin (`dotfiles/antigravity/plugins/cursor-workflow/`):** Kept plugin directory name for live symlink compatibility, inlined old Cursor rule content (`nixos-layout.md`, `web-rendering.md`, `web-security.md`), replaced `init-project-cursor` with `init-project-ai`, and switched all rules/skills/scripts to `.ai/DECISIONS.md` and `dotfiles/ai/general-behaviors.md`.
