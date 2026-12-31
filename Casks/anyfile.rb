cask "anyfile" do
  version "1.0.3"
  sha256 "f91b880c9003cc10a9d079960ff1135edbb8b2fbe5ce2432b60444c349807067"

  url "https://github.com/nuance-dev/anyfile/releases/download/v#{version}/Anyfile-mac.dmg"
  name "Anyfile"
  desc "Viewer for thousands of file types"
  homepage "https://github.com/nuance-dev/anyfile"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on macos: :ventura

  app "Anyfile.app"

  zap trash: [
    "~/Library/Application Support/dev.nuance.anyfile",
    "~/Library/Caches/dev.nuance.anyfile",
    "~/Library/Preferences/dev.nuance.anyfile.plist",
    "~/Library/Saved Application State/dev.nuance.anyfile.savedState",
    "~/Library/WebKit/dev.nuance.anyfile",
  ]
end
