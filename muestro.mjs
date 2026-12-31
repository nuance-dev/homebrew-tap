#!/usr/bin/env node
// Writes the Homebrew cask and the Scoop manifest for the newest release of Muestro, with the sums from its own checksums.txt.
import { mkdirSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'
import { fileURLToPath } from 'node:url'

const here = fileURLToPath(new URL('.', import.meta.url)), repo = 'https://github.com/nuance-dev/muestro'
const get = async (url) => { const answer = await fetch(url); if (!answer.ok) throw new Error(`${answer.status} ${url}`); return answer }
const version = process.argv[2] ?? (await get(`${repo}/releases/latest`)).url.split('/tag/v')[1]
if (!/^\d+\.\d+\.\d+$/.test(version ?? '')) throw new Error(`No version: ${version}`)

const base = `${repo}/releases/download/v${version}`
const sums = Object.fromEntries((await (await get(`${base}/checksums.txt`)).text()).trim().split('\n').map((line) => line.trim().split(/\s+\*?/).reverse()))
const sum = (file) => { if (!/^[0-9a-f]{64}$/.test(sums[file] ?? '')) throw new Error(`No checksum for ${file}`); return sums[file] }

mkdirSync(join(here, 'Casks'), { recursive: true })
writeFileSync(join(here, 'Casks', 'muestro.rb'), `cask "muestro" do
  version "${version}"
  sha256 "${sum('Muestro-mac.dmg')}"

  url "${repo}/releases/download/v#{version}/Muestro-mac.dmg"
  name "Muestro"
  desc "Viewer for thousands of file types"
  homepage "${repo}"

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
`)

const windows = (file) => ({ url: `${base}/${file}#/Muestro.exe`, hash: sum(file) })
writeFileSync(join(here, 'bucket', 'muestro.json'), JSON.stringify({
  version, description: 'Opens any file: a viewer for thousands of file types', homepage: repo, license: 'MIT',
  architecture: { '64bit': windows('Muestro-windows-portable.exe'), arm64: windows('Muestro-windows-arm64-portable.exe') },
  bin: 'Muestro.exe', shortcuts: [['Muestro.exe', 'Muestro']],
}, null, 4) + '\n')
