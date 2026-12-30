{ pkgs, username, ... }:

{
  # This is required because of some conflict with determinate nix.
  ids.gids.nixbld = 30000;

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
  };

  nix = {
    # This will allow you to use nix-darwin with Determinate. Some nix-darwin
    # functionality that relies on managing the Nix installation, like the
    # `nix.*` options to adjust Nix settings or configure a Linux builder,
    # will be unavailable.
    enable = false;
    # enable = true;
    # Necessary for using flakes on this system.
    # settings.experimental-features = "nix-command flakes";

    settings.download-buffer-size = 268435456; # 256MB
  };

  nixpkgs = {
    hostPlatform = "aarch64-darwin";
    config.allowUnfree = true;

    overlays = [
      # clang 23 on macOS rejects pointer type mismatches in these packages.
      # Both overrides downgrade that error to a warning, as nixpkgs does.
      (_final: prev: {
        # Used by powerlevel10k. Remove once
        # https://github.com/NixOS/nixpkgs/pull/609150 reaches nixpkgs-unstable.
        gitstatus = prev.gitstatus.override {
          callPackage = path: args:
            (prev.callPackage path args).overrideAttrs (old: {
              env = (old.env or { }) // {
                NIX_CFLAGS_COMPILE = toString [
                  (old.env.NIX_CFLAGS_COMPILE or "")
                  "-Wno-error=incompatible-pointer-types"
                ];
              };
            });
        };

        # Used to build devenv. Remove once
        # https://github.com/NixOS/nixpkgs/pull/608337 reaches nixpkgs-unstable.
        zig_0_16 = prev.zig_0_16.overrideAttrs (old: {
          cmakeFlags = old.cmakeFlags ++ [
            "-DCMAKE_C_FLAGS:STRING=-Wno-error=incompatible-pointer-types"
          ];
        });
      })
    ];
  };

  environment = {
    systemPackages = with pkgs; [
      aerospace
      neovim
      raycast
      vscode
    ];
  };

  nix-homebrew = {
    enable = true;

    # Apple Silicon Only
    enableRosetta = true;

    # User owning the Homebrew prefix
    user = username;
  };

  homebrew = {
    enable = true;
    brews = [
      "mas"
    ];
    casks = [
      # "antigravity"
      # "antigravity-cli"
      "blip"
      "claude"
      "claude-code"
      "chatgpt"
      "codex"
      # "figma"
      "ghostty"
      "google-chrome"
      "google-drive"
      "helium-browser"
      "linearmouse"
      "mullvad-vpn"
      # Keep Obsidian as a Homebrew cask for now: nixpkgs obsidian 1.13.4
      # fails on aarch64-darwin because its DMG unpacks under a versioned
      # folder instead of the expected Obsidian.app sourceRoot. Revisit after
      # updating nixpkgs.
      "obsidian"
      # "parallels"
      "synology-drive"
      "t3-code"
      # "visual-studio-code"
    ];
    masApps = {
      # "WhatsApp" = 310633997;
    };
    onActivation.cleanup = "zap";
    onActivation.autoUpdate = true;
    onActivation.upgrade = true;
  };

  fonts.packages = with pkgs; [
    nerd-fonts.fira-code
    nerd-fonts.fira-mono
    nerd-fonts.sauce-code-pro
  ];

  system = {
    primaryUser = username;

    defaults = {
      dock = {
        autohide = true;
        orientation = "left";
        persistent-apps = [
          "/Applications/Firefox.app"
          "/System/Applications/System Settings.app"
        ];
        show-recents = false;

        # Hot corners
        wvous-bl-corner = 11; # launchpad
        wvous-br-corner = 4; # desktop

        # Reorginize spaces based on recent use.
        mru-spaces = false;
      };

      finder = {
        AppleShowAllFiles = true;
        FXPreferredViewStyle = "Nlsv";
        FXRemoveOldTrashItems = true;
        NewWindowTarget = "Home";
        ShowPathbar = true;
        ShowStatusBar = true;
      };

      hitoolbox.AppleFnUsageType = "Change Input Source";

      NSGlobalDomain = {
        "com.apple.keyboard.fnState" = true;
        AppleICUForce24HourTime = true;
        KeyRepeat = 2;

      };

      trackpad = {
        Clicking = true;
        TrackpadThreeFingerTapGesture = 2;
      };

      universalaccess.reduceMotion = true;
    };
  };

  system.stateVersion = 5;
}
