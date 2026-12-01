{ pkgs, ... }:
{
  home.packages = with pkgs; [
    (callPackage ../wallpiper.nix { })
    wl-clipboard
    hyprpicker
    cliphist
    brightnessctl
    kitty
    grim
    slurp
    hyprshot
    hyprlock
    networkmanagerapplet
    bibata-cursors
    awww
    mpvpaper
  ];

  home.file.".config/hypr" = {
    target = ".config/hypr";
    source = ./config;
    recursive = true;
    force = true;
  };

  systemd.user.services.wallpiper = {
    Unit = {
      Description = "Wallpiper";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service.ExecStart = "${pkgs.bash}/bin/bash ${./config/scripts/wallpiper.sh}";
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
