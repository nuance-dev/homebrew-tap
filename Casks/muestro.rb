cask "muestro" do
  version "1.4.2"
  sha256 "c77dc7a2a0771f240dceb5196bde765f508fffdb6c4a9cdacf268ff7d9ec5e03"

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
