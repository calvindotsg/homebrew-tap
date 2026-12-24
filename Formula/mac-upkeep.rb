class MacUpkeep < Formula
  include Language::Python::Virtualenv

  desc "Automated macOS maintenance CLI (TOML-driven, weekly scheduler)"
  homepage "https://github.com/calvindotsg/mac-upkeep"
  url "https://github.com/calvindotsg/mac-upkeep/archive/refs/tags/v4.3.6.tar.gz"
  sha256 "aecb2b0153c9d3320212215d6df6a45ddca1ecc04ee1446c9cce72d67e20f262"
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
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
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
    url "https://files.pythonhosted.org/packages/a8/84/3551659d0d3d54c329b8ac35754c17e4e1270f59910c2c1e5a13f7366d29/typer-0.29.5.tar.gz"
    sha256 "10a9806f2b03a5579ab2ebce39c5daba9c268b61b1a3e485db040ea0e1342e68"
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
