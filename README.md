# Homebrew tap

Mac apps by [sermelipharo](https://github.com/sermelipharo). All of them need Apple silicon.

| App | Install | macOS |
| --- | --- | --- |
| [qBittorrent Neo](https://neo.lex.mk): qBittorrent with a native Mac interface | `brew install --cask sermelipharo/tap/qbittorrent-neo` | 27+ |
| [qBit NeoRS](https://neors.lex.mk): a native BitTorrent client with a Rust core | `brew install --cask sermelipharo/tap/qbit-neors` | 27+ |
| [Tinycast Space Edition](https://github.com/sermelipharo/tinycast-space): an unofficial fork of [Tinycast](https://github.com/abue-ammar/tinycast) | `brew install --cask sermelipharo/tap/tinycast-space` | 26+ |

The apps are not notarized by Apple, and macOS blocks such apps on first launch. These
casks remove the quarantine flag during installation, so the apps open right away and
Gatekeeper does not check them. If you would rather allow an app yourself, download it from
its Releases page instead. Homebrew verifies the checksum of every download.

The apps update themselves. Casks here follow the latest stable releases, checked every hour.

Tinycast Space Edition replaces the original Tinycast. If you installed the original with
Homebrew, run `brew uninstall --cask tinycast` first; your settings stay.
