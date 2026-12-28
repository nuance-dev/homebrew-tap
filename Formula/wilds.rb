class Wilds < Formula
  desc "See and manage every AI agent you run, in one living world"
  homepage "https://github.com/nuance-dev/wilds"
  version "0.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/nuance-dev/wilds/releases/download/v0.1.0/wilds-mac-arm64.tar.gz", using: :nounzip
      sha256 "94cb329d32e66a1b75612a147fa2dcf5ff82d09d255af82d126d6f6cafc18be8"
    end
    on_intel do
      url "https://github.com/nuance-dev/wilds/releases/download/v0.1.0/wilds-mac-x64.tar.gz", using: :nounzip
      sha256 "b28b8cd258dbe14b377386e80377c9364bbe1a5fdad445fd22365bf032637ad9"
    end
  end
  on_linux do
    on_arm do
      url "https://github.com/nuance-dev/wilds/releases/download/v0.1.0/wilds-linux-arm64.tar.gz", using: :nounzip
      sha256 "32a47237a8d9945dd07162c4580c33cfbd20d9b5a384ee0557ead163675b62a5"
    end
    on_intel do
      url "https://github.com/nuance-dev/wilds/releases/download/v0.1.0/wilds-linux-x64.tar.gz", using: :nounzip
      sha256 "69fd318b6ab256140ca970cb3d430672dec17c59c42c6e9de65b38d8feee7363"
    end
  end

  # Wilds lives in ~/.wilds, however it was installed, so the apps it is connected to always find it.
  def install
    file = Dir["wilds-*.tar.gz"].first
    libexec.install file
    (libexec/"#{file}.sha256").write "#{Digest::SHA256.file(libexec/file).hexdigest}  #{file}\n"
    system "tar", "-xzf", libexec/file, "--strip-components", "1", "wilds/LICENSE"
    (bin/"wilds").write <<~SH
      #!/bin/sh
      # Puts this version into ~/.wilds the first time and after an upgrade, then hands over to it.
      home="${WILDS_HOME:-$HOME/.wilds}"
      if [ ! -x "$home/app/wilds" ]; then
        if [ "${1:-}" = uninstall ]; then echo "Wilds is not installed."; exit 0; fi
        new=yes
      else
        has="$("$home/app/wilds" --version)"
        [ "$has" != "#{version}" ] && [ "$(printf '%s\\n%s\\n' "$has" "#{version}" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$has" ] && new=yes
      fi
      if [ "${new:-}" = yes ] && [ "${1:-}" != uninstall ]; then
        WILDS_FROM="#{libexec}" sh "#{libexec}/install.sh" --no-open || exit 1
      fi
      exec "$home/app/wilds" "$@"
    SH
    resource("installer").stage { libexec.install "install.sh" }
  end

  def caveats
    <<~TEXT
      Open it with: wilds
      Before you remove it: wilds uninstall
    TEXT
  end

  test do
    assert_match version.to_s, shell_output("WILDS_HOME=#{testpath}/.wilds #{bin}/wilds --version")
  end

  resource "installer" do
    url "https://raw.githubusercontent.com/nuance-dev/wilds/v0.1.0/install.sh"
    sha256 "e701fb2580910d754298a6dd5ac516b2e2a9b20ddcce94fb82c1e76d4917e20c"
  end
end
