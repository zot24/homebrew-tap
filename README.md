# homebrew-tap

Homebrew tap for zot24's tools.

```bash
brew tap zot24/tap
```

## Install

| Name | Command | What it is |
| --- | --- | --- |
| mercator | `brew install mercator` | Cartography for your local development landscape |
| simon | `brew install simon` | System monitor that groups processes into apps and tracks AI agent usage (`simon`, `simond`, `simon-mcp`) |
| cadence | `brew install --cask cadence` | Menu-bar control plane for scheduled jobs |
| dewey | `brew install --cask dewey` | Native macOS control panel for an llm-wiki hub |
| moshi-desktop | `brew install --cask moshi-desktop` | Native desktop client for Moshi |
| simon-menubar | `brew install --cask simon-menubar` | Menu-bar system monitor |

ScreenForge moved to its own tap, [screenforgestudio/homebrew-tap](https://github.com/screenforgestudio/homebrew-tap). `tap_migrations.json` points `screenforge` there, and Homebrew asks you to `brew trust screenforgestudio/tap` the first time it follows the redirect. To move an existing install in one step:

```bash
brew uninstall --cask screenforge
brew install --cask screenforgestudio/tap/screenforge
```
