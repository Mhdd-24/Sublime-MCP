# Sublime Text user settings — RTS reference templates

Copy these files into your **Sublime Text User** folder after installing packages (see [SETUP-MIGRATION-GUIDE.md](../../docs/SETUP-MIGRATION-GUIDE.md)).

| Platform | User folder |
|----------|-------------|
| Windows | `%APPDATA%\Sublime Text\Packages\User\` |
| macOS | `~/Library/Application Support/Sublime Text/Packages/User/` |
| Linux | `~/.config/sublime-text/Packages/User/` |

## Files

| Template in this folder | Install as |
|-------------------------|------------|
| `Preferences.sublime-settings` | Same name |
| `Default (Windows).sublime-keymap` | Same name (Windows only; adapt for macOS `Default (OSX).sublime-keymap` if needed) |
| `Package Control.sublime-settings` | Same name |
| `MarkdownPreview.sublime-settings.example` | `MarkdownPreview.sublime-settings` |

## MarkdownPreview CSS/JS

`MarkdownPreview.sublime-settings.example` uses placeholder paths under `<SUBLIME_WORKDIR>/Organized-Reference/styles/`.

**Recommended:** install [@mhdd_24/markitdown-mcp](https://github.com/Mhdd-24/MarkItDown-MCP) and run **`md_install_styles`** from Cursor so `MarkdownPreview.sublime-settings` points at the published package `styles/` on your machine.

## Keyboard shortcuts (Windows keymap included)

| Keys | Action |
|------|--------|
| **Ctrl+Shift+M** | Browser Markdown preview (MarkdownPreview) |
| **Alt+M** | In-editor live preview (MarkdownLivePreview) |