{
  description = "CUDA C++ development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          cudaSupport = true;
        };
      };

      lib = pkgs.lib;
      cuda = pkgs.cudaPackages_12_8;
      stdenv = cuda.backendStdenv;
      gcc = stdenv.cc;
      clang-tools = pkgs.clang-tools.override {
        clang = pkgs.llvmPackages.clang.override { gccForLibs = gcc.cc; };
      };
      toolkit = pkgs.symlinkJoin {
        name = "cuda-toolkit-${cuda.cuda_nvcc.version}";
        paths = [
          cuda.cuda_nvcc
          (lib.getInclude cuda.cuda_cudart)
          (lib.getLib cuda.cuda_cudart)
          (lib.getInclude cuda.cccl)
          (lib.getInclude cuda.libcurand)
        ];
      };
      clangd-config = pkgs.writeText "clangd-config" ''
        CompileFlags:
          Compiler: ${pkgs.llvmPackages.clang-unwrapped}/bin/clang++
          Add:
            - -std=c++17
            - -isystem${lib.getDev gcc.cc}/include/c++/${gcc.version}
            - -isystem${lib.getDev gcc.cc}/include/c++/${gcc.version}/${stdenv.hostPlatform.config}
            - -isystem${lib.getDev stdenv.cc.libc}/include

        ---
        If:
          PathMatch: '.*\.(cu|cuh|h|hpp)$'
        CompileFlags:
          Add:
            - -xcuda
            - --cuda-path=${toolkit}
            - --cuda-gpu-arch=sm_89
            - --cuda-host-only
      '';

    in {
      devShells.${system}.default =
        (pkgs.mkShell.override {
          inherit stdenv;
        }) {
          packages = with pkgs; [
            toolkit
            clang-tools
            gnumake
          ];
          shellHook = ''
            export LD_LIBRARY_PATH=/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
            ln -sfn ${clangd-config} .clangd
          '';
        };

      packages.${system}.clangd-config = clangd-config;
    };
}
