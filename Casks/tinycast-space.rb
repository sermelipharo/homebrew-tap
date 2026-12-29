cask "tinycast-space" do
  version "0.22.1"
  sha256 "e667d04700cb0e178e3dbbf1bd5b718efc2293303b0638fecb866c8236e5398f"

  url "https://github.com/sermelipharo/tinycast-space/releases/download/v#{version}/Tinycast-#{version}.zip"
  name "Tinycast Space Edition"
  desc "Unofficial Tinycast fork with alias jumps, themes and Raycast extensions"
  homepage "https://github.com/sermelipharo/tinycast-space"

  livecheck do
    url :homepage
    strategy :github_latest
  end

  auto_updates true
  conflicts_with cask: [
    "tinycast",
    "tinycast-universal",
    "tinycast@beta",
  ]
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Tinycast.app"

  # Not notarized, so Gatekeeper would refuse the first launch.
  preflight_steps do
    run "/usr/bin/xattr",
        args:         ["-dr", "com.apple.quarantine", "{{staged_path}}/Tinycast.app"],
        must_succeed: false
  end

  uninstall quit: "com.tinycast.app"

  zap trash: [
    "~/.config/com.tinycast.app",
    "~/Library/Application Support/com.tinycast.app",
    "~/Library/Caches/com.tinycast.app",
    "~/Library/HTTPStorages/com.tinycast.app",
    "~/Library/HTTPStorages/com.tinycast.app.binarycookies",
    "~/Library/Preferences/com.tinycast.app.plist",
    "~/Library/Saved Application State/com.tinycast.app.savedState",
  ]

  caveats <<~EOS
    #{token} is not notarized by Apple. This cask removes the quarantine flag
    so that it opens right away, which also skips the Gatekeeper check.
    If macOS still blocks it, run:

      xattr -dr com.apple.quarantine "#{appdir}/Tinycast.app"
  EOS
end
