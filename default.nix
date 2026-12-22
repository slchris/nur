# NUR 的入口：返回本仓库的包，以及保留名 lib、overlays、nixosModules。
# 不在这里导入 <nixpkgs>，由调用方传入 pkgs。
{
  pkgs ? import <nixpkgs> { },
  # openclaw 的打包脚本与 bundled acpx 复用官方 nix-openclaw；没有它就不暴露 openclaw。
  nix-openclaw ? null,
  system ? pkgs.stdenv.hostPlatform.system,
}:

let
  inherit (pkgs) lib;
in
{
  lib = import ./lib { inherit pkgs; };
  nixosModules = import ./nixos-modules;
  overlays = import ./overlays;

  antigravity-cli = pkgs.callPackage ./pkgs/antigravity-cli { };
  claude-desktop = pkgs.callPackage ./pkgs/claude-desktop { };
  dae = pkgs.callPackage ./pkgs/dae { };
  deepseek-harness = pkgs.callPackage ./pkgs/deepseek-harness { };
  everystate = pkgs.callPackage ./pkgs/everystate { };
  google-colab-cli = pkgs.callPackage ./pkgs/google-colab-cli { };
  kixdns = pkgs.callPackage ./pkgs/kixdns { };
  kixparadigm = pkgs.callPackage ./pkgs/kixparadigm { };
  macbook81-firmware = pkgs.callPackage ./pkgs/macbook81/firmware.nix { };
  macbook81-hda = pkgs.callPackage ./pkgs/macbook81/hda-driver.nix {
    kernel = pkgs.linuxPackages.kernel;
  };
  macbook81-spi-resume = pkgs.callPackage ./pkgs/macbook81/spi-resume.nix { };
  pi = pkgs.callPackage ./pkgs/pi { };
  snell-server = pkgs.callPackage ./pkgs/snell-server { };
  stalwart_0_16 = pkgs.callPackage ./pkgs/stalwart-0_16 { };
  stalwart-cli_1 = pkgs.callPackage ./pkgs/stalwart-cli-1 { };
  sops_3_13 = pkgs.callPackage ./pkgs/sops-3_13 { };
  vercel = pkgs.callPackage ./pkgs/vercel { };
}
// lib.optionalAttrs (nix-openclaw != null) {
  openclaw = pkgs.callPackage ./pkgs/openclaw { inherit nix-openclaw system; };
}
