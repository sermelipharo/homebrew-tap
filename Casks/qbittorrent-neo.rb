cask "qbittorrent-neo" do
  version "0.3.0"
  sha256 "f9d97934ccf6517b166a828ce687dfbd34ff3e52f47c6f90275d8694b0eb19f3"

  url "https://github.com/sermelipharo/qBittorrent-Neo/releases/download/v#{version}/qBittorrent-Neo-#{version}-arm64.zip"
  name "qBittorrent Neo"
  desc "Native interface for the qBittorrent BitTorrent client"
  homepage "https://neo.lex.mk/"

  livecheck do
    url "https://github.com/sermelipharo/qBittorrent-Neo"
    strategy :github_latest
  end

  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :golden_gate

  app "qBittorrent Neo.app"

  # Not notarized, so Gatekeeper would refuse the first launch.
  preflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{staged_path}}/qBittorrent Neo.app"],
        must_succeed: false
  end

  uninstall quit: "mk.lex.qbittorrentneo"

  zap trash: [
    "~/Library/Application Support/mk.lex.qbittorrentneo",
    "~/Library/Caches/mk.lex.qbittorrentneo",
    "~/Library/HTTPStorages/mk.lex.qbittorrentneo",
    "~/Library/Preferences/mk.lex.qbittorrentneo.plist",
    "~/Library/Saved Application State/mk.lex.qbittorrentneo.savedState",
  ]

  caveats <<~EOS
    #{token} is not notarized by Apple. This cask removes the quarantine flag
    so that it opens right away, which also skips the Gatekeeper check.
    If macOS still blocks it, run:

      xattr -dr com.apple.quarantine "#{appdir}/qBittorrent Neo.app"
  EOS
end
