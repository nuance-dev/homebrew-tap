#!/usr/bin/env node
// Writes the Homebrew cask and the Scoop manifest for the newest release of Anyfile, with the sums from its own checksums.txt.
import { mkdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = fileURLToPath(new URL('.', import.meta.url)), repo = 'https://github.com/nuance-dev/anyfile'
const get = async (url) => { const answer = await fetch(url); if (!answer.ok) throw new Error(`${answer.status} ${url}`); return answer }
const version = process.argv[2] ?? (await get(`${repo}/releases/latest`)).url.split('/tag/v')[1]
if (!/^\d+\.\d+\.\d+$/.test(version ?? '')) throw new Error(`No version: ${version}`)

const base = `${repo}/releases/download/v${version}`
const sums = Object.fromEntries((await (await get(`${base}/checksums.txt`)).text()).trim().split('\n').map((line) => line.trim().split(/\s+\*?/).reverse()))
const sum = (file) => { if (!/^[0-9a-f]{64}$/.test(sums[file] ?? '')) throw new Error(`No checksum for ${file}`); return sums[file] }

mkdirSync(join(here, 'Casks'), { recursive: true })
writeFileSync(join(here, 'Casks', 'anyfile.rb'), `cask "anyfile" do
  version "${version}"
  sha256 "${sum('Anyfile-mac.dmg')}"

  url "${repo}/releases/download/v#{version}/Anyfile-mac.dmg"
  name "Anyfile"
  desc "Viewer for thousands of file types"
  homepage "${repo}"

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
`)

const windows = (file) => ({ url: `${base}/${file}#/Anyfile.exe`, hash: sum(file) })
writeFileSync(join(here, 'bucket', 'anyfile.json'), JSON.stringify({
  version, description: 'Opens any file: a viewer for thousands of file types', homepage: repo, license: 'MIT',
  architecture: { '64bit': windows('Anyfile-windows-portable.exe'), arm64: windows('Anyfile-windows-arm64-portable.exe') },
  bin: 'Anyfile.exe', shortcuts: [['Anyfile.exe', 'Anyfile']],
}, null, 4) + '\n')
