{ pkgs, lib, modulesPath, ... }:
{
  # shortcut: nixpkgs #593243, remove once the channel includes #594659.
  disabledModules = [ "virtualisation/virtualbox-host.nix" ];
  imports = [
    (builtins.toFile "virtualbox-host.nix" (builtins.replaceStrings
      [ "inherit virtualbox;" ]
      [ "virtualboxHardened = virtualbox;" ]
      (builtins.readFile "${modulesPath}/virtualisation/virtualbox-host.nix")))
  ];

  programs.ssh.startAgent = true;

  programs.hyprland.enable = true;
  programs.hyprland.withUWSM = true;
  programs.uwsm.enable = true;
  programs.waybar.enable = true;
  systemd.user.services.waybar.wantedBy = lib.mkForce [ ];
  programs.steam.enable = true;
  programs.wireshark.enable = true;
  programs.nix-ld.enable = true;
  programs.firefox.enable = true;
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };

  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true;
  };

  virtualisation.docker = {
    enable = true;
    daemon.settings.features.buildkit = true;
    package = pkgs.docker.override {
      buildxSupport = true;
    };
  };

  environment.systemPackages = with pkgs; [
    vim
    git
    xhost
    wireguard-tools
  ];

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
