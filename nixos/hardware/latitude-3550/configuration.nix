{ inputs, pkgs, ... }:
{
  imports = [
    inputs.disko.nixosModules.disko
    ./disk-configuration.nix
    ./hardware-configuration.nix

    ../generic/team-laptop.nix
  ];

  herd = {
    packages.unfree.predicate = [
      "intel-ocl"
    ];
  };

  # For i3-4005U:
  hardware.intel-gpu-tools.enable = true;
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-vaapi-driver
      intel-ocl
    ];
  };
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "i965";
    VDPAU_DRIVER = "va_gl";
  };
  services.xserver.videoDrivers = [ "modesetting" ];

  # Set touchpad to use natural scrolling inside of KDE Plasma
  home-manager.sharedModules = [
    {
      qt.kde.settings = {
        kcminputrc.Libinput."2"."7"."SynPS/2 Synaptics TouchPad".NaturalScroll = true;
      };
    }
  ];
}
