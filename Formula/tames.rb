class Tames < Formula
  desc "Play Game Boy, Game Boy Color and Game Boy Advance games in a terminal"
  homepage "https://github.com/nafisk/Tames"
  url "https://github.com/nafisk/Tames/releases/download/v0.1.0/tames-0.1.0.tar.gz"
  sha256 "bbb1196f9219e81b4b3798db598ac253fb94e6a8221e496041ce33f858f13311"

  depends_on "cmake" => :build
  depends_on arch: :arm64
  depends_on :macos

  preserve_rpath

  resource "node-runtime" do
    url "https://nodejs.org/dist/v26.13.0/node-v26.13.0-darwin-arm64.tar.gz"
    sha256 "d38bd5e5a2ddce6bbb5ce45e46e208337da4d51fffe611e567fd32073d6439f6"
  end

  resource "mgba" do
    url "https://github.com/libretro/mgba.git", revision: "0756cfb071bf1031b60777cfa02efa360a015c32"
  end

  def install
    runtime = resource("node-runtime")
    runtime.stage buildpath/"tools"
    ENV.prepend_path "PATH", buildpath/"tools/bin"
    ENV["TAMES_NODE_ARCHIVE"] = runtime.cached_download.to_s
    ENV["HOME"] = (buildpath/"build-home").to_s
    (buildpath/"build-home/Developer").mkpath
    (buildpath/"build-home/Developer/termgba-mgba").make_symlink resource("mgba").cached_download
    system "npm", "ci", "--ignore-scripts", "--no-audit", "--no-fund"
    # Build with the same Apple tools as the verified Game Boy archive.
    ENV["PATH"] = "#{buildpath}/tools/bin:#{formula_opt_bin("cmake")}:/usr/bin:/bin:/usr/sbin:/sbin"
    system "/usr/bin/env", "-i", "HOME=#{buildpath}/build-home", "PATH=#{ENV["PATH"]}", "sh", "build-core.sh"
    system "node", "scripts/distribution/bundle.mjs", libexec
    bin.install_symlink libexec/"tames"
  end

  post_install_steps do
    # Restore private directory permissions after Homebrew normalizes a keg.
    set_permissions ".native", "0700", base: :libexec, recursive: false
  end

  test do
    report = JSON.parse(shell_output("#{bin}/tames doctor --json"))
    %w[gba gbc gb].each do |system|
      assert_equal "ready", report.fetch("builds").fetch(system).fetch("status")
    end
  end
end
