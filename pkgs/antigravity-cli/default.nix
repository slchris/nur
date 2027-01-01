# Antigravity CLI（agy）的官方预编译二进制，每个平台是一个 300MB 左右的 Go 单文件。
#
# 上游只提供一份 manifest（无 GitHub release），所以这里直接按 manifest 里的
# 版本、URL 与 sha512 重新打包；升级由 scripts/update.py 每天检查
# https://storage.googleapis.com/antigravity-public/antigravity-cli/latest 后改写本文件。
#
# 二进制会在运行期间后台拉新版本替换自己，在只读的 Nix store 里既更不了也不该更，
# 所以用 makeWrapper 设 AGY_CLI_DISABLE_AUTO_UPDATE=1 关掉；要升级就等 CI 或改 version 与 hash。
#
# 登录态、对话与配置都在 ~/.gemini/ 下，不进 Nix store。
{
  lib,
  stdenvNoCC,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
}:

let
  version = "1.6.8";
  sources = {
    "aarch64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.8-5104490874011648/darwin-arm/cli_mac_arm64.tar.gz";
      hash = "sha512-9/nsc+2HXs5XP9LrvMz0kqY9ce0xmCd6mOKmPDS0sXzzLOfLRATGRZxXOPKR4093EE4LCplW/KD2Um/j8d4VLw==";
    };
    "aarch64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.8-5104490874011648/linux-arm/cli_linux_arm64.tar.gz";
      hash = "sha512-NWe0WkH+UCVVDMuyV2juJcIlP04Ry4m0/jHL5n0JaXz4ZhPFRbo0NKjzV4A22jeKUca4ACoR0QbAGyx16I2jMA==";
    };
    "x86_64-darwin" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.8-5104490874011648/darwin-x64/cli_mac_x64.tar.gz";
      hash = "sha512-RZzdjaK5wr+pJ2/VWKZNbkzzwBvQ9dN6Ax7FsrPJnp8nE5j+yTras3FO15H9yhjMLey6gX0fM1r/hqM3YMMVow==";
    };
    "x86_64-linux" = {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.6.8-5104490874011648/linux-x64/cli_linux_x64.tar.gz";
      hash = "sha512-zeKfH4JEasAeexKmmn5CYL2nM7/OtgxEJ1CVOZfojMZfmadnGJXj0CEeSFdvMw6kEJDg79c7e+9LAcX6wXm/Lw==";
    };
  };
  source =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "antigravity-cli: 没有 ${stdenvNoCC.hostPlatform.system} 的预编译包");
in
stdenvNoCC.mkDerivation {
  pname = "antigravity-cli";
  inherit version;

  src = fetchurl { inherit (source) url hash; };

  # 压缩包顶层就是 antigravity 这一个文件。
  sourceRoot = ".";

  nativeBuildInputs = [
    makeWrapper
  ]
  ++ lib.optionals stdenvNoCC.hostPlatform.isElf [ autoPatchelfHook ];

  dontConfigure = true;
  dontBuild = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/libexec $out/bin
    install -m755 antigravity $out/libexec/agy
    makeWrapper $out/libexec/agy $out/bin/agy \
      --set AGY_CLI_DISABLE_AUTO_UPDATE 1
    runHook postInstall
  '';

  meta = {
    description = "Antigravity CLI (agy), as the official prebuilt binary";
    homepage = "https://antigravity.google";
    changelog = "https://antigravity.google/changelog";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = builtins.attrNames sources;
    mainProgram = "agy";
  };
}
