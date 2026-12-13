{ self, pkgs, ... }:
{
  herd = {
    desktop.enable = true;
    boot.grub.enable = false;
    boot.systemd.enable = true;
    comin.branches.main.operation = "boot";
    home-manager.enable = true;
    packages.unfree.predicate = [
      "code"
      "vscode"
      "bambu-studio"
      "rev-hardware-client-2"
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
        # Not a secure password. Go nuts, scrapers.
        hashedPassword = "$y$j9T$BN5fvfmYxHqJVGoHUmle.0$fxCfLjaVXeRYRBB1Zju5OEQN.tNic88jyLq.wYbaqZD";
        openssh.authorizedKeys.keys = [
          "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJIjvv25XXwfztlBSEnQRT6f/27wmc/6R+rMRnUaqneY nh-laptops"
        ];
      };
    };
  };

  # Home Manager Config:
  home-manager.users = {
    nerdherd4043 = import "${self}/home/hosts/nerdherd4043.nix";
  };

  programs.java = {
    enable = true;
    package = pkgs.temurin-bin-17;
  };

  services.udev.packages = with pkgs; [
    rev-hardware-client-2
  ];

  # Don't use up all resources to build derivations
  nix.settings.cores = 1;
}
