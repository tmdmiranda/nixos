{ pkgs, ... }:

{
  programs.vscode = {
    enable = true;

    package = pkgs.vscode.override {
      commandLineArgs = "--ozone-platform=x11 --force-device-scale-factor=1";
    };
  };
}
