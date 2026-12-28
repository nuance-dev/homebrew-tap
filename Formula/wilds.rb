class Wilds < Formula
  desc "See and manage every AI agent you run, in one living world"
  homepage "https://github.com/nuance-dev/wilds"
  url "https://raw.githubusercontent.com/nuance-dev/wilds/v0.1.1/install.sh"
  version "0.1.1"
  sha256 "e701fb2580910d754298a6dd5ac516b2e2a9b20ddcce94fb82c1e76d4917e20c"
  license "MIT"

  bottle do
    root_url "https://raw.githubusercontent.com/nuance-dev/homebrew-tap/main/bottles"
    sha256 cellar: :any_skip_relocation, all: "72711cdb32aab59cf28cb4a991b40ffaa98daf165e0908b915556ca43178827f"
  end

  # Wilds lives in ~/.wilds, however it was installed, so the apps it is connected to always find it.
  def install
    libexec.install "install.sh"
    (bin/"wilds").write <<~'SH'
      #!/bin/sh
      # Puts Wilds 0.1.1 into ~/.wilds the first time and after an upgrade, then hands over to it.
      set -eu
      app="${WILDS_HOME:-$HOME/.wilds}/app"
      has=""
      if [ -x "$app/wilds" ]; then has="$("$app/wilds" --version)"; fi
      if [ "${1:-}" = uninstall ] && [ -z "$has" ]; then echo "Wilds is not installed."; exit 0; fi

      older() { [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$1" ]; }
      if [ "${1:-}" != uninstall ] && { [ -z "$has" ] || older "$has" 0.1.1; }; then
        case "$(uname -s)" in Darwin) chip=mac ;; *) chip=linux ;; esac
        case "$(uname -m)" in arm64 | aarch64) chip=$chip-arm64 ;; *) chip=$chip-x64 ;; esac
        if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then chip=mac-arm64; fi
        case $chip in
          mac-arm64) sum=e52319c63f80931cc901ca9bf9ecf3c10036105e119681b8af69719efc9cb1eb ;;
          mac-x64) sum=5bd5fbce9c6a18ae3d0ff938da2599930da56a3f96d4adf45ee9a27d2c4832bd ;;
          linux-arm64) sum=0725388eb8607e389fb9bd8297cae3dbc6f6d84e60c6e8ac11fdb61b30dc7f96 ;;
          linux-x64) sum=b4742840f6f3c2173002dfd2490317b34ee93c25b8fdd3165afd58dde7b1763a ;;
        esac
        file="wilds-$chip.tar.gz"
        work="$(mktemp -d)"
        trap 'rm -rf "$work"' EXIT
        curl -fL --retry 3 --progress-bar -o "$work/$file" "https://github.com/nuance-dev/wilds/releases/download/v0.1.1/$file"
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
