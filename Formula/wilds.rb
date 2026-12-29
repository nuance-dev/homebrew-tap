class Wilds < Formula
  desc "See and manage every AI agent you run, in one living world"
  homepage "https://github.com/nuance-dev/wilds"
  url "https://raw.githubusercontent.com/nuance-dev/wilds/v0.1.2/install.sh"
  version "0.1.2"
  sha256 "e701fb2580910d754298a6dd5ac516b2e2a9b20ddcce94fb82c1e76d4917e20c"
  license "MIT"

  bottle do
    root_url "https://raw.githubusercontent.com/nuance-dev/homebrew-tap/main/bottles"
    sha256 cellar: :any_skip_relocation, all: "b46d38f5f5776814925386cadbb742f6910039a57ff8d0f393572fedb1f9804c"
  end

  # Wilds lives in ~/.wilds, however it was installed, so the apps it is connected to always find it.
  def install
    libexec.install "install.sh"
    (bin/"wilds").write <<~'SH'
      #!/bin/sh
      # Puts Wilds 0.1.2 into ~/.wilds the first time and after an upgrade, then hands over to it.
      set -eu
      app="${WILDS_HOME:-$HOME/.wilds}/app"
      has=""
      if [ -x "$app/wilds" ]; then has="$("$app/wilds" --version)"; fi
      if [ "${1:-}" = uninstall ] && [ -z "$has" ]; then echo "Wilds is not installed."; exit 0; fi

      older() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$1" ]; }
      if [ "${1:-}" != uninstall ] && { [ -z "$has" ] || older "$has" 0.1.2; }; then
        case "$(uname -s)" in Darwin) chip=mac ;; *) chip=linux ;; esac
        case "$(uname -m)" in arm64 | aarch64) chip=$chip-arm64 ;; *) chip=$chip-x64 ;; esac
        if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then chip=mac-arm64; fi
        case $chip in
          mac-arm64) sum=d6698b3dd63f55850b36a423e95573f52e85541503d1c81d3c630e15466947fd ;;
          mac-x64) sum=97c2a00856b1f71867d7f93fbabc080c78f9e4630e5039b5df0418286d382bfc ;;
          linux-arm64) sum=00e68da60dd34bc56e52b4e97d81ab74059fb5df0fc71d52891d226c2a6ef9c4 ;;
          linux-x64) sum=7a61fabef77394fff0d89df1ad682dc99b7cb00dccc9cc3bb40523d806cd0a0d ;;
        esac
        file="wilds-$chip.tar.gz"
        work="$(mktemp -d)"
        trap 'rm -rf "$work"' EXIT
        curl -fL --retry 3 --progress-bar -o "$work/$file" "https://github.com/nuance-dev/wilds/releases/download/v0.1.2/$file"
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
