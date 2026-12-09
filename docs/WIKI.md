# Sublime Text MCP — Wiki

## Table of contents

1. [What this project does](#what-this-project-does)
2. [Full Sublime workstation setup](#full-sublime-workstation-setup)
3. [High-level architecture](#high-level-architecture)
4. [Environment variables](#environment-variables)
5. [Project folder structure](#project-folder-structure)
6. [Publishing checklist](#publishing-checklist)
7. [Troubleshooting](#troubleshooting)

---

## What this project does

`@mhdd_24/sublime-mcp` is a **stdio MCP server** that controls **Sublime Text** through the **`subl` CLI** and session files on disk — no plugin required.

| Tool | Purpose |
|------|---------|
| `st_status` | Verify `subl` path and running process |
| `st_open` | Open one or more files |
| `st_new` | New window or create+open file |
| `st_list_session` | Parse live `Auto Save Session.sublime_session` |
| `st_save_session` | Copy live session to named snapshot |
| `st_load_session` | Open named snapshot in Sublime |
| `st_run` | Arbitrary `subl` arguments |

Built with the same layout as `@mhdd_24/notepadpp-mcp`.

---

## Full Sublime workstation setup

For **Package Control packages**, **user settings**, **Ctrl+Shift+M** Markdown preview, **markitdown-mcp**, and a **new-machine checklist**, see **[SETUP-MIGRATION-GUIDE.md](./SETUP-MIGRATION-GUIDE.md)**.

| Resource | Location |
|----------|----------|
| Migration guide | `docs/SETUP-MIGRATION-GUIDE.md` |
| User settings templates | `examples/user-settings/` |
| Cursor `mcp.json` snippet | `examples/cursor-mcp.snippet.json` |
| Markdown convert + preview styles | [@mhdd_24/markitdown-mcp](https://github.com/Mhdd-24/MarkItDown-MCP) |

---

## High-level architecture

```
MCP client (Cursor, Claude Desktop, …)
        │  stdio JSON-RPC
        ▼
src/index.ts  →  McpServer + registerTools()
        │
   ┌────┴────┬────────────────────┐
   ▼         ▼                    ▼
subl CLI    Auto Save Session     sublime-mcp-sessions/
(spawn)     .sublime_session      {name}.sublime_session
            (live JSON parse)     (copy / open)
```

| Layer | Responsibility |
|-------|----------------|
| `tools/*` | MCP schemas + thin handlers |
| `services/sublimeService.ts` | Process check, `subl` spawn |
| `services/sessionService.ts` | Session JSON parse, snapshot I/O |
| `env.ts` | Platform defaults for paths |
| `config/sublime.config.ts` | Names, messages, tool metadata |

---

## Environment variables

| Variable | Aliases | Default (macOS) |
|----------|---------|-----------------|
| `SUBLIME_EXE` | `sublimeExe` | `/Applications/Sublime Text.app/.../subl` |
| `SUBLIME_SESSION_FILE` | `sublimeSessionFile` | `~/Library/Application Support/Sublime Text/Local/Auto Save Session.sublime_session` |
| `SUBLIME_WORKDIR` | `sublimeWorkdir` | `~/Documents/Sublime-Notes` |
| `SUBLIME_SESSION_STORAGE_DIR` | `sublimeSessionStorageDir` | `{dataDir}/sublime-mcp-sessions` |

Windows defaults use `%LOCALAPPDATA%` and `%APPDATA%`. Linux uses `~/.config/sublime-text`.

Never commit secrets or machine-specific paths in git — use MCP `env` or a local `.env`.

---

## Project folder structure

```
Sublime-MCP/
├── src/
├── docs/
│   ├── WIKI.md
│   └── SETUP-MIGRATION-GUIDE.md
├── examples/
│   ├── user-settings/
│   └── cursor-mcp.snippet.json
├── package.json
└── README.md
```

---

## Publishing checklist

1. Bump `version` in `package.json` and `ST.SERVER.VERSION` in `sublime.config.ts`
2. `npm run build` and smoke-test with local `mcp.json`
3. `npm publish --access public`
4. Users restart MCP — `npx` picks up the new version

Current package version: see `package.json` (keep in sync with `ST.SERVER.VERSION` in `src/config/sublime.config.ts`).

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `subl` not found | Set `SUBLIME_EXE` to your `subl` path |
| Empty session list | Open/save files in Sublime, then retry |
| Session file missing | Launch Sublime once so auto-save creates the file |
| `pgrep` fails on Linux | Ensure `procps` is installed |
| **Ctrl+Shift+M** broken | See [SETUP-MIGRATION-GUIDE.md §5](./SETUP-MIGRATION-GUIDE.md#5-keyboard-shortcuts) — install MarkdownPreview + keymap |
| Unstyled preview | [@mhdd_24/markitdown-mcp](https://github.com/Mhdd-24/MarkItDown-MCP) `md_install_styles` |

---

## Parity with Notepad++ MCP

| Notepad++ | Sublime Text |
|-----------|--------------|
| `npp_status` | `st_status` |
| `npp_open` | `st_open` |
| `npp_new` | `st_new` |
| `npp_list_session` | `st_list_session` |
| `npp_save_session` | `st_save_session` |
| `npp_load_session` | `st_load_session` |
| `npp_run` | `st_run` |
| `-multiInst` | `-n` / `--new-window` |
| `session.xml` | `Auto Save Session.sublime_session` |
| `-openSession` | open snapshot path via `subl` |
