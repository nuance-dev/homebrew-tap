cask "muestro" do
  version "1.1.0"
  sha256 "5a4ec6b784444a4ea3481199f4c01009f28d01810b66dce477dc7853f73a0f1c"

  url "https://github.com/nuance-dev/muestro/releases/download/v#{version}/Muestro-mac.dmg"
  name "Muestro"
  desc "Viewer for thousands of file types"
  homepage "https://github.com/nuance-dev/muestro"

  livecheck do
    url :url
    strategy :github_latest
  end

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
