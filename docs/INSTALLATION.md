# RemoPilot installation

## Availability

Version `1.4.12` provides signed, notarized macOS DMGs for Apple Silicon and Intel Macs. Other platforms are not part of this release.

| Package | Machine |
|---|---|
| `remopilot-1.4.12-darwin-arm64.dmg` | Apple Silicon Mac |
| `remopilot-1.4.12-darwin-x64.dmg` | Intel Mac |

The Apple Silicon app was installed and launched locally. Installation and operation on a physical Intel Mac have not been verified. Native app control requires macOS 14 or later, a usable desktop session and the system permissions you choose to grant.

## Install with Homebrew

```sh
brew tap --custom-remote remopilot/remopilot https://github.com/remopilot/remopilot.git
brew install remopilot/remopilot/remopilot
remopilot homebrew --action install
remopilot setup
```

The explicit `--custom-remote` form selects this repository. `brew install` only places the verified package in Cellar and provides a launcher. Activation verifies the candidate again, retains the package outside Cellar and uses the normal RemoPilot installer. Activation does not log in, pair the machine, register a service or grant permissions by itself.

If Homebrew is not installed, follow its [official installation guide](https://docs.brew.sh/Installation).

## Install from a DMG

Download the matching DMG and `SHA256SUMS` from the [1.4.12 release](https://github.com/remopilot/remopilot/releases/tag/v1.4.12). Verify its checksum, open the image and drag RemoPilot to Applications. Launch the app and follow its setup instructions. Use the Intel image on an Intel Mac.

### Bootstrap script

For the command-line installation path, the bootstrap script detects the Mac architecture, downloads the matching compatibility archive and `SHA256SUMS`, verifies the checksum and runs the archive installer. Review it before running:

```sh
curl -fsSL https://raw.githubusercontent.com/remopilot/remopilot/main/install.sh -o install.sh
less install.sh
sh install.sh
```

Use `sh install.sh --dry-run` to verify the archive without installing it.

## Pairing and permissions

When `setup` displays a machine code, open the pairing page yourself in a browser, sign in, enter that code on the computer and review the requested directories and capabilities. Do not send a pairing code to an assistant.

Grant only what you intend to use:

- Accessibility supports native app structure and input.
- Screen Recording is needed for app images and the separately enabled read-only desktop view.
- Project directory authorization is separate from terminal access. A readable terminal does not prove the background service can read the same directory.

The signed `RemoPilot.app` provides permission status and authorization entry points. Signing continuity cannot guarantee that macOS never asks again after an OS or permission change.

## Plugins and projects

The machine runtime, cloud service and Claude or Codex plugin are separate deliveries. The `1.4.0` plugin bundles use a new MCP tool contract; install them only after the matching cloud tool catalog has been deployed and validated. The public installation may still offer an older plugin. After a compatible plugin update, reconnect it in the host and start a new conversation so the current Skills and tools load. Keep original binding and request identifiers for unfinished work and recover the original request without replaying it.

In a conversation, select a paired computer and an authorized project, then follow that project's own dependency installation and build instructions. Installing RemoPilot or its plugin does not install the project's dependencies.

The computer owner can explicitly add supported local Skills and external MCP servers through the machine client. Reading their catalog does not start an MCP server or install dependencies. Some host-specific configuration or authorization schemes are unsupported, and external tools remain accessible through RemoPilot's operations rather than becoming native host tools automatically.

## Upgrade

```sh
brew update
brew upgrade remopilot/remopilot/remopilot
remopilot homebrew --action install
remopilot version
remopilot status
```

macOS managed services use a direct update. The running service is stopped and replaced without waiting for old tasks to become idle. Tasks and gateway sessions that are running during the switch are interrupted; the update receipt reports the interrupted count and App entity count when readable (`null` means the value could not be read, not zero). Existing request IDs, receipts and configuration remain available for recovery where the installed version supports it.

If activation refuses because work is active, an execution is uncertain or a handshake is incomplete, keep the original request IDs and follow the returned guidance. Do not terminate tasks, delete locks or replay an uncertain execution to force an upgrade.

For an existing custom installation, keep the same output prefix and configuration path:

```sh
export REMOPILOT_HOMEBREW_PREFIX=/absolute/installation
remopilot homebrew --action install --config /absolute/work/.remopilot/agent/config.json
```

`brew cleanup` or `brew uninstall` removes only the Cellar package and launcher. Managed programs, generations and machine data remain outside Cellar. Use RemoPilot's service commands rather than `brew services`.

## Downloads and integrity

The versioned `v1.4.12` release contains the two macOS DMGs, compatibility archives and `SHA256SUMS`. Verify the matching file, for example:

```sh
grep '  remopilot-1.4.12-darwin-arm64.dmg$' SHA256SUMS | shasum -a 256 -c -
```

Published version archives are not replaced. If a package is wrong, a new version is prepared with new checksums. The release feed, the cloud service, the machine agent and the home plugin are separate release surfaces; publishing this repository does not update an installed service.
