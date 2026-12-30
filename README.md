# homebrew-tap

<picture>
  <source media="(prefers-color-scheme: dark)"
          srcset="https://raw.githubusercontent.com/calvindotsg/.github/main/social-preview/images/dark/homebrew-tap.png">
  <img alt="homebrew-tap — one-line brew install for calvindotsg's macOS CLIs and casks"
       src="https://raw.githubusercontent.com/calvindotsg/.github/main/social-preview/images/homebrew-tap.png">
</picture>

A personal tap that makes mac-upkeep and the third-party CLIs I rely on a one-line install. It also holds one cask.

## Install

```bash
brew tap calvindotsg/tap
brew trust --tap calvindotsg/tap
```

The second command matters on **Homebrew 6.0 and later**, where non-official taps must be
trusted before Homebrew will load them — and `brew tap` does not confer trust.

The fully-qualified install commands in the tables below (`brew install calvindotsg/tap/…`)
work even without it, because naming the tap on the command line counts as explicit consent.
Trust matters for everything else:

- `brew install mac-upkeep` (bare name) → `Error: Refusing to load … from untrusted tap`
- `brew upgrade`, `brew outdated`, `brew livecheck` → **silently skip this tap** with only a
  `Warning: Skipping calvindotsg/tap because it is not trusted`, so packages quietly stop
  updating. This is the failure worth avoiding.

`brew doctor` lists untrusted taps if you are unsure. Installing via a `Brewfile`? Declare it
inline and skip `brew trust` entirely:

```ruby
tap "calvindotsg/tap", trusted: true
```

## Formulae

| Formula | Description | Install |
|---------|-------------|---------|
| [cloudflare-cf](https://blog.cloudflare.com/cf-cli-local-explorer/) (third-party) | Unified CLI for the Cloudflare API (DNS, zones, Workers, R2, KV) | `brew install calvindotsg/tap/cloudflare-cf` |
| [mac-upkeep](https://github.com/calvindotsg/mac-upkeep) | Automated macOS maintenance CLI (TOML-driven, weekly scheduler) | `brew install calvindotsg/tap/mac-upkeep` |
| [opensrc](https://github.com/vercel-labs/opensrc) (third-party) | Fetch source code for packages to give coding agents deeper context | `brew install calvindotsg/tap/opensrc` |
| [pymarkdownlnt](https://github.com/jackdewinter/pymarkdown) (third-party) | GitHub Flavored Markdown compliant Markdown linter | `brew install calvindotsg/tap/pymarkdownlnt` |
| [fitdecode](https://github.com/polyvertex/fitdecode) (third-party) | Decode Garmin FIT files to JSON or text (`fitjson`, `fittxt`) | `brew install calvindotsg/tap/fitdecode` |

## Casks

| Cask | Description | Install |
|------|-------------|---------|
| [Firefoo](https://www.firefoo.com/) | GUI client for Firebase Firestore | `brew install --cask calvindotsg/tap/firefoo` |

## How packages stay current

Every bump lands through a PR. A bump PR merges on its own once `brew test-bot` passes.

- **mac-upkeep.** Each release dispatches a `formula-update` event to this tap, and `update-formula.yml` opens the bump PR.
- **Third-party formulae.** `livecheck.yml` runs daily at 07:00 UTC, checks each upstream for a new version, and opens the bump PR.
- **Firefoo.** The app updates itself once installed. To move the cask's pinned version, run `update-cask.yml` by hand.

## Removed

| Package | Status |
|---------|--------|
| [cc-menubar](https://github.com/calvindotsg/cc-menubar) | Deprecated 2026-08-16 (repository archived) and removed from this tap on 2026-10-13, ahead of the planned 2027-08-16, because Calvin no longer uses it. Still installable from [PyPI](https://pypi.org/project/cc-menubar/) (`uv tool install cc-menubar`). |
| Littlebird (cask) | Removed 2026-10-13: Calvin no longer uses it. |
| [grok-bot-cli](https://github.com/ScriptedAlchemy/grok-bot-cli) (third-party) | Removed 2026-10-14: Calvin retired the Grok Bot app it drives. Upstream still publishes it to [npm](https://www.npmjs.com/package/grok-bot-cli). |
