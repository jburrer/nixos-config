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
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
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

  ## fix for trackpad breaking after wake from suspend
  #powerManagement.resumeCommands = ''
  #  ${pkgs.kmod}/bin/modprobe -r i2c_hid_acpi
  #  ${pkgs.kmod}/bin/modprobe i2c_hid_acpi
  #'';

  powerManagement.enable = true;
  systemd.services.fix-touchpad = {
    description = "Reload touchpad driver after resume";
    wantedBy = [ "sleep.target" ];
    before = [ "sleep.target" ];
    unitConfig.StopWhenUnneeded = true;
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.coreutils}/bin/true";
      ExecStop = pkgs.writeShellScript "fix-touchpad-resume" ''
        ${pkgs.coreutils}/bin/sleep 1
        ${pkgs.kmod}/bin/modprobe -r i2c_hid_acpi
        ${pkgs.kmod}/bin/modprobe i2c_hid_acpi
      '';
    };
  };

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
