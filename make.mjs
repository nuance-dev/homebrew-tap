#!/usr/bin/env node
// Writes the Homebrew formula, its bottle and the Scoop manifest for the newest release of Wilds.
// The bottle is only a small script, the same for every system. It gets the program for this computer the first
// time, and checks it against the sums below. So Homebrew has nothing to build, and needs no developer tools.
import { execFileSync } from 'node:child_process'
import { createHash } from 'node:crypto'
import { chmodSync, cpSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = fileURLToPath(new URL('.', import.meta.url))
const repo = 'https://github.com/nuance-dev/wilds'
const get = async (url) => {
  const answer = await fetch(url)
  if (!answer.ok) throw new Error(`${answer.status} ${url}`)
  return answer.text()
}
const hash = (what) => createHash('sha256').update(what).digest('hex')
const version = process.argv[2] ?? (await fetch(`${repo}/releases/latest`)).url.split('/tag/v')[1]
if (!/^\d+\.\d+\.\d+$/.test(version ?? '')) throw new Error(`No version: ${version}`)
if (!process.argv.includes('--again') && readFileSync(join(here, 'Formula', 'wilds.rb'), { encoding: 'utf8', flag: 'a+' }).includes(`/v${version}/`)) process.exit(0)

const base = `${repo}/releases/download/v${version}`
const raw = `https://raw.githubusercontent.com/nuance-dev/wilds/v${version}`
const sum = async (file) => {
  const [value] = (await get(`${base}/${file}.sha256`)).trim().split(/\s+/)
  if (!/^[0-9a-f]{64}$/i.test(value)) throw new Error(`No checksum for ${file}`)
  return value.toLowerCase()
}
const script = await get(`${raw}/install.sh`)
const chips = ['mac-arm64', 'mac-x64', 'linux-arm64', 'linux-x64']
const sums = await Promise.all(chips.map((chip) => sum(`wilds-${chip}.tar.gz`)))

const launcher = `#!/bin/sh
# Puts Wilds ${version} into ~/.wilds the first time and after an upgrade, then hands over to it.
set -eu
app="\${WILDS_HOME:-$HOME/.wilds}/app"
has=""
if [ -x "$app/wilds" ]; then has="$("$app/wilds" --version)"; fi
if [ "\${1:-}" = uninstall ] && [ -z "$has" ]; then echo "Wilds is not installed."; exit 0; fi

older() { [ "$1" != "$2" ] && [ "$(printf '%s\\n%s\\n' "$1" "$2" | sort -t. -k1,1n -k2,2n -k3,3n | head -n 1)" = "$1" ]; }
if [ "\${1:-}" != uninstall ] && { [ -z "$has" ] || older "$has" ${version}; }; then
  case "$(uname -s)" in Darwin) chip=mac ;; *) chip=linux ;; esac
  case "$(uname -m)" in arm64 | aarch64) chip=$chip-arm64 ;; *) chip=$chip-x64 ;; esac
  if [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then chip=mac-arm64; fi
  case $chip in
${chips.map((chip, i) => `    ${chip}) sum=${sums[i]} ;;`).join('\n')}
  esac
  file="wilds-$chip.tar.gz"
  work="$(mktemp -d)"
  trap 'rm -rf "$work"' EXIT
  curl -fL --retry 3 --progress-bar -o "$work/$file" "${base}/$file"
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
`

const formula = (bottle = '') => `class Wilds < Formula
  desc "See and manage every AI agent you run, in one living world"
  homepage "${repo}"
  url "${raw}/install.sh"
  version "${version}"
  sha256 "${hash(script)}"
  license "MIT"
${bottle}
  # Wilds lives in ~/.wilds, however it was installed, so the apps it is connected to always find it.
  def install
    libexec.install "install.sh"
    (bin/"wilds").write <<~'SH'
${launcher.trimEnd().split('\n').map((line) => (line ? `      ${line}` : '')).join('\n')}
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
`

// The bottle holds just what \`install\` above would make.
const work = mkdtempSync(join(tmpdir(), 'bottle-')), keg = join(work, 'wilds', version)
for (const dir of ['bin', 'libexec', '.brew']) mkdirSync(join(keg, dir), { recursive: true })
writeFileSync(join(keg, 'bin', 'wilds'), launcher)
writeFileSync(join(keg, 'libexec', 'install.sh'), script)
writeFileSync(join(keg, '.brew', 'wilds.rb'), formula())
chmodSync(join(keg, 'bin', 'wilds'), 0o755)
for (const file of ['libexec/install.sh', '.brew/wilds.rb']) chmodSync(join(keg, file), 0o644)
const name = `wilds-${version}.all.bottle.tar.gz`, bottles = join(here, 'bottles')
execFileSync('sh', ['-c', `tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - wilds | gzip -n > "${name}"`], { cwd: work })
mkdirSync(bottles, { recursive: true })
cpSync(join(work, name), join(bottles, name))
rmSync(work, { recursive: true })

mkdirSync(join(here, 'Formula'), { recursive: true })
writeFileSync(join(here, 'Formula', 'wilds.rb'), formula(`
  bottle do
    root_url "https://raw.githubusercontent.com/nuance-dev/homebrew-tap/main/bottles"
    sha256 cellar: :any_skip_relocation, all: "${hash(readFileSync(join(bottles, name)))}"
  end
`))

// Scoop runs the same installer on the file it has already checked.
mkdirSync(join(here, 'bucket'), { recursive: true })
writeFileSync(join(here, 'bucket', 'wilds.json'), JSON.stringify({
  version, description: 'See and manage every AI agent you run, in one living world', homepage: repo, license: 'MIT',
  architecture: { '64bit': {
    url: [`${base}/wilds-windows-x64.zip#/wilds-windows-x64.zip_`, `${raw}/install.ps1`],
    hash: [await sum('wilds-windows-x64.zip'), hash(await get(`${raw}/install.ps1`))],
  } },
  installer: { script: [
    "Rename-Item \"$dir\\wilds-windows-x64.zip_\" 'wilds-windows-x64.zip'",
    "Set-Content \"$dir\\wilds-windows-x64.zip.sha256\" \"$((Get-FileHash \"$dir\\wilds-windows-x64.zip\").Hash.ToLower())  wilds-windows-x64.zip\"",
    '$env:WILDS_FROM = $dir; $env:WILDS_NO_OPEN = 1',
    "try { & \"$dir\\install.ps1\" } finally { Remove-Item Env:WILDS_FROM, Env:WILDS_NO_OPEN }",
    "Set-Content \"$dir\\wilds.cmd\" '@\"%USERPROFILE%\\.wilds\\bin\\wilds.cmd\" %*'",
  ] },
  uninstaller: { script: "if ($cmd -eq 'uninstall') { & \"$HOME\\.wilds\\bin\\wilds.cmd\" uninstall }" },
  bin: 'wilds.cmd',
}, null, 4) + '\n')
console.log(`Wilds ${version}`)
