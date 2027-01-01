cask "muestro" do
  version "1.5.0"
  sha256 "af391e5433e83fd09362381da014a4036c7af0ffb89c4932b7258c0ee76fc2e5"

  url "https://github.com/nuance-dev/muestro/releases/download/v#{version}/Muestro-mac.dmg"
  name "Muestro"
  desc "Viewer for thousands of file types"
  homepage "https://github.com/nuance-dev/muestro"

  livecheck do
    url :url
    strategy :github_latest
  end

  auto_updates true
  depends_on macos: :ventura

  app "Muestro.app"

  zap trash: [
    "~/Library/Application Support/dev.nuance.muestro",
    "~/Library/Caches/dev.nuance.muestro",
    "~/Library/Preferences/dev.nuance.muestro.plist",
    "~/Library/Saved Application State/dev.nuance.muestro.savedState",
    "~/Library/WebKit/dev.nuance.muestro",
  ]
end
