# Changelog

## 1.5.3

- Match ChatGPT cloud conversations from the desktop catalog and show when local usage is unavailable.
- Keep cloud conversation charges separate from daily Codex estimates.

## 1.5.2

- Read compressed .jsonl.zst history with zstd in memory, including detail panels.
- Fall back to the local thread total when detailed usage is unavailable.

## 1.5.1

- Read the foreground document title using Windows UI Automation with OCR fallback.
- Cache twelve recent sessions and support legacy token_count records.

## 1.5.0

- Match the foreground chat and reject ambiguous titles. Refresh segmented session files.
- Estimate speed within a turn and show elapsed time, pending tools and possible stalls after 120 seconds without events.
- Split CC Switch Codex session and local-day estimates by official and third-party route. Show imports and failures separately.

## 1.4.2

- Fix the broken CC Switch billing lookup that prevented the hover price popup from opening.
- Self-detach from an interactive console so closing that PowerShell window no longer kills the HUD.

## 1.4.1

- Add per-session Magpie costs from its local CSV export and a persistent billing-source selector.

## 1.4.0

- Hover to view CC Switch charges per model for the current conversation.
- Click the session, token and context indicators to inspect usage. Click outside to dismiss.
- Faster conversation detection and cached session statistics.

## 1.3.4

- Info popup is always anchored to the bar's left edge, so it appears in the same place for every click.
- Clicking the same segment again closes the popup.

## 1.3.3

- Info popup's left edge now aligns with the clicked segment.
- The popup follows the bar while dragging, and dragging no longer re-renders every mouse move (removes stutter).
- Transparent mode keeps a 1/255 background on the bar and popup so the whole area stays clickable and draggable, and text uses grayscale anti-aliasing to remove ghosting.

## 1.3.2

- Use Segoe UI Variable Text Semibold (the Windows 11 system UI font used by Codex) for the popup, with Segoe UI Bold fallback.

## 1.3.1

- Fix the context panel using cumulative input tokens; it now uses the last request's input tokens, matching the ring percentage.

## 1.3.0

- Click 速度 / 缓存命中 / 上下文 segments to open session stats, token usage and context breakdown panels.
- Transparent (no-veil) mode now draws black text and keeps the same full-width hit area as the opaque bar.

## 1.2.1

- Reload `session_index.jsonl` as soon as it changes instead of caching for 60 seconds, so a new plain conversation binds immediately.
- When the header title cannot be matched, fall back to the most recently written session file (within 90 seconds).

## 1.2.0

- Window size presets (小 85% / 标准 100% / 大 115% / 特大 130%) for the bar and the cost popup, persisted in `overlay.json`.
- The HUD now stays running hidden when ChatGPT exits, so it reappears immediately when ChatGPT is started again (no logoff/logon needed).
- Mouse hover cost popup in a capsule-shaped, translucent, bold single-line layout.
- Falls back to `threads.model` in `state_5.sqlite` when the session tail has no `turn_context`.
- Detached VBS launcher so closing PowerShell does not stop the HUD.

## 1.1.0

- Hover the bar to show a cost popup below it.
- Per-model token usage and estimated cost, including conversations that switched models mid-session.
- Prices are read from `prices.json` next to `overlay.ps1` (USD per 1M tokens, editable).

## 1.0.4

- Fall back to the `threads.model` column in `state_5.sqlite` when the session tail has no `turn_context` record.
- Fixes the model showing as `Codex` on long conversations (the last 1 MB often contains only token records).

## 1.0.3

- Prefer a `thread/resume` entry from the last two minutes as the active thread; OCR of the chat header is used when no fresh resume exists.
- Fixes wrong model/stats right after switching conversations, especially when the header shows a workspace path.

## 1.0.2

- Read the active thread id from the Codex app-server log database (`logs_2.sqlite`, `thread/resume` events) through the system `winsqlite3.dll`.
- Thread resolution order is now: OCR title match → recent `thread/resume` log entry → last known thread → UI state file.
- Fixes the HUD keeping the previous model when the chat header shows a workspace path instead of a thread title.

## 1.0.1

- Launch the HUD through a detached VBScript launcher (`wscript.exe launch.vbs`) so closing any PowerShell/console window no longer terminates the widget.
- Auto start now uses the same detached launcher.
- Added `src/hud/launch.vbs`; installer and release package include it.

## 1.0.0

- Floating always-on-top HUD for the ChatGPT / Codex desktop app.
- Follows the active conversation via Windows OCR of the chat header title.
- Auto width based on measured text; long model names no longer overflow.
- Transparent / translucent layered rendering, foreground-only visibility, drag and position lock, follow-window mode.
- Starts with Windows and exits together with the ChatGPT / Codex app.
- Offline HTML token dashboard with per-session, per-turn and per-request breakdown.
- Installer, uninstaller and release packaging scripts.
