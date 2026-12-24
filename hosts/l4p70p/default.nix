{ config, pkgs, lib, ... }: {

  imports = [
    ./hardware-configuration.nix
    ../../modules
    ../../modules/gnome.nix
    ../../modules/printing.nix
  ];

  hostname = "l4p70p";
  configDir = "${config.homeDir}/Documents/nixos-config";

  # boot 
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
    kernelPackages = pkgs.linuxPackages_latest;
    initrd.luks.devices."luks-3663e4db-ae9e-44db-a184-c923753a4433".device = "/dev/disk/by-uuid/3663e4db-ae9e-44db-a184-c923753a4433";
  };

  # system76 hardware settings
  hardware.system76.enableAll = true;

  # bluetooth
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # run non-nix executables
  programs.nix-ld.enable = true;

  # run non-free programs
  nixpkgs.config.allowUnfree = true;

  # fix for trackpad breaking after wake from suspend
  boot.blacklistedKernelModules = [ "psmouse" ];

  # fix for tailscale breaking after wake from suspend
  systemd.services.tailscale-restart = {
    enable = true;
    description = "restart tailscale after waking from suspend";
    after = [ "suspend.target" ];
    wantedBy = [ "suspend.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = ''
        ${pkgs.bash}/bin/bash -c "sleep 2 && \
        ${pkgs.tailscale}/bin/tailscale down && \
        ${pkgs.tailscale}/bin/tailscale up"
      '';
    };
  };

  # home manager
  programs.fuse.userAllowOther = true;
  home-manager.users.${config.username} = {

    imports = [ ../../modules/thunderbird.nix ];

    services.flatpak.packages = [
      "com.calibre_ebook.calibre"
      "org.signal.Signal"
      "app.rufin.rufin"
      "md.obsidian.Obsidian"
    ];

    home.packages = (with pkgs; [
      corefonts android-tools gnomeExtensions.paperwm
    ]);

    services.syncthing.enable = true;

  };

  system.stateVersion = "26.05";

}
