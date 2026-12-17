cask "window-tamer" do
  version "0.1.0"
  sha256 "3b138f8760e8861326628d64e862110d7db9414807c0a842e95cf41f025972ee"

  url "https://github.com/DieikRamos/homebrew-window-tamer/releases/download/v#{version}/Workbench-#{version}.dmg"
  name "Workbench"
  desc "Menu bar window manager with per-display setups and stacked apps"
  homepage "https://github.com/DieikRamos/window-tamer"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Workbench.app"

  zap trash: "~/Library/Application Support/Workbench"
end
