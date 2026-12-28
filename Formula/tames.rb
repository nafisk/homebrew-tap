class Tames < Formula
  desc "Play Game Boy Advance games in a terminal"
  homepage "https://github.com/nafisk/Tames"
  url "https://github.com/nafisk/Tames/archive/b3c776d32d9a879599ae7ddc59bb69fa626b3d71.tar.gz"
  version "0.1.0-preview.3"
  sha256 "02585b6e739c1c40bfdadae736a907937ae8a208526d5c2bf2f51ad2b5444700"

  depends_on "cmake" => :build
  depends_on arch: :arm64
  depends_on :macos

  resource "node-runtime" do
    url "https://nodejs.org/dist/v26.13.0/node-v26.13.0-darwin-arm64.tar.gz"
    sha256 "d38bd5e5a2ddce6bbb5ce45e46e208337da4d51fffe611e567fd32073d6439f6"
  end

  resource "mgba" do
    url "https://github.com/libretro/mgba.git", revision: "0756cfb071bf1031b60777cfa02efa360a015c32"
  end

  def install
    runtime = buildpath/"node-runtime"
    resource("node-runtime").stage runtime
    ENV.prepend_path "PATH", runtime/"bin"
    system "npm", "ci", "--ignore-scripts", "--no-audit", "--no-fund", "--no-bin-links"
    system "node", "--experimental-ffi", "scripts/inputs.mjs"

    # Only GBA is enabled in this preview. Use the upstream audio and GBA builders.
    mgba = resource("mgba").cached_download
    system "node", "scripts/build.mjs", "--audio"
    system "node", "--experimental-ffi", "--input-type=module", "-e", <<~JS, mgba
      import {prepareCandidateCore} from "./scripts/build.mjs"
      import {inspectStage} from "./src/app/probe.mjs"
      import {mkdirSync, renameSync} from "node:fs"
      const root = process.cwd() + "/.native"
      const stage = root + "/build.homebrew"
      process.umask(0o077)
      mkdirSync(stage)
      prepareCandidateCore(process.argv[1], stage, root)
      await inspectStage("build.homebrew")
      renameSync(stage + "/bridge.dylib", root + "/bridge.dylib")
    JS
    %w[tty-probe legacy-owner].each do |tool|
      system ENV.cc, "-std=c11", "-O2", "native/macos/#{tool}.c", "-o", ".native/#{tool}"
    end

    libexec.install "terminal.mjs", "src", "node_modules", "package.json", "package-lock.json", ".node-version"
    libexec.install runtime/"bin/node", runtime/"LICENSE" => "NODE-LICENSE"
    libexec.install mgba/"LICENSE" => "MGBA-LICENSE"
    (libexec/".native").install Dir[".native/{bridge.dylib,audio.dylib,tty-probe,legacy-owner,audio-probe}"]
    (bin/"tames").write <<~SH
      #!/bin/sh
      exec "#{libexec}/node" --experimental-ffi "#{libexec}/terminal.mjs" "$@"
    SH
    chmod 0700, libexec/".native"
  end

  test do
    report = JSON.parse(shell_output("#{bin}/tames doctor --json"))
    assert_equal "ready", report.fetch("builds").fetch("gba").fetch("status")
  end
end
