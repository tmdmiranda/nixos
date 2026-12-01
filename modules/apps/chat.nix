{ pkgs, ... }:
{
  home.packages = with pkgs; [
    parsec-bin
    (discord.override {
      commandLineArgs = "--ozone-platform=wayland";
    })
  ];
}
