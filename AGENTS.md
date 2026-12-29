## 1. Project Context & Environment
- **Target game version:** Factorio `2.1` 
- **DLC / dependencies:** `base >= 2.1`, `angelsbioprocessing >= 2.1.0`, optional `space-age >= 2.1`.
- **OS / tooling:** Linux terminal-first workflow (no VS Code extensions or GUI debugger).
- **Mod layout:** Git repository symlinked into `~/.factorio/mods/fconsumer_0.1.0`.
- **Source of truth:** When unsure about a 2.1 prototype property, event payload, or Lua API signature, ask to inspect the local Factorio doc dump (`doc-html/` / `runtime-api.json`) or the latest `~/.factorio/factorio-current.log` instead of guessing from 1.1 memory.

## 2. Lua Runtime Constraints (Critical)
Factorio embeds **Lua 5.2.1** with custom modifications:
- **Do NOT use Lua 5.3/5.4 syntax:** No bitwise operators (`&`, `|`, `~`, `<<`, `>>`), no integer division (`//`), no `utf8` stdlib, no `table.move`. Use Factorio/Lua 5.2's `bit32` library when bitwise ops are required.
- **No `io` / `os` / filesystem access** inside mod runtime code (`control.lua` and its requires).
- **Determinism:** Never use `math.random()` during gameplay with unseeded or desync-prone patterns—always use `math.random` inside Factorio's deterministic runtime RNG (only after `on_init`/`on_tick`, never in file-load scope) or `game.create_random_generator()`.
- **Localize variables:** Always declare helpers and temporary variables `local` to avoid polluting the global environment across files or mods.

## 3. Lifecycle & Stage Separation
Never mix data-stage and control-stage logic:
- **Settings stage:** `settings.lua`, `settings-updates.lua`, `settings-final-fixes.lua` (startup/runtime-global/runtime-per-user settings only).
- **Data stage:** `data.lua`, `data-updates.lua`, `data-final-fixes.lua` (prototypes via `data:extend{...}` and mutations to `data.raw`). No access to `game`, `script`, or `storage`.
- **Control / runtime stage:** `control.lua` (event handlers via `script.on_event`, `script.on_nth_tick`, `script.on_init`, `script.on_configuration_changed`, remote interfaces). No access to `data.raw`.
- **Migrations:** Put save-upgrade scripts in `migrations/<name>.lua` or `.json` when renaming/removing prototypes or changing `storage` schemas.

## 4. Factorio 2.x Conventions
- **Persistent state:** Use `storage` (NOT legacy 1.1 `global`) for all mutable state that must survive save/load. Initialize defaults in `script.on_init` and safely reconcile missing fields in `script.on_configuration_changed`.
- **Event registration:** Never mutate `script.on_event` registrations conditionally based on mutable `storage` inside `on_load` without keeping behavior identical across save/load (prevent multiplayer desyncs).
- **Locale files:** Place all user-facing strings in `locale/en/<mod>.cfg` using standard `[item-name]`, `[recipe-name]`, `[entity-name]`, `[technology-name]`, and `[mod-setting-name]` sections. Avoid hardcoded English strings in prototypes or runtime `player.print` calls.
- **Prototypes:** Reuse existing base/Space Age asset paths when prototyping before creating custom graphics; keep `icon_size` and mipmap counts accurate.
- **Factorio 2.1 recipe schema:**
  - Use `independent_probability` (or `shared_probability = { min = ..., max = ... }`) instead of legacy `probability` on recipe `results`.
  - `angelbob-spaceage-rebalance` enforces strict 2.1 schema validation in `data-final-fixes.lua` (`scripts/final/factorio-21-prep.lua`) and expects crafting machines to handle `quality` in `allowed_effects` (otherwise it auto-repairs them).
  - When verifying external prototype names, inspect the installed mod zips in `~/.factorio/mods/` (symlinked at `../mods`) — especially `migrations/*_2.0.0.json` — using Python `zipfile` rather than guessing from 1.1 memory.

## 5. Performance Guidelines
- Avoid heavy `surface.find_entities_filtered` scans inside `on_tick`.
- Prefer event filters (`LuaEventFilter`), `script.on_nth_tick`, or cached entity tables in `storage` (always checking `entity.valid` before use).
- Guard runtime event handlers with early returns.

## 6. Agent Workflow & Verification Loop
Work in **thin vertical slices** (one prototype/event + locale + test per edit):
1. **Plan briefly** before editing multiple files. Do not refactor unrelated files or reformat existing code without being asked.
2. **Syntax check (Lua 5.2):**
   ```bash
   find . -name "*.lua" -exec luac5.2 -p {} +

Inspect errors: Read the tail of ~/.factorio/factorio-current.log to diagnose prototype, locale, or runtime errors before attempting a fix.

7. Context & Quota Discipline
Scope reads and edits strictly to the relevant stage files (e.g., only data.lua + locale/en/ for a new recipe).

Do not dump entire Factorio data.raw logs or massive API JSON files into chat—filter to the specific prototype or key needed.

