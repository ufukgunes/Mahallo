# GEMINI.md — Mahallo Project Guidelines

This file serves as the definitive reference and operational guide for AI assistants (and developers) working on the **Mahallo** project.

> **AI Model Handoff & Session Sync:** Always check and update `HANDOFF.md` at the start and end of sessions to coordinate changes, review architectural decisions, and sync backlogs with Claude Code or other models.

---

## 1. Project Overview

**Mahallo** is a calm, ad-free, completely offline digital toybox application designed for toddlers aged 2–5, built with **Godot 4 (2D)** for Android and iOS.

- **Concept:** The main screen is a warm neighborhood street (*mahalle sokağı*). Each shop and house represents an open-ended digital toy.
- **Monetization & Structure:**
  - 3 toys are permanently free: **Bakery** (*Mahalle Fırını*), **Market** (*Pazar Tezgâhı*), and **Florist** (*Çiçekçi*).
  - 3 additional toys are unlocked via a one-time "Full Box" (*Tam Kutu*) purchase: **Music Shop** (*Müzik Dükkânı*), **Tailor** (*Terzi*), and **Aquarium** (*Akvaryum*).
  - No ads, no subscriptions, no recurring microtransactions.
- **Child-First Design Philosophy:**
  - **No fail states:** No scores, timers, stars, or losing conditions. Every interaction yields a gentle reaction.
  - **No on-screen text or language requirements** inside the toys.
  - **Gentle pace:** Slow, organic animations, soft audio effects, open-ended play.
  - **Bedtime system:** Configurable timer smoothly dims the scene, night falls on the street, houses turn off lights, and a gentle sleep screen appears.
  - **Adult gate:** Simple multiplication challenge or multi-touch hold protects settings, sleep timer, sound toggles, and store access.

---

## 2. Inviolable Core Rules (Değişmez Kurallar)

1. **Zero Network Traffic In-Game (`game/`):**
   - The game runtime **must never make any network requests**.
   - No `HTTPRequest`, `HTTPClient`, `WebSocket`, `StreamPeerTCP`, `TCPServer`, `MultiplayerPeer`, `WebRTC`, or `OS.shell_open` inside `game/`.
   - The test runner (`tools/tests/run.py`) scans for network tokens; any network call causes test failure.
   - The *only* future exception will be official store billing plugins (Google Play Billing / Apple StoreKit).
2. **No Third-Party SDKs:**
   - No analytics (Firebase, Google Analytics), no crash reporters (Sentry, Crashlytics), no ad networks.
3. **API Key & Credential Safety:**
   - API keys (Google Gemini API) live strictly in the root `.env` file (git-ignored).
   - Never commit or log API keys, keystores (`*.keystore`, `*.jks`), or export credentials.
4. **Art Generation Prompt Boundaries:**
   - Never use existing studio names, artist names, brands, or trademarked characters in prompts ("in the style of X" is prohibited).
   - Visual style is governed solely by `art/STYLE.md`.
5. **Cost & Model Guardrails:**
   - The default model is the inexpensive image model (e.g., Flash Image / Nano Banana 2).
   - Pro models (`IMAGE_MODEL_PRO`) are only used when explicitly requested.
   - All generations log to `art/log.jsonl` and enforce monthly budget caps defined in `.env` (`MONTHLY_BUDGET_USD`).

---

## 3. Directory Layout

```
Mahallo/
├── CLAUDE.md              # Original operating instructions for Claude Code
├── GEMINI.md              # Operating guidelines for Gemini CLI / AI assistants
├── README.md              # General project documentation (Turkish)
├── .env                   # Local API keys and budget configurations (git-ignored)
├── .gitignore             # Git ignore patterns
│
├── game/                  # Godot 4 (2D) engine project (ZERO network code)
│   ├── project.godot      # Godot project definition (1920x1080 viewport, canvas_items)
│   ├── export_presets.cfg # Export presets for Android (Debug & Release)
│   ├── assets/            # Game-ready PNG assets organized by toy/scene
│   │   ├── aquarium/
│   │   ├── bakery/
│   │   ├── florist/
│   │   ├── icon/
│   │   ├── market/
│   │   ├── music/
│   │   ├── street/
│   │   └── tailor/
│   ├── audio/             # Sound effect assets (soft, organic sounds)
│   ├── scenes/            # Scene files (.tscn)
│   │   ├── parent_gate.tscn # Math challenge & parent control panel
│   │   ├── street.tscn      # Main neighborhood street
│   │   └── toys/            # Individual toy scenes (bakery, market, florist, etc.)
│   └── scripts/           # GDScript game logic
│       ├── save.gd        # Autoload: Atomic JSON save/backup system
│       ├── store.gd       # Autoload: Store interface draft & unlock checks
│       ├── sfx.gd         # Autoload: Non-overlapping sound player
│       ├── bedtime.gd     # Autoload: Play-time tracking & sleep transition
│       ├── toy_base.gd    # Base class for all toys (camera, home button, idle hint)
│       ├── street.gd      # Street navigation, shop opening, night transitions
│       ├── pointer.gd     # Multi-touch tracking & palm rejection for toddlers
│       ├── piece.gd       # Draggable interactive object base
│       ├── character.gd   # Procedural breathing and blinking logic
│       ├── eyes_data.gd   # Generated eye coordinates for blinking characters
│       └── idle_hint.gd   # Gentle nudge animation when idle
│
├── art/                   # Art production, prompt archive, and pipeline artifacts
│   ├── STYLE.md           # Master style guide and color palette definitions
│   ├── TOUCHUP.md         # Post-generation manual retouch checklist
│   ├── prompts/           # Asset prompt markdown files (written in English)
│   ├── refs/              # Approved reference images for style/character consistency
│   ├── approved/          # Raw approved outputs with solid magenta backgrounds
│   ├── clean/             # Processed transparent PNG assets
│   ├── raw/               # Raw outputs from Gemini API (git-ignored)
│   └── log.jsonl          # Generation log with timestamps, models, costs, and hashes
│
├── tools/                 # Python development and automation scripts (Python 3.11+)
│   ├── .venv/             # Dedicated Python virtual environment
│   ├── requirements.txt   # Dependencies: google-genai, python-dotenv, pillow
│   ├── art/               # Art pipeline tools
│   │   ├── generate.py    # Generates images via Gemini API with budget checking
│   │   ├── approve.py     # Copies chosen raw image to art/approved/ & art/refs/
│   │   ├── cutout.py      # Removes magenta (#FF00FF) background to create transparent PNG
│   │   ├── export.py      # Resizes and exports clean image to game/assets/<toy>/
│   │   ├── eyes.py        # Detects character eye positions -> scripts/eyes_data.gd
│   │   ├── window_lights.py # Generates nocturnal window glowing layers for street houses
│   │   ├── budget.py      # Computes monthly expenditure summary from log.jsonl
│   │   ├── list_models.py # Queries available Gemini image generation models
│   │   └── prices.json    # Estimated per-image API pricing
│   ├── tests/             # Headless Godot test runner
│   │   ├── run.py         # Test orchestrator (runs GDScript test suites & network audit)
│   │   └── test_*.gd      # Automated tests (toys, touch, night, parent gate, etc.)
│   └── store/             # Store graphic generators
│       └── graphics.py    # Composes app store screenshot promotional frames
│
├── store/                 # Google Play and App Store submission assets
│   ├── listing_tr.md      # Turkish store title, short, and full descriptions
│   ├── listing_en.md      # English store descriptions
│   ├── play_console.md    # Play Console configuration and questionnaire cheat-sheet
│   └── graphics/          # Store graphic assets (icons, feature graphics)
│
├── docs/                  # GitHub Pages: privacy.html is the ONLY copy of the privacy policy
│
└── build/                 # Exported APK and AAB binaries (git-ignored)
```

---

## 4. Key Workflows & Commands

All Python tools run using the virtual environment in `tools/.venv` (e.g., `tools/.venv/Scripts/python` on Windows).

### 4.1 Running the Game
- **Interactive Editor:** Open Godot 4.x (standard build, 4.7 recommended) and open `game/project.godot`. Press **F5** to run.
- **Headless Asset Re-import:**
  ```powershell
  godot --headless --path game --import
  ```

### 4.2 Running Tests
Tests use Godot in headless mode, simulating touch and pointer events while checking state and enforcing zero-network rules.
```powershell
# Run all tests and network scan
python tools/tests/run.py

# Run specific tests (e.g., toys, night, touch)
python tools/tests/run.py toys night

# Run with verbose output
python tools/tests/run.py -v

# Run with off-screen windowed renderer and take screenshots
python tools/tests/run.py --shots build/shots
```

### 4.3 Building Android Packages
- **Debug APK:**
  ```powershell
  godot --headless --path game --export-debug "Android"
  adb install -r build/mahallo-debug.apk
  ```
- **Release AAB (Google Play):**
  Requires keystore configuration via environment variables:
  ```powershell
  $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "C:\path\to\mahallo-upload.keystore"
  $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "mahallo"
  $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = "keystore-password"
  godot --headless --path game --export-release "Android Release"
  ```
  *Note:* Always increment `version/code` and update `version/name` in `game/export_presets.cfg` prior to a release build.

### 4.4 Asset Generation Pipeline
Asset creation is performed exclusively at development time using Python scripts in `tools/art/`.

1. **Dry-Run Prompt & Budget Check:**
   ```powershell
   python tools/art/generate.py --prompt-file art/prompts/bakery/simit.md --out art/raw/bakery/simit --dry-run
   ```
2. **Generate Image(s):**
   ```powershell
   # Standard single item (magenta background)
   python tools/art/generate.py --prompt-file art/prompts/bakery/simit.md --out art/raw/bakery/simit
   # Character (include visual reference for consistency)
   python tools/art/generate.py --prompt-file art/prompts/bakery/baker.md --out art/raw/bakery/baker --ref art/refs/baker.png
   # Background scene (16:9 aspect ratio)
   python tools/art/generate.py --prompt-file art/prompts/bakery/bakery_bg.md --out art/raw/bakery/bakery_bg --aspect 16:9
   ```
3. **Approve Image:**
   ```powershell
   # Move chosen raw image to art/approved/<name>.png
   python tools/art/approve.py art/raw/bakery/simit_20261204-120000_0.png simit
   # For new characters, add --character flag to also register in art/refs/
   python tools/art/approve.py art/raw/bakery/baker_20261204-120000_0.png baker --character
   ```
4. **Remove Background (Cutout):**
   ```powershell
   # Erases #FF00FF magenta background into transparent PNG in art/clean/
   python tools/art/cutout.py art/approved/simit.png
   ```
5. **Export to Game Assets:**
   ```powershell
   python tools/art/export.py art/clean/simit.png bakery
   # For background scenes, specify max dimension:
   python tools/art/export.py art/clean/bakery_bg.png bakery --max 1920
   ```
6. **Update Dependent Game Data:**
   - If house exteriors changed: `python tools/art/window_lights.py`
   - If characters changed: `python tools/art/eyes.py` (updates `game/scripts/eyes_data.gd`)
7. **Notify Godot:**
   ```powershell
   godot --headless --path game --import
   ```
8. **Check API Spending:**
   ```powershell
   python tools/art/budget.py
   ```

---

## 5. Visual Style Guide (`art/STYLE.md` Summary)

- **Aesthetic:** Gentle, handcrafted, storybook illustration with a subtle gouache paper texture.
- **Outlines:** Thin, warm dark-brown outlines (`#3D2E2A`, ~3px) or none.
- **Perspective:** Strictly flat front or side views; no 3D rendering or perspective vanishing points.
- **Palette (Strict 8 Colors + Tones):**
  | Name | Hex Code | Description |
  |---|---|---|
  | Cream (Zemin) | `#FFF6E9` | Base background & paper |
  | Simit | `#C98A4B` | Bread brown / pastry |
  | Tomato (Domates) | `#E5624B` | Soft warm red |
  | Olive (Zeytin) | `#8DB36B` | Gentle olive green |
  | Sky (Gökyüzü) | `#8CC7E0` | Soft pastel blue |
  | Sunflower (Ayçiçeği)| `#F4C95D` | Warm muted yellow |
  | Plum (Erik) | `#7A5C8E` | Muted purple |
  | Ink (Mürekkep) | `#3D2E2A` | Warm dark brown (outlines) |
- **Characters:** Large round head, small body (~1:1.2 ratio), dot eyes, minimal smile, dot or no nose.
- **Cutout Isolation:** Single items are centered on solid `#FF00FF` magenta background with generous margins.

---

## 6. Architecture & Implementation Conventions

### 6.1 Godot Game Architecture
- **Base Resolution:** 1920×1080 landscape (`canvas_items` stretch, `expand` aspect).
- **Fallback Placeholders:** If a PNG asset is missing from `game/assets/<toy>/<asset>.png`, objects procedurally render fallback colored shapes so that gameplay can be tested prior to asset completion.
- **Autoload Singletons:**
  - `Save`: Reads/writes `user://save.json` atomically (via `.tmp` and `.bak` backups). Stores toy states, bedtime settings, and street position.
  - `Store`: Manages toy unlock status. In debug mode, `preview_locks` can be toggled via parent gate. In production, `FREE_TOYS` ("bakery", "market", "florist") are always unlocked; paid toys check ownership.
  - `Sfx`: Central audio player ensuring audio clips do not distort or clash.
  - `Bedtime`: Tracks active playtime. Resets daily if the app remains in the background for >2 hours. Handles smooth dusk transition.
- **Toddler Touch Handling (`scripts/pointer.gd` & `piece.gd`):**
  - Toddlers often rest their palms or gripping fingers on the screen. The pointer system isolates individual touches so a resting finger does not break a drag gesture or street scroll.
  - Sizable touch slop (`TAP_SLOP = 24.0px`) prevents accidental interactions.
- **Idle Hints (`scripts/idle_hint.gd`):**
  - If no interaction occurs for a few seconds, an interactive piece subtly wiggles/nudges to invite touch without text instructions.

### 6.2 Code Style & Conventions
- **Language:** GDScript for game code; Python 3.11+ for tooling.
- **Documentation:** Internal code comments and commit messages are predominantly Turkish, but prompts in `art/prompts/` are in English for generative model precision.
- **Typing:** Static GDScript types (`var x: int`, `func foo() -> void:`) are strictly preferred.
- **Atomic File Operations:** Any save file writing must write to `.tmp`, close the handle, copy backup to `.bak`, and execute an atomic rename to prevent corrupted saves on sudden app shutdown.
