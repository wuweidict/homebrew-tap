class Wudict < Formula
  desc "Dictionary server for the browser: MDict, StarDict, DSL, ZIM, wudict markdown"
  homepage "https://wudict.legbehindneck.com"
  url "https://github.com/wuweidict/wudict/archive/refs/tags/v3.7.12.tar.gz"
  sha256 "8e5696d8c2781998a93275f7a1d59665e3d39b60503afce6407c61e1030f794a"
  license "GPL-3.0-or-later"
  head "https://github.com/wuweidict/wudict.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    root_url "https://github.com/wuweidict/homebrew-tap/releases/download/wudict-3.7.12"
    sha256 cellar: :any_skip_relocation, arm64_sequoia: "6fd5c174f5635991c5416c341da9979417fb6b33bbca34dc2e4f313a072b98b9"
    sha256 cellar: :any,                 x86_64_linux:  "87b66e525a6dd805f8c344c39050532b25864488ec5515f49d25b738385b46a8"
  end

  depends_on "go" => :build

  # `test do` serves on a free loopback port; the build itself stays offline
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    # The cgo flavour: SQLite FTS5 (mattn/go-sqlite3) and the Speex decoder
    # are compiled in, so the binary has no runtime dependencies.
    ENV["CGO_ENABLED"] = "1"
    ldflags = "-X github.com/wuweidict/wudict/internal/cli.Version=v#{version}"
    system "go", "build", *std_go_args(ldflags:, tags: "sqlite_fts5")
  end

  service do
    # --tray gives the login service the app's menu-bar icon (open, rescan,
    # quit). Quit exits 0, and a second copy hands over to the running one
    # with exit 0, so only a failed exit is restarted.
    run macos: [opt_bin/"wudict", "serve", "--no-browser", "--tray"],
        linux: [opt_bin/"wudict", "serve", "--no-browser"]
    keep_alive successful_exit: false
    log_path var/"log/wudict.log"
    error_log_path var/"log/wudict.log"
  end

  test do
    dicts = testpath/"Dictionaries"
    dict = dicts/"brew.wudict.md"
    dict.write <<~MARKDOWN
      # Brew Test
      wudict: 1
      from: en
      to: en

      ## serendipity

      The faculty of making happy discoveries by accident.

      ## brew

      To make beer by steeping, boiling and fermenting.
    MARKDOWN

    # The library is ~/.wudict/db on macOS and $XDG_DATA_HOME/wudict/db on
    # Linux; DB_DIR names one folder for both.
    library = testpath/"library"
    ENV["DB_DIR"] = library.to_s

    # Exact search ignores case.
    assert_match "happy discoveries",
      shell_output("#{bin}/wudict lookup -format text #{dict} SERENDIPITY")

    # The full-text index needs SQLite FTS5, which only the cgo build has.
    system bin/"wudict", "ingest", "-fulltext", dict
    assert_match "steeping",
      shell_output("#{bin}/wudict fts -format text #{library}/brew fermenting")

    port = free_port
    url = "http://127.0.0.1:#{port}/api/search?q=brew"
    with_test_process(bin/"wudict", "serve", "--no-browser", "--no-tray",
                      "--port", port.to_s, "--dict-dir", dicts.to_s) do
      50.times do
        break if quiet_system "curl", "-sf", "-o", File::NULL, url

        sleep 0.2
      end
      assert_match "fermenting", shell_output("curl -sf '#{url}'")
    end

    assert_match "v#{version}", shell_output("#{bin}/wudict --version")
  end
end
