{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.herd.browser-kiosk;
  inherit (lib)
    mkEnableOption
    mkForce
    mkIf
    ;
in
{
  options.herd.browser-kiosk = {
    enable = mkEnableOption "herd browser-kiosk";
    startOnBoot = mkEnableOption "starting the kiosk on boot";
  };

  config = mkIf cfg.enable {
    # Allow unfree chromium package for WideVine
    herd.packages.unfree.predicate = [
      "chromium"
      "chromium-unwrapped"
      "widevine-cdm"
    ];

    environment.systemPackages = with pkgs; [
      (chromium.override {
        enableWideVine = true;
        commandLineArgs = [
          # Enable Manifest V2 support for ublock origin
          "--disable-features=ExtensionManifestV2Unsupported,ExtensionManifestV2Disabled"
        ];
      })

      wtype
    ];

    programs.chromium = {
      enable = true;
      extensions = [
        "cjpalhdlnbpafiamejdnhcphjbkeiagm;https://clients2.google.com/service/update2/crx" # ublock origin
      ];
      extraOpts = {
        "BrowserSignin" = 0;
        "SyncDisabled" = true;
        "PasswordManagerEnabled" = false;
        "HttpsOnlyMode" = "force_enabled";
      };
    };

    environment.etc = {
      # Script that cage runs for kiosk mode.
      # Editable, but resets to the following on system build:
      "cage-script/kiosk.sh" = {
        source = pkgs.writeShellScript "cage-script-kiosk" ''
          # URL to open:
          URL="https://nerdherd4043.org"

          # Run chromium in kiosk mode:
          /run/current-system/sw/bin/chromium --hide-scrollbars --kiosk "$URL" &

          # Fullscreen the video after 10 seconds by pressing "f"
          sleep 10
          ${lib.getExe pkgs.wtype} f
        '';
        mode = "0755";
      };
    };

    services.cage = {
      enable = true;
      program = "/etc/cage-script/kiosk.sh";
      extraArguments = [
        "-d" # Don't render client-side decorations
        "-m last" # Use only the last monitor connected
        "-s" # Allow TTY switching
      ];
      environment = {
        # WLR_LIBINPUT_NO_DEVICES = "1"; # Disable input devices (maybe?)
        NIXOS_OZONE_WL = "1";
      };
      user = "nerdherd4043";
    };

    systemd.services = {
      "cage-tty1" = {
        wantedBy = mkIf (!cfg.startOnBoot) (mkForce [ ]);

        # Only start after network is active
        after = [ "network.target" ];
        # Always restart the browser when closed
        serviceConfig.Restart = "always";
      };
    };
  };
}
