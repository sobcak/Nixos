{ config, lib, pkgs, inputs, osConfig, ... }:

let
  # Shared niri/gtk configs. Adwaita ships 24/30/36/… (no 16); size 24 is native.
  # ThinkPad eDP @ 1.25 loads ~30px physical; desktop scale 1.0 stays 24px.
  cursorSize = 24;
  withCursorSize = file:
    builtins.replaceStrings [ "__CURSOR_SIZE__" ] [ (toString cursorSize) ]
      (builtins.readFile file);
in
{
  home.username = "oliver";
  home.homeDirectory = "/home/oliver";
  home.stateVersion = "26.05";

  # Puts Adwaita on XCURSOR_PATH; without this niri uses a huge software fallback.
  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = cursorSize;
    gtk.enable = true;
    x11.enable = true;
  };

  home.packages = with pkgs; [
    neovim
    btop
    cmatrix
    cava
    python3

    wineWow64Packages.wayland
    winetricks
    logisim-evolution
    prismlauncher

    burpsuite
    caido-desktop
    protonmail-desktop
    # Official qBittorrent: open-source, no ads/telemetry; use Anonymous Mode +
    # SOCKS5 peer+tracker proxy (or a VPN) for privacy. Avoid Transmission for
    # proxy setups — peers/DHT always go direct.
    qbittorrent

    nautilus
    iloader
    libimobiledevice
    usbmuxd
    ideviceinstaller

    # Dev Věci pro mami web
    rclone
    gimp

    audacity
    legcord
    mapscii
    unzip
    ripgrep
    git-fire
    alacritty
    asciiquarium
    ranger
    feh
    termshark
    hashcat
    john
    nmap
    metasploit
    wifite2
    exercism
    file
    rea
    tcpdump
    aircrack-ng
    ghidra-bin
    theharvester
    protontricks
    # Both ship bin/ld.gold; gcc-wrapper is already priority 10, so hiPrio gcc wins
    clang
    (lib.hiPrio gcc)
    tree-sitter
    pyright
    nodejs
    dotnet-sdk_10

    claude-code
    go
    zip
    openssl
    extundelete
    gamescope
    libreoffice
    heroic
    wireshark
    zoxide
    fzf
    tldr
    atuin
    lazygit
    jq
    godot

    killall
    signal-desktop
    brave
    google-antigravity-cli
    (google-antigravity.override {
      browserPkg = pkgs.brave;
    })
    inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-fhs
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.grok-bot.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default
  ] ++ (import ./niri-dependencies.nix { inherit pkgs; });

  home.sessionVariables = {
    DOTNET_ROOT = "${pkgs.dotnet-sdk_10}/share/dotnet";
    PNPM_HOME = "${config.home.homeDirectory}/.local/share/pnpm";
    LIBVIRT_DEFAULT_URI = "qemu:///system";
    OLLAMA_MODELS = "${config.home.homeDirectory}/.ollama_models";
    PYTHON_KEYRING_BACKEND = "keyring.backends.null.Keyring";
    _JAVA_AWT_WM_NONREPARENTING = "1";
    BROWSER = "zen";
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.omp/bin"
    "${config.home.homeDirectory}/.local/share/pnpm"
  ];

  programs.home-manager.enable = true;

  # Void system UI: Adwaita-dark base + CSS/qtct/kdeglobals repaint (kitty void palette).
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    cursorTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size = cursorSize;
    };
    gtk3 = {
      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
      extraCss = builtins.readFile ./dotfiles/gtk-3.0/gtk.css;
    };
    gtk4 = {
      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
      extraCss = builtins.readFile ./dotfiles/gtk-4.0/gtk.css;
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = "Adwaita-dark";
  };

  # Microsoft VS Code (.NET via C# Dev Kit + vscode-neovim).
  # vscode-fhs fixes NixOS ICU/debugger breakage with the C# extensions.
  programs.vscode = {
    enable = true;
    package = pkgs.vscode-fhs;
    profiles.default = {
      # Writable settings.json (HM defaults merge in; UI can still edit)
      mutableUserSettings = true;
      extensions = with pkgs.vscode-extensions; [
        ms-dotnettools.csharp
        ms-dotnettools.csdevkit
        ms-dotnettools.vscode-dotnet-runtime
        asvetliakov.vscode-neovim
      ];
      userSettings = {
        "workbench.colorTheme" = "Default High Contrast";
        "dotnetAcquisitionExtension.sharedExistingDotnetPath" =
          "${pkgs.dotnet-sdk_10}/bin/dotnet";
        "dotnetAcquisitionExtension.allowInvalidPaths" = true;
        "dotnetAcquisitionExtension.existingDotnetPath" = [
          {
            extensionId = "ms-dotnettools.csharp";
            path = "${pkgs.dotnet-sdk_10}/bin/dotnet";
          }
          {
            extensionId = "ms-dotnettools.csdevkit";
            path = "${pkgs.dotnet-sdk_10}/bin/dotnet";
          }
        ];

        # vscode-neovim (LazyVim vscode extra)
        "vscode-neovim.neovimExecutablePaths.linux" =
          "${pkgs.neovim}/bin/nvim";
        "vscode-neovim.neovimInitVimPaths.linux" =
          "${config.home.homeDirectory}/.config/cursor-neovim/init.lua";
        "extensions.experimental.affinity" = {
          "asvetliakov.vscode-neovim" = 1;
        };
        "vscode-neovim.statusLineItems" = [ ];
        # Omit "l" so Ctrl+L stays editor Select Line
        "vscode-neovim.ctrlKeysForNormalMode" = [
          "a" "b" "c" "d" "e" "f" "h" "i" "j" "k" "m" "o" "r" "t" "u" "v"
          "w" "x" "y" "z" "/" "]" "right" "left" "up" "down" "backspace" "delete"
        ];

        # Avoid indexing Steam/ISO/nix result via symlink follow
        "search.followSymlinks" = false;
        "files.watcherExclude" = {
          "**/.git/objects/**" = true;
          "**/.git/subtree-cache/**" = true;
          "**/node_modules/**" = true;
          "**/.cache/**" = true;
          "**/.local/**" = true;
          "**/.steam/**" = true;
          "**/.var/**" = true;
          "**/Documents/ISO/**" = true;
          "**/result/**" = true;
          "**/result-*/**" = true;
          "**/.direnv/**" = true;
          "**/dist/**" = true;
          "**/build/**" = true;
          "**/target/**" = true;
        };
        "search.exclude" = {
          "**/.cache" = true;
          "**/.local" = true;
          "**/.steam" = true;
          "**/.var" = true;
          "**/Documents/ISO" = true;
          "**/node_modules" = true;
          "**/dist" = true;
          "**/build" = true;
          "**/target" = true;
          "**/.git" = true;
          "**/result" = true;
          "**/result-*" = true;
        };
        "files.exclude" = {
          "**/.cache" = true;
          "**/.local/share/Steam" = true;
          "**/.steam" = true;
        };
      };
    };
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      function fish_greeting
          # Wait dynamically for Niri's Wayland configure event to update PTY dimensions
          set -l timer 0
          while test $COLUMNS -le 80; and test $timer -lt 20
              sleep 0.01
              set timer (math $timer + 1)
          end
      end

      # XDG Session ID Fallback
      if not set -q XDG_SESSION_ID
          set -l sid (cat /proc/self/sessionid 2>/dev/null)
          if test -n "$sid"; and test "$sid" != 4294967295
              set -gx XDG_SESSION_ID "$sid"
          end
      end

      # `nix switch` == pacman -Syu: flake update + nixos-rebuild (see nix-switch in common.nix)
      function nix
          if test (count $argv) -ge 1; and test $argv[1] = switch
              set -e argv[1]
              nix-switch $argv
              return $status
          end
          command nix $argv
      end
    '';
    functions.theme = {
      description = "Switch palette for kitty + alacritty (and rofi); fastfetch follows";
      body = ''
        set -l dir $HOME/.config/kitty/themes
        set -l rofi_dir $HOME/.config/rofi/themes
        set -l to_toml $HOME/.config/alacritty/kitty-theme-to-toml.sh
        if test (count $argv) -eq 0; or contains -- $argv[1] list ls -l --list
          echo "themes:"
          for f in $dir/*.conf
            basename $f .conf
          end | sort
          return 0
        end
        set -l name $argv[1]
        set -l src $dir/$name.conf
        if not test -f $src
          echo "unknown theme: $name (try: theme list)"
          return 1
        end

        # Persist for both terminals (kitty conf is source of truth)
        mkdir -p $HOME/.config/kitty $HOME/.config/alacritty
        cp $src $HOME/.config/kitty/current-theme.conf
        if test -x $to_toml
          $to_toml $src $HOME/.config/alacritty/current-theme.toml
        end

        # Live: every reachable kitty (this session + listen_on unix:@kitty-theme)
        if set -q KITTY_WINDOW_ID; or set -q KITTY_LISTEN_ON
          kitten @ set-colors --all --configured $src 2>/dev/null
        end
        kitten @ --to unix:@kitty-theme set-colors --all --configured $src 2>/dev/null

        # Live: every alacritty IPC socket (+ default when inside alacritty)
        if test -x $to_toml
          set -l opts ($to_toml --msg-args $src)
          if set -q ALACRITTY_SOCKET; or set -q ALACRITTY_WINDOW_ID
            alacritty msg -w -1 config $opts 2>/dev/null
          end
          if set -q XDG_RUNTIME_DIR
            for sock in $XDG_RUNTIME_DIR/Alacritty*.sock
              alacritty msg -s $sock -w -1 config $opts 2>/dev/null
            end
          end
        end

        if test -f $rofi_dir/$name.rasi
          printf '@import "themes/%s"\n' $name > $HOME/.config/rofi/current-theme.rasi
        end
        echo $name
      '';
    };
    shellAliases = {
      t = "clear; and printf '\\e[3J'; and fastfetch";
      f = "clear; and printf '\\e[3J'";
      clear = "command clear; and printf '\\e[3J'";
      nord = "nordvpn";
      nords = "nordvpn status";
      fast = "fastfetch";
      rwaybar = "systemctl --user restart waybar";
      ipa = "ip address";
      pdf = "zathura";
      refresh = "/home/os/.bin/refresh.sh";
      lsa = "ls -a";
      # jj: commit WC → fetch → rebase onto trunk → push (GitHub via git+gh)
      gitPrace = "jj commit -m idfk; and jj git fetch; and jj rebase -d 'trunk()'; and jj git push";
      logisim-evolution = "env GDK_BACKEND=x11 _JAVA_AWT_WM_NONREPARENTING=1 command logisim-evolution";
      davinci = "env QT_QPA_PLATFORM=xcb /opt/resolve/bin/resolve";
    };
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };

  # Kept as jj's Git backend + gh HTTPS credential helper (do not remove).
  programs.git = {
    enable = true;
    settings = {
      user.name = "sobcak";
      user.email = "oliver.sobcak@proton.me";
      safe.directory = "/etc/nixos";
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  # Daily VCS CLI — colocated Git repos, same GitHub remotes/auth as before.
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = "sobcak";
        email = "oliver.sobcak@proton.me";
      };
      ui.default-command = "log";
      git = {
        # Uses PATH `git` → inherits gh credential helper for github.com HTTPS.
        push-bookmark-prefix = "sobcak/";
      };
      remotes.origin.auto-track-bookmarks = "glob:*";
    };
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # GNOME Files (Nautilus)
      "inode/directory" = [ "org.gnome.Nautilus.desktop" ];

      # Existing browser / scheme handlers (migrated from mimeapps.list)
      "text/html" = [ "zen.desktop" ];
      "application/xhtml+xml" = [ "zen.desktop" ];
      "application/x-extension-htm" = [ "zen.desktop" ];
      "application/x-extension-html" = [ "zen.desktop" ];
      "application/x-extension-shtml" = [ "zen.desktop" ];
      "application/x-extension-xhtml" = [ "zen.desktop" ];
      "application/x-extension-xht" = [ "zen.desktop" ];
      "x-scheme-handler/http" = [ "zen.desktop" ];
      "x-scheme-handler/https" = [ "zen.desktop" ];
      "x-scheme-handler/chrome" = [ "zen.desktop" ];
      "x-scheme-handler/about" = [ "zen.desktop" ];
      "x-scheme-handler/unknown" = [ "zen.desktop" ];
      "x-scheme-handler/discord" = [ "legcord.desktop" ];
      "x-scheme-handler/jetbrains" = [ "jetbrains-toolbox.desktop" ];
      "x-scheme-handler/cider" = [ "cider.desktop" ];
      "x-scheme-handler/itms" = [ "cider.desktop" ];
      "x-scheme-handler/itmss" = [ "cider.desktop" ];
      "x-scheme-handler/music" = [ "cider.desktop" ];
      "x-scheme-handler/itunes" = [ "cider.desktop" ];
      "x-scheme-handler/claude" = [ "com.anthropic.Claude.desktop" ];
      "x-scheme-handler/proton-inbox" = [ "proton-mail.desktop" ];
    };
    associations.added = {
      "text/html" = [ "zen.desktop" "app.zen_browser.zen.desktop" ];
      "application/xhtml+xml" = [ "zen.desktop" "app.zen_browser.zen.desktop" ];
      "x-scheme-handler/http" = [ "zen.desktop" "app.zen_browser.zen.desktop" ];
      "x-scheme-handler/https" = [ "zen.desktop" "app.zen_browser.zen.desktop" ];
      "x-scheme-handler/chrome" = [ "zen.desktop" ];
    };
  };

  # Managed configs (edit under ./dotfiles/)
  xdg.configFile = {
    "niri/config.kdl".text = withCursorSize ./dotfiles/niri/config.kdl;
    "niri/wallpaper.sh" = {
      source = ./dotfiles/niri/wallpaper.sh;
      executable = true;
    };
    "waybar/config.jsonc".source = ./dotfiles/waybar/config.jsonc;
    "waybar/style.css".source = ./dotfiles/waybar/style.css;
    "waybar/nightlight.sh" = {
      source = ./dotfiles/waybar/nightlight.sh;
      executable = true;
    };
    "waybar/nightlight_menu.xml".source = ./dotfiles/waybar/nightlight_menu.xml;
    "waybar/media.sh" = {
      source = ./dotfiles/waybar/media.sh;
      executable = true;
    };
    "waybar/media_menu.xml".source = ./dotfiles/waybar/media_menu.xml;
    "waybar/nordvpn.sh" = {
      source = ./dotfiles/waybar/nordvpn.sh;
      executable = true;
    };
    "waybar/nordvpn_menu.xml".source = ./dotfiles/waybar/nordvpn_menu.xml;

    "kitty/kitty.conf".source = ./dotfiles/kitty/kitty.conf;
    "kitty/themes" = {
      source = ./dotfiles/kitty/themes;
      recursive = true;
    };
    "alacritty/alacritty.toml".source = ./dotfiles/alacritty/alacritty.toml;
    "alacritty/kitty-theme-to-toml.sh" = {
      source = ./dotfiles/alacritty/kitty-theme-to-toml.sh;
      executable = true;
    };
    "hypr/hyprlock.conf".source = ./dotfiles/hypr/hyprlock.conf;
    "sunsetr/sunsetr.toml".source = ./dotfiles/sunsetr/sunsetr.toml;
    "sunsetr/presets/day/sunsetr.toml".source = ./dotfiles/sunsetr/presets/day/sunsetr.toml;
    "sunsetr/presets/night/sunsetr.toml".source = ./dotfiles/sunsetr/presets/night/sunsetr.toml;
    "fastfetch/config.jsonc".source = ./dotfiles/fastfetch/config.jsonc;
    "swaync/style.css".source = ./dotfiles/swaync/style.css;
    "btop/btop.conf".source = ./dotfiles/btop/btop.conf;
    "btop/themes/void.theme".source = ./dotfiles/btop/themes/void.theme;
    "cava/config".source = ./dotfiles/cava/config;
    "rofi/config.rasi".source = ./dotfiles/rofi/config.rasi;
    "rofi/themes" = {
      source = ./dotfiles/rofi/themes;
      recursive = true;
    };

    # Void qtct palette (shared by qt5ct + qt6ct)
    "qt5ct/colors/void.conf".source = ./dotfiles/qtct/void.conf;
    "qt6ct/colors/void.conf".source = ./dotfiles/qtct/void.conf;
    "qt5ct/qt5ct.conf".text = ''
      [Appearance]
      color_scheme_path=${config.home.homeDirectory}/.config/qt5ct/colors/void.conf
      custom_palette=true
      standard_dialogs=default
      style=Fusion

      [Fonts]
      fixed="Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
      general="Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"

      [Interface]
      activate_item_on_single_click=1
      buttonbox_layout=0
      cursor_flash_time=1000
      dialog_buttons_have_icons=1
      double_click_interval=400
      gui_effects=@Invalid()
      keyboard_scheme=2
      menus_have_icons=true
      show_shortcuts_in_context_menus=true
      stylesheets=@Invalid()
      toolbutton_style=4
      underline_shortcut=1
      wheel_scroll_lines=3

      [Troubleshooting]
      force_raster_widgets=1
      ignored_applications=@Invalid()
    '';
    "qt6ct/qt6ct.conf".text = ''
      [Appearance]
      color_scheme_path=${config.home.homeDirectory}/.config/qt6ct/colors/void.conf
      custom_palette=true
      standard_dialogs=default
      style=Fusion

      [Fonts]
      fixed="Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
      general="Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"

      [Interface]
      activate_item_on_single_click=1
      buttonbox_layout=0
      cursor_flash_time=1000
      dialog_buttons_have_icons=1
      double_click_interval=400
      gui_effects=@Invalid()
      keyboard_scheme=2
      menus_have_icons=true
      show_shortcuts_in_context_menus=true
      stylesheets=@Invalid()
      toolbutton_style=4
      underline_shortcut=1
      wheel_scroll_lines=3

      [Troubleshooting]
      force_raster_widgets=1
      ignored_applications=@Invalid()
    '';

    # Dolphin / KDE apps outside Plasma — void RGB, not BreezeDark
    "kdeglobals".source = ./dotfiles/kde/kdeglobals;
  };

  # Writable palette file (not HM-managed) so `theme` can switch without rebuild
  home.activation.kittyCurrentTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${config.home.homeDirectory}/.config/kitty"
    if [ ! -e "${config.home.homeDirectory}/.config/kitty/current-theme.conf" ]; then
      cp ${./dotfiles/kitty/themes/void.conf} "${config.home.homeDirectory}/.config/kitty/current-theme.conf"
      chmod u+w "${config.home.homeDirectory}/.config/kitty/current-theme.conf"
    fi
  '';

  # Alacritty colors from the same kitty palette (seed from current kitty theme)
  home.activation.alacrittyCurrentTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${config.home.homeDirectory}/.config/alacritty"
    if [ ! -e "${config.home.homeDirectory}/.config/alacritty/current-theme.toml" ]; then
      src="${config.home.homeDirectory}/.config/kitty/current-theme.conf"
      if [ ! -f "$src" ]; then
        src=${./dotfiles/kitty/themes/void.conf}
      fi
      # System HM activation has a minimal PATH (no awk); pin gawk explicitly.
      PATH="${pkgs.gawk}/bin:${pkgs.coreutils}/bin:$PATH" \
        ${pkgs.bash}/bin/bash ${./dotfiles/alacritty/kitty-theme-to-toml.sh} "$src" \
        "${config.home.homeDirectory}/.config/alacritty/current-theme.toml"
      chmod u+w "${config.home.homeDirectory}/.config/alacritty/current-theme.toml"
    fi
  '';

  # Same trick for rofi: one writable line selecting the active theme
  home.activation.rofiCurrentTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${config.home.homeDirectory}/.config/rofi"
    if [ ! -e "${config.home.homeDirectory}/.config/rofi/current-theme.rasi" ]; then
      echo '@import "themes/void"' > "${config.home.homeDirectory}/.config/rofi/current-theme.rasi"
    fi
  '';

  # Keep Antigravity customizations writable from the NixOS repo, not /nix/store.
  home.activation.antigravityCursorWorkflow = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${config.home.homeDirectory}/.gemini/config/plugins"
    ln -sfn "${config.home.homeDirectory}/Nixos/dotfiles/antigravity/plugins/cursor-workflow" \
      "${config.home.homeDirectory}/.gemini/config/plugins/cursor-workflow"
  '';

  # Keep Claude Code customizations writable from the NixOS repo, not /nix/store.
  home.activation.claudeCodeWorkflow = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    claude_dir="${config.home.homeDirectory}/.claude"
    repo_claude="${config.home.homeDirectory}/Nixos/dotfiles/claude"
    ${pkgs.coreutils}/bin/mkdir -p "$claude_dir"
    for entry in CLAUDE.md rules skills agents hooks; do
      if [ -e "$repo_claude/$entry" ]; then
        if [ -d "$claude_dir/$entry" ] && [ ! -L "$claude_dir/$entry" ]; then
          ${pkgs.coreutils}/bin/rm -rf "$claude_dir/$entry"
        fi
        ${pkgs.coreutils}/bin/ln -sfn "$repo_claude/$entry" "$claude_dir/$entry"
      fi
    done

    # Merge repo defaults (attribution + PreToolUse shell guard) into writable settings.json
    # so Claude Code can still persist user preferences without EROFS.
    settings_file="$claude_dir/settings.json"
    if [ -f "$settings_file" ] && [ ! -L "$settings_file" ]; then
      tmp_file="$(${pkgs.coreutils}/bin/mktemp)"
      if ${pkgs.jq}/bin/jq -s '.[0] * .[1]' "$settings_file" "$repo_claude/settings.json" > "$tmp_file"; then
        ${pkgs.coreutils}/bin/mv "$tmp_file" "$settings_file"
      else
        ${pkgs.coreutils}/bin/rm -f "$tmp_file"
      fi
    else
      ${pkgs.coreutils}/bin/rm -f "$settings_file"
      ${pkgs.coreutils}/bin/cp "$repo_claude/settings.json" "$settings_file"
    fi
    ${pkgs.coreutils}/bin/chmod u+w "$settings_file"
  '';

  # Keep Neovim config writable from the NixOS repo (not /nix/store) so
  # LazyVim's :LazyExtras (lazyvim.json) and :Lazy sync (lazy-lock.json) can persist.
  home.activation.nvimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    ${pkgs.coreutils}/bin/mkdir -p "${config.home.homeDirectory}/.config"
    ${pkgs.coreutils}/bin/ln -sfn "${config.home.homeDirectory}/Nixos/dotfiles/nvim" \
      "${config.home.homeDirectory}/.config/nvim"
  '';
  # NixOS services.we-layerd.enable installs & enables the unit in /etc/systemd/user/.
  # Remove any shadowing ~/.config/systemd/user symlinks pinned to /nix/store paths
  # (e.g. from `systemctl --user enable`), which go dangling after nix.gc and break start.
  home.activation.cleanStaleWeLayerdUnit = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    unit_dir="${config.home.homeDirectory}/.config/systemd/user"
    for link in \
      "$unit_dir/we-layerd.service" \
      "$unit_dir/graphical-session.target.wants/we-layerd.service"; do
      if [ -L "$link" ]; then
        target="$(${pkgs.coreutils}/bin/readlink "$link" || true)"
        case "$target" in
          /nix/store/*) ${pkgs.coreutils}/bin/rm -f "$link" ;;
          *) [ -e "$link" ] || ${pkgs.coreutils}/bin/rm -f "$link" ;;
        esac
      fi
    done
  '';

  # Zen Browser styling only (never tracks profiles, tabs, or session data).
  # Applies git-tracked user.js (transparency + mod prefs) and seeds zen-themes.json
  # as a writable file on fresh profiles (avoiding EROFS in Zen's Mods UI).
  home.activation.zenStyling = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    zen_root="${config.home.homeDirectory}/.config/zen"
    if [ -f "$zen_root/profiles.ini" ]; then
      ${pkgs.gawk}/bin/awk -F= '/^Path=/{print substr($0, 6)}' "$zen_root/profiles.ini" | while IFS= read -r rel; do
        [ -n "$rel" ] || continue
        case "$rel" in
          /*) prof="$rel" ;;
          *)  prof="$zen_root/$rel" ;;
        esac
        if [ -d "$prof" ]; then
          ${pkgs.coreutils}/bin/ln -sfn "${./dotfiles/zen/user.js}" "$prof/user.js"
          ${pkgs.coreutils}/bin/mkdir -p "$prof/chrome"
          ${pkgs.coreutils}/bin/ln -sfn "${./dotfiles/zen/chrome/userChrome.css}" "$prof/chrome/userChrome.css"
          if [ ! -e "$prof/zen-themes.json" ]; then
            ${pkgs.coreutils}/bin/cp "${./dotfiles/zen/zen-themes.json}" "$prof/zen-themes.json"
            ${pkgs.coreutils}/bin/chmod u+w "$prof/zen-themes.json"
          fi
        fi
      done
    fi
  '';
}
