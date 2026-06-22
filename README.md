# ⚡ Claude Usage Menu Bar

**Track your Claude AI and Claude Code usage right from the macOS menu bar. Always visible, never in the way.**

`claude-usage-menubar` is a lightweight macOS menu bar app that shows your live Claude usage at a glance: your 5-hour session limit and your weekly budget, color-coded so you always know how much headroom is left. It is powered by [SwiftBar](https://swiftbar.app), so there is no separate app to babysit, and no more switching to the terminal to run `/usage`.

```
+-------------------------------------------+
|  ⚡ 61%                                    |   menu bar
+-------------------------------------------+
          ▼ click to expand
  +----------------------------+
  |  5-Hour Session            |
  |  61% used                  |
  |  Resets in 1h 47m          |
  +----------------------------+
  |  Weekly Budget             |
  |  30% used                  |
  |  Target: 4.2%/session      |
  |  6h 23m left               |
  +----------------------------+
  |  Refresh                   |
  +----------------------------+
```

The `⚡` icon is color-coded so your Claude usage is readable at a glance:

| Color     | Meaning                          |
|-----------|----------------------------------|
| 🟢 Green  | Below 60%, plenty of headroom    |
| 🟠 Orange | 60 to 79%, getting close         |
| 🔴 Red    | 80% or more, nearly capped       |

## Features

- **Live Claude usage in the menu bar.** Your 5-hour session utilization, updated automatically.
- **Weekly budget tracking.** See how much of your weekly Claude limit you have used and how much time is left.
- **Color-coded rate-limit warnings.** Green, orange, and red thresholds so you never get surprised by a cap.
- **Works with Claude AI and Claude Code.** Reads your existing login, nothing new to configure.
- **Zero-friction auth.** Your OAuth token is read securely from the macOS Keychain. No API keys to paste.
- **Tiny and native.** A single SwiftBar plugin with a local cache. No background daemons, no Electron.

## Requirements

- macOS 11 (Big Sur) or newer
- [Homebrew](https://brew.sh)
- A logged-in Claude account (Claude AI or Claude Code)
- `jq`, installed automatically by `install.sh`

No other dependencies. Everything else is bundled in this repo.

## Quick install

```bash
git clone https://github.com/EthanMcDonnell/claude-usage-menubar
cd claude-usage-menubar
./install.sh
```

Then **launch SwiftBar** from your Applications folder. The icon will appear in your menu bar within a few seconds.

`install.sh` is idempotent, so it is safe to run again at any time. It will:

1. Install SwiftBar via Homebrew (if it is not already installed)
2. Create `~/Documents/SwiftBar/` as the SwiftBar plugin folder
3. Point SwiftBar at that folder (via `defaults write`, before first launch)
4. Symlink the plugin into the plugin folder
5. Install `jq` if it is missing

## Step-by-step setup

If you would rather set things up manually, or the one-line installer fails partway through, follow these steps in order. Each step is independent and safe to re-run.

1. **Confirm prerequisites.** Verify macOS is version 11 or newer and that Homebrew is installed:

   ```bash
   sw_vers -productVersion
   brew --version
   ```

   If Homebrew is missing, install it first from [brew.sh](https://brew.sh), then continue.

2. **Clone the repository and enter it.**

   ```bash
   git clone https://github.com/EthanMcDonnell/claude-usage-menubar
   cd claude-usage-menubar
   ```

3. **Install SwiftBar**, the menu bar host that runs the plugin:

   ```bash
   brew install --cask swiftbar
   ```

4. **Install `jq`**, used to parse the Claude usage API response:

   ```bash
   brew install jq
   ```

5. **Create the SwiftBar plugin folder:**

   ```bash
   mkdir -p ~/Documents/SwiftBar
   ```

6. **Tell SwiftBar to use that folder.** Set this before launching SwiftBar for the first time:

   ```bash
   defaults write com.ameba.SwiftBar PluginDirectory ~/Documents/SwiftBar
   ```

7. **Symlink the plugin into the plugin folder** and make sure it is executable:

   ```bash
   ln -sf "$(pwd)/plugins/claude-mac-bar.5m.sh" ~/Documents/SwiftBar/claude-mac-bar.5m.sh
   chmod +x plugins/claude-mac-bar.5m.sh fetch-usage.sh
   ```

8. **Launch SwiftBar** from your Applications folder (or run `open -a SwiftBar`). Grant it permission to run if macOS prompts you.

9. **Verify it is working.** Within a few seconds the icon should appear in the menu bar showing a percentage. Click it to expand the session and weekly breakdown. If you see a question mark instead of a percentage, click it; the dropdown shows the underlying error (most often you simply need to log into Claude).

## How it works

`plugins/claude-mac-bar.5m.sh` is a SwiftBar plugin. SwiftBar runs it every 5 minutes and renders its stdout as a menu bar item. The plugin calls the Anthropic usage API (with a 3-minute local cache to stay well within rate limits) and displays your 5-hour session and weekly utilization. Your OAuth token is read from the macOS Keychain automatically, so there are no API keys to manage.

## File layout

```
claude-usage-menubar/
- fetch-usage.sh              Anthropic usage API fetcher and cache logic
- plugins/
  - claude-mac-bar.5m.sh      SwiftBar plugin (symlinked into ~/Documents/SwiftBar)
- install.sh                  one-line installer
- README.md
```

## Customization

Edit the color thresholds in the `usage_color` function in `plugins/claude-mac-bar.5m.sh`. They apply to both the session and weekly rows:

```bash
usage_color() {
    local pct=$1
    if   [[ $pct -ge 80 ]]; then echo "#FF5555"   # red
    elif [[ $pct -ge 60 ]]; then echo "#FF9500"   # orange
    else echo "#30D158"                            # green
    fi
}
```

To change how often your Claude usage refreshes, rename the plugin file. SwiftBar reads the interval from the filename:

| Filename                  | Interval   |
|---------------------------|------------|
| `claude-mac-bar.1m.sh`    | 1 minute   |
| `claude-mac-bar.5m.sh`    | 5 minutes  |
| `claude-mac-bar.30m.sh`   | 30 minutes |

Remember to update the symlink in `~/Documents/SwiftBar/` after renaming.

## Troubleshooting

**Question mark in the menu bar.** Click it; the dropdown shows the error. Usually it means you are not logged into Claude.

**Nothing appears in the menu bar.** Confirm SwiftBar's plugin folder is `~/Documents/SwiftBar` (SwiftBar, Preferences, Plugin Folder), and that SwiftBar is running.

**`jq: command not found`.** Run `brew install jq`.

**Usage looks stale.** The plugin caches for 3 minutes to respect rate limits. Click **Refresh** in the dropdown to force an update.

## FAQ

**Does this work with Claude Code?** Yes. It reads the same Claude login, so your Claude Code usage and limits are reflected too.

**Do I need an Anthropic API key?** No. Authentication uses the OAuth token already stored in your macOS Keychain from logging into Claude.

**Does it send my data anywhere?** No. The plugin talks only to Anthropic's usage API to read your own utilization. Nothing is sent to third parties.

## License

MIT
