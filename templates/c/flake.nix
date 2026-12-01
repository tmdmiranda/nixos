{
  description = "C development shell";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      lib = pkgs.lib;
      clangd-config = pkgs.writeText "clangd-config" ''
        CompileFlags:
          Compiler: ${pkgs.llvmPackages.clang-unwrapped}/bin/clang
          Add:
            - -std=c17
            - -isystem${lib.getDev pkgs.stdenv.cc.libc}/include
      '';
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [ gcc clang-tools gnumake ];
        shellHook = ''
          ln -sfn ${clangd-config} .clangd
        '';
      };
    };
}
