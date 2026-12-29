cask "qbit-neors" do
  version "0.3.9"
  sha256 "43e3cd914c37bc65b946202f057adc2a54149a41dbc1b5b10b7be3139d0de277"

  url "https://github.com/sermelipharo/qBit-NeoRS/releases/download/v#{version}/qBit-NeoRS-#{version}-arm64.zip"
  name "qBit NeoRS"
  desc "Native BitTorrent client with a Rust core"
  homepage "https://neors.lex.mk/"

  livecheck do
    url "https://github.com/sermelipharo/qBit-NeoRS"
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :golden_gate

  app "qBit NeoRS.app"

  # Not notarized, so Gatekeeper would refuse the first launch.
  preflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{staged_path}}/qBit NeoRS.app"],
        must_succeed: false
  end

  uninstall quit: "mk.lex.qbitneors"

  zap trash: [
    "~/Library/Application Scripts/mk.lex.qbitneors.quicklook",
    "~/Library/Application Scripts/mk.lex.qbitneors.widgets",
    "~/Library/Application Support/qBit NeoRS",
    "~/Library/Caches/mk.lex.qbitneors",
    "~/Library/Containers/mk.lex.qbitneors.quicklook",
    "~/Library/Containers/mk.lex.qbitneors.widgets",
    "~/Library/HTTPStorages/mk.lex.qbitneors",
    "~/Library/Preferences/mk.lex.qbitneors.plist",
    "~/Library/Saved Application State/mk.lex.qbitneors.savedState",
  ]

  caveats <<~EOS
    #{token} is not notarized by Apple. This cask removes the quarantine flag
    so that it opens right away, which also skips the Gatekeeper check.
    If macOS still blocks it, run:

      xattr -dr com.apple.quarantine "#{appdir}/qBit NeoRS.app"
  EOS
end
