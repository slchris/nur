# mattzcarey/everystate：Rust 写的 TLA+ 模型检查器（兼容 TLC，无需 Java）。
# 上游有预编译 release，但未开 sqlite 特性；这里从源码构建并打开 sqlite，
# 支持 `-store sqlite:FILE` 把大状态空间落盘。
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  sqlite,
}:

let
  version = "0.4.13";
in
rustPlatform.buildRustPackage {
  pname = "everystate";
  inherit version;

  src = fetchFromGitHub {
    owner = "mattzcarey";
    repo = "everystate";
    tag = "v${version}";
    hash = "sha256-S5WO+38y3DR47QJAvNSq5s4r4S+A1wsgkKsTMR56H2g=";
  };

  cargoHash = "sha256-96M0WitsEE06x9Keoqi097T51vbwcDRP3SEddvdtSHs=";

  # 开启可选的 SQLite 状态存储（上游 sqlite 特性直接链接系统 libsqlite3）。
  buildInputs = [ sqlite ];
  buildFeatures = [ "sqlite" ];

  meta = {
    description = "无需 Java、兼容 TLC 的高性能 TLA+ 模型检查器与形式化验证工具";
    homepage = "https://github.com/mattzcarey/everystate";
    changelog = "https://github.com/mattzcarey/everystate/releases/tag/v${version}";
    license = lib.licenses.mit;
    platforms = lib.platforms.unix;
    mainProgram = "everystate";
  };
}
