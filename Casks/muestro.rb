cask "muestro" do
  version "1.4.1"
  sha256 "4763055ea36ddec479e6dadcc70e5d07b4a0a0763d9aa31be67483a81f9d7f14"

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
