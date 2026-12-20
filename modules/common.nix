# Shared configuration for every host. Host-specific quirks (hardware,
# kernel choice, per-machine services) live in ../hosts/<name>/default.nix.
{ config, pkgs, inputs, ... }:

{
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.supportedFilesystems = [ "ntfs" ];
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  # Enable networking
  networking.networkmanager.enable = true;

  # O2 DNS returns a captive-portal IP for ani.iloader.app (*.o2.cz cert →
  # iloader "builder error" / get_headers failures). Pin the real Cloudflare edge.
  networking.hosts."104.21.65.101" = [ "ani.iloader.app" ];

  # Set your time zone.
  time.timeZone = "Europe/Prague";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "cs_CZ.UTF-8";
    LC_IDENTIFICATION = "cs_CZ.UTF-8";
    LC_MEASUREMENT = "cs_CZ.UTF-8";
    LC_MONETARY = "cs_CZ.UTF-8";
    LC_NAME = "cs_CZ.UTF-8";
    LC_NUMERIC = "cs_CZ.UTF-8";
    LC_PAPER = "cs_CZ.UTF-8";
    LC_TELEPHONE = "cs_CZ.UTF-8";
    LC_TIME = "cs_CZ.UTF-8";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "cz";
    variant = "";
  };

  console.useXkbConfig = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."oliver" = {
    isNormalUser = true;
    description = "oliver";
    extraGroups = [ "networkmanager" "wheel" "input" "nordvpn" "docker" "lp" "libvirtd" "kvm" ];
    packages = with pkgs; [];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [ inputs.antigravity-nix.overlays.default ];

  # List services that you want to enable:
  programs.niri.enable = true;

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd niri-session";
        user = "greeter";
      };
    };
  };

  # Stop post-LUKS systemd status lines from scribbling over tuigreet's TUI.
  # https://github.com/apognu/tuigreet/issues/68#issuecomment-1230760343
  systemd.services.greetd.serviceConfig = {
    Type = "idle";
    StandardInput = "tty";
    StandardOutput = "tty";
    StandardError = "journal";
    TTYReset = true;
    TTYVHangup = true;
    TTYVTDisallocate = true;
  };

  services.flatpak.enable = true;

  virtualisation.docker.enable = true;

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;
    };
  };
  virtualisation.spiceUSBRedirection.enable = true;
  programs.virt-manager.enable = true;

  # System / session packages only — user apps live in home.nix
  environment.systemPackages = with pkgs; [
    tuigreet
    util-linux
    flatpak
    fuse # for AppImages (nixpkgs dropped fuse2 EOL)
    appimage-run
    bluez
    # Polkit agent for niri session (spawned from niri config)
    polkit_gnome
    (writeShellScriptBin "polkit-gnome-authentication-agent-1" ''
      exec ${polkit_gnome}/libexec/polkit-gnome-authentication-agent-1 "$@"
    '')
    # pacman -Syu analogue: refresh flake.lock then rebuild this host (+ flatpak).
    (writeShellScriptBin "nix-switch" ''
      set -euo pipefail
      flakeRoot="''${NIXOS_FLAKE:-$HOME/Nixos}"
      host="$(hostname)"
      update=true
      rebuildArgs=()

      for arg in "$@"; do
        case "$arg" in
          --no-update) update=false ;;
          *) rebuildArgs+=("$arg") ;;
        esac
      done

      if ! test -f "$flakeRoot/flake.nix"; then
        echo "error: no flake.nix in $flakeRoot (set NIXOS_FLAKE)" >&2
        exit 1
      fi

      cd "$flakeRoot"

      if $update; then
        echo "Updating flake inputs..."
        ${pkgs.nix}/bin/nix flake update
      fi

      echo "Switching $host..."
      sudo ${pkgs.nixos-rebuild}/bin/nixos-rebuild switch \
        --flake "$flakeRoot#$host" \
        "''${rebuildArgs[@]}"

      if command -v flatpak >/dev/null; then
        echo "Updating Flatpaks..."
        flatpak update -y || true
      fi
    '')
  ];

  programs.fish.enable = true;
  users.users.oliver.shell = pkgs.fish;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    extra-substituters = [
      "https://sonora.cachix.org"
      "https://cache.nixos-cuda.org"
    ];
    extra-trusted-public-keys = [
      "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };

  security.rtkit.enable = true;
  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    # Certain features, including CLI integration and system authentication support,
    # require enabling PolKit integration on some desktop environments (e.g. Plasma).
    polkitPolicyOwners = [ "oliver" ];
  };

  fonts.packages = with pkgs; [
    iosevka
    nerd-fonts.symbols-only
    nerd-fonts.iosevka
    lexend
    open-sans
  ];

  # Load the uinput kernel module
  boot.kernelModules = [ "uinput" ];

  # Grant access to /dev/uinput for the input group
  services.udev.extraRules = ''
    KERNEL=="uinput", SUBSYSTEM=="misc", OPTIONS+="static_node=uinput", TAG+="uaccess", GROUP="input", MODE="0660"
  '';

  # XR glasses user-space driver (udev + systemd --user xr-driver)
  services.xrlinuxdriver.enable = true;

  # Local LLM server (single root partition on all hosts, so default /var/lib/ollama
  # shares storage with /home; per-host GPU acceleration package lives in hosts/*/default.nix).
  services.ollama.enable = true;

  # Native Wallpaper Engine on Wayland (user unit; needs ~/.config/we-layerd/config.toml)
  services.we-layerd.enable = true;

  programs.localsend = {
    enable = true;
    openFirewall = true; # opens the ports LocalSend needs
  };

  programs.steam = {
    enable = true;
    extraCompatPackages = with pkgs; [ proton-ge-bin ];
  };
  hardware.graphics.enable32Bit = true;

  # Generic linux-x64 ELFs need a real dynamic linker.
  # Without this, /lib64/ld-linux-x86-64.so.2 is stub-ld and binaries fail with
  # "NixOS cannot run dynamically linked executables". Re-login after enabling.
  programs.nix-ld.enable = true;
  
  systemd.services.NetworkManager-wait-online.enable = false;
  
  services.nordvpn.enable = true;
  services.usbmuxd.enable = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  zramSwap.enable = true;

  services.blueman.enable = true;
  services.upower.enable = true;

  # Printing: CUPS GUI + drivers + mDNS (USB / IPP Everywhere / AirPrint)
  services.printing = {
    enable = true;
    browsed.enable = true;
    drivers = with pkgs; [
      gutenprint
      hplipWithPlugin
      epson-escpr
      epson-escpr2
      foomatic-db-ppds
      foomatic-db-nonfree
    ];
  };
  programs.system-config-printer.enable = true;
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
