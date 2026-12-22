# Google 官方 Colab CLI（googlecolab/google-colab-cli，命令名 `colab`）。
# nixpkgs 尚未收录它及两个前置依赖 jupyter-mimetypes、jupyter-kernel-client；
# 其中 jupyter-kernel-client 取上游 uv.lock 锁定的 googlecolab fork（提供 ColabKernelClient）。
{
  lib,
  fetchFromGitHub,
  fetchPypi,
  git,
  python3Packages,
}:

let
  version = "0.8.1";

  # nixos-26.05 的 filelock 停在 3.20.3，缺少 colab-cli 运行期使用的 ReadWriteLock。
  filelock =
    if lib.versionAtLeast python3Packages.filelock.version "3.29.2" then
      python3Packages.filelock
    else
      python3Packages.filelock.overridePythonAttrs (_: rec {
        version = "3.29.7";
        src = fetchPypi {
          pname = "filelock";
          inherit version;
          hash = "sha256-W0gZeXl65p5y8LOJ2JqAvdWFwmDFs/H7nApbqbs/GV0=";
        };
        doCheck = false;
      });

  jupyter-mimetypes = python3Packages.buildPythonPackage rec {
    pname = "jupyter-mimetypes";
    version = "0.3.0";
    pyproject = true;

    src = fetchPypi {
      pname = "jupyter_mimetypes";
      inherit version;
      hash = "sha256-bQhwpWzggQ6cJWvsCRoo+uP0Dbyb+52xnDVIPWzITD0=";
    };

    build-system = [ python3Packages.hatchling ];

    dependencies = with python3Packages; [
      ipython
      typing-extensions
    ];

    # 上游单元测试依赖 jupyter-server 与 torch，这里仅做导入校验。
    doCheck = false;
    pythonImportsCheck = [ "jupyter_mimetypes" ];
  };

  jupyter-kernel-client = python3Packages.buildPythonPackage {
    pname = "jupyter-kernel-client";
    version = "0.8.0";
    pyproject = true;

    src = fetchFromGitHub {
      owner = "googlecolab";
      repo = "jupyter-kernel-client";
      rev = "f18e982c3265df5e923aa9def101ab3fd737e139";
      hash = "sha256-A2c78qPdY5HIdAmcr1PP3UbtMty84zrNnvZItu7Rk+E=";
    };

    build-system = [ python3Packages.hatchling ];

    dependencies = [
      jupyter-mimetypes
    ]
    ++ (with python3Packages; [
      jupyter-client
      jupyter-core
      requests
      traitlets
      typing-extensions
      websocket-client
    ]);

    # 上游测试需启动真实 jupyter-server，仅保留导入检查。
    doCheck = false;
    pythonImportsCheck = [ "jupyter_kernel_client" ];
  };
in
python3Packages.buildPythonApplication {
  pname = "google-colab-cli";
  inherit version;
  pyproject = true;

  src = fetchPypi {
    pname = "google_colab_cli";
    inherit version;
    hash = "sha256-Gxjz4t5ggiutqVmuvfS/V2+tWvssbLUviSSUYyppu6Y=";
  };

  build-system = with python3Packages; [
    hatchling
    hatch-vcs
  ];

  # nixos-26.05 的 typer 为 0.24.0（上游写 >=0.24.1）；
  # jupyter-kernel-client 使用上游 uv.lock 锁定的 googlecolab fork（包内版本号 0.8.0）。
  pythonRelaxDeps = [
    "jupyter-kernel-client"
    "typer"
  ];

  dependencies = [
    filelock
    jupyter-kernel-client
  ]
  ++ (with python3Packages; [
    click
    google-auth
    google-auth-oauthlib
    html2text
    keyring
    nbformat
    packaging
    prompt-toolkit
    pydantic
    pygments
    requests
    rich
    typer
    typing-extensions
    websocket-client
  ]);

  nativeCheckInputs = [
    git
  ]
  ++ (with python3Packages; [
    pytestCheckHook
    pytest-mock
  ]);

  preCheck = ''
    export HOME="$(mktemp -d)"
  '';

  pythonImportsCheck = [ "colab_cli" ];

  meta = {
    description = "Google 官方 Colab 命令行客户端（远程 GPU/TPU 会话与代码执行）";
    homepage = "https://github.com/googlecolab/google-colab-cli";
    changelog = "https://github.com/googlecolab/google-colab-cli/releases/tag/v${version}";
    license = lib.licenses.asl20;
    platforms = lib.platforms.unix;
    mainProgram = "colab";
  };
}
