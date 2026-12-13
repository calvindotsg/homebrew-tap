class MacUpkeep < Formula
  include Language::Python::Virtualenv

  desc "Automated macOS maintenance CLI (TOML-driven, weekly scheduler)"
  homepage "https://github.com/calvindotsg/mac-upkeep"
  url "https://github.com/calvindotsg/mac-upkeep/archive/refs/tags/v4.3.3.tar.gz"
  sha256 "0760bdee6188b59f062a03ec42a57c65edef9c8463cd8bd0f966fb99807fa44e"
  license "MIT"

  # pydantic comes bottled from homebrew-core rather than as a resource: typer
  # 0.29 pulls it in, and pydantic-core has no sdist build without Rust, so the
  # resource form broke every install on a Mac without a Rust toolchain.
  # The pydantic formula builds for python@3.14 and @3.15 only.
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"
  # All task tools (gcloud, pnpm, uv, fish, mole) are optional.
  # Auto-detected at runtime via shutil.which — missing tools are skipped.

  pypi_packages package_name:     "mac-upkeep",
                exclude_packages: ["pydantic"]

  resource "annotated-doc" do
    url "https://files.pythonhosted.org/packages/0b/7d/bdbf3062e5dae31da8b3de1e3269110beb93d268df4a7f6d22b167c6cee0/annotated_doc-0.0.7.tar.gz"
    sha256 "0a30ef8f5322a4173720ae6712dc9a5e58f5a19868f3f167b4b5778db066c2b5"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "shellingham" do
    url "https://files.pythonhosted.org/packages/58/15/8b3609fd3830ef7b27b655beb4b4e9c62313a4e8da8c676e142cc210d58e/shellingham-1.5.4.tar.gz"
    sha256 "8dbca0739d487e5bd35ab3ca4b36e11c4078f3a234bfce294b0a0291363404de"
  end

  resource "typer" do
    url "https://files.pythonhosted.org/packages/f4/8f/4583099c74623e04610d9df01ff58a9217935e88fdbd4b14167ebe99c134/typer-0.29.3.tar.gz"
    sha256 "8189a53bb9684dc551e0b61e71904b323214884f2eb14bfe71aa859ae980d10a"
  end

  def install
    virtualenv_install_with_resources
  end

  service do
    run [opt_bin/"mac-upkeep", "run"]
    run_type :cron
    cron "0 12 * * 1"
    run_at_load true
    # SHELL: ssh runs a ProxyCommand through $SHELL, and launchd hands agents the
    # LOGIN shell. Under this job that meant every `ssh` to a Cloudflare-Access
    # box started fish + the whole config.fish first, and fish 4.9.3 deadlocked
    # there (`starship init … | source` reading a pipe it held both ends of),
    # so the ProxyCommand never ran: 8/8 SSH tasks timed out on 2026-09-14 with
    # SHELL=fish and 8/8 connected with SHELL=/bin/sh, same job, minutes apart.
    # Tasks that need fish already name it (`shell = "fish --interactive -c"`).
    environment_variables PATH: std_service_path_env, SHELL: "/bin/sh"
    log_path var/"log/mac-upkeep.log"
    error_log_path var/"log/mac-upkeep.log"
    process_type :background
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mac-upkeep --version")
  end
end
