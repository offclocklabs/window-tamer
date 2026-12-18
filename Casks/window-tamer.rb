cask "window-tamer" do
  version "0.2.0"
  sha256 "80b4d8aae2b761bdac618ebaf9a8870d27ffcc90ddafadb720558067bde0cfcc"

  url "https://github.com/offclocklabs/homebrew-window-tamer/releases/download/v#{version}/WindowTamer-#{version}.dmg"
  name "Window Tamer"
  desc "Menu bar window manager with per-display setups and stacked apps"
  homepage "https://github.com/offclocklabs/window-tamer"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Window Tamer.app"

  zap trash: "~/Library/Application Support/Window Tamer"
end
