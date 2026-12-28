class Wilds < Formula
  desc "See and manage every AI agent you run, in one living world"
  homepage "https://github.com/nuance-dev/wilds"
  url "https://raw.githubusercontent.com/nuance-dev/wilds/v0.1.0/install.sh"
  version "0.1.0"
  sha256 "e701fb2580910d754298a6dd5ac516b2e2a9b20ddcce94fb82c1e76d4917e20c"
  license "MIT"

  bottle do
    root_url "https://raw.githubusercontent.com/nuance-dev/homebrew-tap/main/bottles"
    sha256 cellar: :any_skip_relocation, all: "86dfaec2ebb42f2f6443b3364934f336f38b2f8bcc66b8776e3f0f8c7c21092e"
  end

  # Wilds lives in ~/.wilds, however it was installed, so the apps it is connected to always find it.
  def install
    libexec.install "install.sh"
    (bin/"wilds").write <<~'SH'
      #!/bin/sh
      # Puts Wilds 0.1.0 into ~/.wilds the first time and after an upgrade, then hands over to it.
      set -eu
      app="${WILDS_HOME:-$HOME/.wilds}/app"
      has=""
      if [ -x "$app/wilds" ]; then has="$("$app/wilds" --version)"; fi
      if [ "${1:-}" = uninstall ] && [ -z "$has" ]; then echo "Wilds is not installed."; exit 0; fi

      older() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$1" ]; }
      if [ "${1:-}" != uninstall ] && { [ -z "$has" ] || older "$has" 0.1.0; }; then
        case "$(uname -s)" in Darwin) chip=mac ;; *) chip=linux ;; esac
        case "$(uname -m)" in arm64 | aarch64) chip=$chip-arm64 ;; *) chip=$chip-x64 ;; esac
        if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then chip=mac-arm64; fi
        case $chip in
          mac-arm64) sum=94cb329d32e66a1b75612a147fa2dcf5ff82d09d255af82d126d6f6cafc18be8 ;;
          mac-x64) sum=b28b8cd258dbe14b377386e80377c9364bbe1a5fdad445fd22365bf032637ad9 ;;
          linux-arm64) sum=32a47237a8d9945dd07162c4580c33cfbd20d9b5a384ee0557ead163675b62a5 ;;
          linux-x64) sum=69fd318b6ab256140ca970cb3d430672dec17c59c42c6e9de65b38d8feee7363 ;;
        esac
        file="wilds-$chip.tar.gz"
        work="$(mktemp -d)"
        trap 'rm -rf "$work"' EXIT
        curl -fL --retry 3 --progress-bar -o "$work/$file" "https://github.com/nuance-dev/wilds/releases/download/v0.1.0/$file"
        echo "$sum  $file" > "$work/$file.sha256"
        me="$0"
        while [ -L "$me" ]; do
          to="$(readlink "$me")"
          case "$to" in /*) me="$to" ;; *) me="$(dirname "$me")/$to" ;; esac
        done
        WILDS_FROM="$work" sh "$(dirname "$me")/../libexec/install.sh" --no-open
        rm -rf "$work"
      fi
      exec "$app/wilds" "$@"
    SH
  end

  def caveats
    <<~TEXT
      Open it with: wilds
      Before you remove it: wilds uninstall
    TEXT
  end

  test do
    assert_match "not installed", shell_output("WILDS_HOME=#{testpath}/.wilds #{bin}/wilds uninstall")
  end
end
