{ pkgs, ... }:
{
  imports = [
    ./disk-configuration.nix
    ./hardware-configuration.nix
  ];

  herd = {
    audio.enable = true;
    networking.wifi.enable = true;
    tailscale.enable = true;
    comin.timeoutMin = 60;
    browser-kiosk.enable = true;
  };

  networking.hostName = "poppy";

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      # For i5-6500T:
      intel-media-driver
    ];
  };

  users = {
    mutableUsers = false;
    users = {
      nerdherd4043 = {
        isNormalUser = true;
        extraGroups = [
          "networkmanager"
          "video"
          "wheel"
        ];
        hashedPassword = "$y$j9T$BN5fvfmYxHqJVGoHUmle.0$fxCfLjaVXeRYRBB1Zju5OEQN.tNic88jyLq.wYbaqZD";
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ3jJxl0RQclWmAUbA2/o5qvIt+yXzF+J3xkHQdr7PlP"
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDwZSohB4Ub1uoMZ2rHM7zgK+oBl7CGakKQo3emz2z5b" # Bitwarden
        ];
      };
    };
  };

  networking.nameservers = [
    "1.1.1.1"
    "9.9.9.9"
  ];

  # Use latest kernel to get driver for better USB wifi adapter
  boot.kernelPackages = pkgs.linuxPackages_latest;

  specialisation = {
    kiosk.configuration = {
      system.nixos.tags = [ "kiosk" ];
      environment.etc."specialisation".text = "kiosk";

      herd.browser-kiosk.startOnBoot = true;
    };
  };

  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
