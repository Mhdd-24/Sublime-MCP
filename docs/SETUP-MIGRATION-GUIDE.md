# Sublime Text + MCP — complete setup & migration guide

Canonical copy in the **Sublime-MCP** repository: [docs/SETUP-MIGRATION-GUIDE.md](./SETUP-MIGRATION-GUIDE.md).

**Purpose:** Reproduce the same Sublime + Cursor MCP environment on a new PC without missing packages, paths, Markdown preview, or shortcuts.

**Reference templates:** [examples/user-settings/](../examples/user-settings/) (preferences, keymap, Package Control, MarkdownPreview).

**Companion MCP (Markdown convert + preview styles):** [@mhdd_24/markitdown-mcp](https://github.com/Mhdd-24/MarkItDown-MCP).

**Tested with:** Sublime Text **Build 4200** (Windows); adapt paths for macOS/Linux (see [WIKI.md](./WIKI.md)).

---

## 1. What is “installed through Sublime” vs external

| Layer | What it is | Installed how |
|--------|------------|----------------|
| **Sublime Text 4** | Desktop editor | Installer: `C:\Program Files\Sublime Text\` (`subl.exe`) |
| **Sublime packages** | Markdown preview, Package Control | Package Control → `.sublime-package` under `%APPDATA%\Sublime Text\Installed Packages` |
| **User settings** | Theme, keymaps, MarkdownPreview CSS/JS paths | `%APPDATA%\Sublime Text\Packages\User\` |
| **Work folders** | Notes, Wiki docs, reference library | `D:\Sublime - Related RTS\` |
| **sublime-mcp** | Cursor MCP — open files, sessions, `subl` CLI | **Not** a Sublime plugin; npm `@mhdd_24/sublime-mcp` via `~/.cursor/mcp.json` |
| **markitdown-mcp** | Cursor MCP — convert notes → `.md`, wire preview styles | **Not** a Sublime plugin; npm `@mhdd_24/markitdown-mcp` via `~/.cursor/mcp.json` |
| **Local clones (optional)** | Source for MCP development | Clone [Sublime-MCP](https://github.com/Mhdd-24/Sublime-MCP), [MarkItDown-MCP](https://github.com/Mhdd-24/MarkItDown-MCP) |

Nothing in the MCP stack requires a custom Sublime plugin — only **Package Control packages** + **User settings** + **external Node MCP servers**.

---

## 2. Applications & prerequisites

Install on a new machine **in this order**:

1. **Sublime Text 4** (Build 4152+; current: **4200**)  
   - Install to: `C:\Program Files\Sublime Text\`  
   - Confirm CLI: `C:\Program Files\Sublime Text\subl.exe`

2. **Node.js 18+** (for `npx` MCP servers)

3. **Cursor** with MCP enabled

4. **D: drive layout** (or adjust paths in config):  
   - `D:\Sublime - Related RTS\` — default notes / agent open paths  
   - `D:\Sublime - Related RTS\Organized-Reference\` — MarkItDown workdir + reference markdown library  
   - Subfolders in use: `ADO-Wiki`, `Angular`, `Cursor-Rules`, `Database`, `DevOps`, `MCP`, `Workflow`, `Workspace-Scripts`, `styles\`

---

## 3. Sublime packages (Package Control)

**Installed packages (current machine):**

| Package | Package file | Purpose |
|---------|----------------|---------|
| **Package Control** | `Package Control.sublime-package` | Install/update other packages |
| **MarkdownPreview** | `MarkdownPreview.sublime-package` | Browser preview (**Ctrl+Shift+M**), GitHub-flavored Markdown, custom CSS/JS toolbar |
| **MarkdownLivePreview** | `MarkdownLivePreview.sublime-package` | In-editor live preview (**Alt+M**) |

**Not installed:** Vintage (explicitly **ignored** in preferences).

### New machine — install packages

1. Install [Package Control](https://packagecontrol.io/installation) for Sublime Text 4.  
2. `Ctrl+Shift+P` → **Package Control: Install Package**  
3. Install **MarkdownPreview**  
4. Install **MarkdownLivePreview**

---

## 4. User settings to back up & restore

Copy these from the old PC to the same paths on the new PC, **or** start from repo templates in `examples/user-settings/`:

| File | Path |
|------|------|
| Preferences | `%APPDATA%\Sublime Text\Packages\User\Preferences.sublime-settings` |
| Keymap | `%APPDATA%\Sublime Text\Packages\User\Default (Windows).sublime-keymap` |
| MarkdownPreview | `%APPDATA%\Sublime Text\Packages\User\MarkdownPreview.sublime-settings` |
| Package Control | `%APPDATA%\Sublime Text\Packages\User\Package Control.sublime-settings` |

### 4.1 `Preferences.sublime-settings` (reference)

```json
{
  "theme": "Adaptive.sublime-theme",
  "font_size": 15,
  "ignored_packages": ["Vintage"]
}
```

### 4.2 `Default (Windows).sublime-keymap` (reference)

```json
[
  {
    "args": { "target": "browser", "parser": "markdown" },
    "command": "markdown_preview",
    "keys": ["ctrl+shift+m"]
  },
  {
    "command": "markdown_live_preview",
    "keys": ["alt+m"]
  }
]
```

### 4.3 `Package Control.sublime-settings` (reference)

```json
{
  "bootstrapped": true,
  "installed_packages": [
    "MarkdownLivePreview",
    "MarkdownPreview",
    "Package Control"
  ],
  "in_process_packages": []
}
```

### 4.4 `MarkdownPreview.sublime-settings` (reference)

Points preview at **RTS Wiki-aligned** CSS + **Copy** toolbar JS (see `examples/user-settings/MarkdownPreview.sublime-settings.example`):

- CSS: `<SUBLIME_WORKDIR>/Organized-Reference/styles/rts-markdown-common.css`  
- JS: `<SUBLIME_WORKDIR>/Organized-Reference/styles/rts-markdown-copy.js`  
- Parser: `github`  
- Extensions: tables, fenced_code, attr_list, def_list, abbr, sane_lists, smarty, admonition, codehilite, toc  

**After migration:** copy the entire `Organized-Reference\styles\` folder to the new machine, **or** run **`md_install_styles`** from Cursor (see §6) so settings point at the npm package’s `styles/` (paths will differ per machine).

---

## 5. Keyboard shortcuts

| Shortcut | Command | Package | What it does |
|----------|---------|---------|----------------|
| **Ctrl+Shift+M** | `markdown_preview` | **MarkdownPreview** | Opens **browser** preview of the current `.md` buffer. Uses `MarkdownPreview.sublime-settings` (GitHub parser, RTS CSS, Copy toolbar JS). Keymap passes `target: browser` and `parser: markdown`; settings also set `parser: github` — preview uses MarkdownPreview’s configured parser/CSS. |
| **Alt+M** | `markdown_live_preview` | **MarkdownLivePreview** | In-editor live preview pane (no browser). |

### Markdown preview workflow (RTS / ADO Wiki)

1. Open or create a `.md` file in Sublime (often under `Organized-Reference\`).  
2. Press **Ctrl+Shift+M** → browser preview opens.  
3. Use toolbar buttons injected by `rts-markdown-copy.js`:  
   - **Copy Markdown** — paste into **Azure DevOps Wiki** (Markdown).  
   - **Copy Formatted** — paste into **Word / Outlook** (rich text).  

### Generate Markdown from plain notes (Cursor)

1. In chat: **`md_convert`** (file or pasted content) → writes `.md` under `MARKITDOWN_OUTDIR`.  
2. Optional: `openInSublime: true` or **`md_preview`**.  
3. In Sublime: **Ctrl+Shift+M** to preview + copy.

---

## 6. Cursor MCP — `sublime` (@mhdd_24/sublime-mcp)

**Role:** Lets the AI launch Sublime, open/create files, list buffers from the session file, and save/load named session snapshots. **Does not** install Sublime packages.

### 6.1 `~/.cursor/mcp.json` block (copy to new machine)

```json
"sublime": {
  "command": "npx",
  "args": ["-y", "@mhdd_24/sublime-mcp"],
  "env": {
    "SUBLIME_EXE": "C:/Program Files/Sublime Text/subl.exe",
    "SUBLIME_WORKDIR": "D:/Sublime - Related RTS"
  }
}
```

### 6.2 Environment variables

| Variable | Your value | Purpose |
|----------|------------|---------|
| `SUBLIME_EXE` | `C:/Program Files/Sublime Text/subl.exe` | `subl` CLI (override default under `%LOCALAPPDATA%\Programs\...`) |
| `SUBLIME_WORKDIR` | `D:/Sublime - Related RTS` | Base path for relative `st_open` / `st_new` paths |
| `SUBLIME_SESSION_FILE` | *(optional)* | Default: `%APPDATA%\Sublime Text\Local\Auto Save Session.sublime_session` (Build 4200 may use `Session.sublime_session`) |
| `SUBLIME_SESSION_STORAGE_DIR` | *(optional)* | Default: `%APPDATA%\Sublime Text\sublime-mcp-sessions\` |

### 6.3 MCP tools

| Tool | Purpose |
|------|---------|
| `st_status` | Exe path, Sublime running?, workdir, session paths |
| `st_open` | Open file(s); optional `line`, `addToWindow`, `newWindow` |
| `st_new` | New window or create empty file under workdir |
| `st_list_session` | Paths from live session JSON |
| `st_save_session` | Named snapshot of live session |
| `st_load_session` | Open named snapshot |
| `st_run` | Raw `subl` args escape hatch |

**Chat examples:** “Open `Organized-Reference/MCP/foo.md` in Sublime”, “st_status”, “Save Sublime session as `rts-sprint`”.

### 6.4 Local development (optional)

```powershell
git clone https://github.com/Mhdd-24/Sublime-MCP.git
cd Sublime-MCP
npm install
npm run build
```

Point `mcp.json` at `"command": "node", "args": ["<path>/Sublime-MCP/dist/index.js"]`.

**npm package version:** see `package.json` (currently **1.0.1**).

---

## 7. Cursor MCP — `markitdown` (@mhdd_24/markitdown-mcp)

**Role:** Convert `.txt` / JSON / CSV / HTML / messy notes into **Wiki-ready Markdown**, normalize spacing, batch-convert folders, and **wire MarkdownPreview** to RTS CSS + Copy JS.

### 7.1 `~/.cursor/mcp.json` block

```json
"markitdown": {
  "command": "npx",
  "args": ["-y", "@mhdd_24/markitdown-mcp"],
  "env": {
    "MARKITDOWN_WORKDIR": "D:/Sublime - Related RTS/Organized-Reference",
    "MARKITDOWN_OUTDIR": "D:/Sublime - Related RTS/Organized-Reference",
    "SUBLIME_EXE": "C:/Program Files/Sublime Text/subl.exe"
  }
}
```

### 7.2 MCP tools

| Tool | Purpose |
|------|---------|
| `md_status` | Workdir, outdir, style files, Sublime path |
| `md_styles` | Absolute paths to `rts-markdown-common.css` + `rts-markdown-copy.js` |
| `md_install_styles` | Writes/updates `MarkdownPreview.sublime-settings` to point at package `styles/` |
| `md_convert` | Text or file → formatted `.md` |
| `md_convert_batch` | Folder of `.txt` (etc.) → `.md` + optional index |
| `md_format` | Normalize spacing in existing `.md` |
| `md_preview` | Open `.md` in Sublime |

**npm package version:** **1.0.1** (published).

### 7.3 First-time / new-machine Markdown setup

1. Install Sublime packages (§3).  
2. Copy `Organized-Reference\styles\` from backup **or** in Cursor run: **`md_install_styles`** (optionally `force: true`).  
3. Restart Sublime.  
4. Open any `.md` → **Ctrl+Shift+M** → confirm RTS styling + Copy buttons.

---

## 8. Related Cursor MCP (same ecosystem, not Sublime plugins)

These are configured alongside Sublime in `~/.cursor/mcp.json` for RTS work; back up `mcp.json` when migrating:

| MCP | Relation to Sublime |
|-----|---------------------|
| **notepadpp** | Sibling editor MCP (`NOTEPADPP_WORKDIR`: `D:/NotePad++ - Related RTS`) |
| **netextender** | VPN before reaching dev hosts |
| **flyway / pgadmin / dbeaver** | DB — docs often authored in Sublime/Markdown |
| **timelog / commit-msg / workspace-build** | ADO + feapp — commit/wiki text from Markdown workflow |

No additional Sublime packages are required for those MCP servers.

---

## 9. Migration checklist (new machine)

### A. Copy data

- [ ] Entire `D:\Sublime - Related RTS\` (especially `Organized-Reference\` + `styles\`)  
- [ ] `%APPDATA%\Sublime Text\Packages\User\` (four files in §4)  
- [ ] Optional: `%APPDATA%\Sublime Text\sublime-mcp-sessions\` (named MCP session snapshots)  
- [ ] `~/.cursor/mcp.json` — at least `sublime` + `markitdown` blocks (redact secrets in shared copies)

### B. Install software

- [ ] Sublime Text 4 → `C:\Program Files\Sublime Text\subl.exe`  
- [ ] Node.js 18+  
- [ ] Cursor  

### C. Sublime packages

- [ ] Package Control → MarkdownPreview, MarkdownLivePreview  

### D. Restore or regenerate config

- [ ] Paste User settings files (§4) **or** run `md_install_styles` after MCP is connected  
- [ ] Verify **Ctrl+Shift+M** and **Alt+M**  

### E. Cursor MCP

- [ ] Add `sublime` + `markitdown` entries to `mcp.json` (§6.1, §7.1)  
- [ ] Restart Cursor  
- [ ] Run **`st_status`** and **`md_status`** in chat — all paths should exist  

### F. Smoke test

- [ ] `st_open` a file under `D:\Sublime - Related RTS`  
- [ ] `md_convert` a small `.txt` → `.md` with `openInSublime: true`  
- [ ] **Ctrl+Shift+M** → Copy Markdown / Copy Formatted work  

---

## 10. Troubleshooting

| Problem | Fix |
|---------|-----|
| `subl` not found | Set `SUBLIME_EXE` to actual `subl.exe` path in `mcp.json` |
| **Ctrl+Shift+M** does nothing | Install **MarkdownPreview**; check keymap exists; restart Sublime |
| Preview unstyled / no Copy buttons | Run **`md_install_styles`**; confirm CSS/JS paths in `MarkdownPreview.sublime-settings` |
| MCP opens wrong folder | Fix `SUBLIME_WORKDIR` / `MARKITDOWN_WORKDIR` |
| Empty `st_list_session` | Open files in Sublime once so session file is written |
| `md_convert` can’t find input | Path relative to `MARKITDOWN_WORKDIR` or use absolute path |
| npx uses stale MCP | `npx -y @mhdd_24/sublime-mcp` / `@mhdd_24/markitdown-mcp` fetches latest on restart |

---

## 11. Example RTS workstation paths (Windows)

Replace with your own directories in `mcp.json` and MarkdownPreview settings.

| Item | Example path |
|------|----------------|
| Sublime exe | `C:\Program Files\Sublime Text\subl.exe` |
| User packages | `%APPDATA%\Sublime Text\Packages\User\` |
| Installed packages | `%APPDATA%\Sublime Text\Installed Packages\` |
| Session storage (MCP) | `%APPDATA%\Sublime Text\sublime-mcp-sessions\` |
| `SUBLIME_WORKDIR` | `D:\Sublime - Related RTS\` |
| MarkItDown workdir/outdir | `D:\Sublime - Related RTS\Organized-Reference\` |
| Preview CSS / JS | `<workdir>/Organized-Reference/styles/rts-markdown-*.css` / `.js` |
| Cursor MCP config | `%USERPROFILE%\.cursor\mcp.json` |

---

## 12. Document maintenance

- Update **§4** when you change keymaps or MarkdownPreview settings.  
- Bump **package versions** in §6/§7 after `npm publish`.  
- Re-run **`st_status`** / **`md_status`** after any path change and paste summary into §11.

*Maintain this file in [Sublime-MCP](https://github.com/Mhdd-24/Sublime-MCP); mirror a copy on your backup drive with personal `mcp.json` secrets redacted.*