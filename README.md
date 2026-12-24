<div align="center">

<img src="assets/icon.svg" width="112" height="112" alt="Wishy Logo">

# Wishy

**A joyful, currency-free wishlist planner for Android (and iOS/Windows) with a built-in Model Context Protocol (MCP) server for AI agents.**

[![Build Smallest Android APK](https://github.com/ZeroNeroIV/wishy/actions/workflows/android-apk.yml/badge.svg)](https://github.com/ZeroNeroIV/wishy/actions/workflows/android-apk.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.x-6555D8?logo=flutter&logoColor=white)
![Material Design 3](https://img.shields.io/badge/Material%20Design-3-FF9B62)
![MCP JSON-RPC 2.0](https://img.shields.io/badge/MCP-JSON--RPC%202.0-2C9E6F)
![APK Size](https://img.shields.io/badge/arm64--v8a%20APK-~8.0%20MB-26233A)

</div>

---

## Why Wishy?

Most wishlist apps are either shopping-cart checklists or rigid finance spreadsheets locked to a single currency. **Wishy** turns "someday" items into an encouraging, explainable timeline — using one universal **Wish Coin** emblem so anyone, anywhere can plan in their own personal unit, and lets AI agents (**Antigravity, Codex, Gemini, Claude, Cursor**, etc.) add and manage wishes directly over a **built-in local MCP server**.

## Core Features

- **Guided 4-Step Account Onboarding (No Dummy Data):** Fresh installs walk you through setting your display name, budget rhythm, optional first wish (with live schedule preview), and built-in MCP preferences — replayable anytime from **You**.
- **Bilingual English & Arabic (`ar`) with Native RTL:** Instant language switching (`Auto`, `English`, `العربية`), Google Fonts **Cairo** for Arabic typography, RTL-mirrored floating dock & shared-axis transitions, and localized Arabic calendar timelines.
- **Universal Wish Coin (Currency-Free):** Enter prices and budgets in whatever personal unit you prefer (`coins`, `points`, or a custom label) paired with a custom animated **Wish Coin** vector emblem.
- **Smart Configurable Budget Planner & Calendar:**
  - Set any budget amount and cadence: **Daily**, **Weekly**, **Monthly**, **Yearly**, or **Custom (every N days)**.
  - Automatically packs smaller wishes into spare room within the same period (e.g., `25 + 10 + 5` coins grouped cleanly inside a `50`-coin month) while carrying savings smoothly across multiple periods for larger goals (`75` or `100` coins across 2 months).
  - Switch between **Smart Pack**, **Strict Priority**, and **Quick Wins** strategies — every scheduled item explains *why* it landed in that period.
- **Rank & Filter Your Wishlist:** Sort by **Priority**, **Easiest**, **Lowest price**, **Highest price**, or **Added via MCP**, cycle priorities in one tap, and mark wishes as acquired.
- **Built-in Local MCP Server:** Runs directly inside Wishy (`POST /mcp` Streamable HTTP + `GET /sse` + `GET /health`) with optional Bearer token security, one-tap JSON config copy, and a live **Agent Activity Log**.
- **Tactile Material Design 3 UI:**
  - Adaptive **Light & Dark** Material 3 themes anchored by deep violet (`#6555D8`), warm peach (`#FF9B62`), soft mint (`#CDEEDC`), and warm paper (`#F8F6F1`).
  - **Bricolage Grotesque + Plus Jakarta Sans** typography with tabular numerals.
  - Custom cohesive **Wishy Duotone SVG** category icons + **Material Symbols Rounded** UI icons (zero emojis).
  - Strict 3-tier corner-radius hierarchy (`999px` floating pills/chips, `10px/14px` structured cards & FAB, `8px` concentric icon tiles) with unified overhead-lit underside depth shadows.
  - Precision-flush sculpted floating pill navigation dock with sink → luminous trail → glide → spring-pop choreography and directional M3 shared-axis page transitions.

---

## Connecting AI Agents via Built-in MCP

1. Open Wishy and switch to the **You** tab.
2. Enable **Built-in MCP Server** (optionally toggle **Require Bearer token** on shared Wi-Fi).
3. Tap **Copy JSON** and paste it into your agent's MCP configuration (**Antigravity, Codex, Claude, Gemini, Cursor**):

```json
{
  "mcpServers": {
    "wishy": {
      "url": "http://<your-device-ip>:8765/mcp",
      "headers": {
        "Authorization": "Bearer <optional-token>"
      }
    }
  }
}
```

### Exposed MCP Tools & Resources

| Capability | Name | Description |
|---|---|---|
| **Tool** | `add_wish` | Add a wish with `title`, `description`, numeric `price`, `priority` (`high`/`medium`/`low`), `category`, and `agent_name` |
| **Tool** | `list_wishes` | List active (or acquired) wishes with optional priority filter |
| **Tool** | `update_wish` | Update a wish's details, price, priority, category, or acquired status |
| **Tool** | `delete_wish` | Remove a wish by ID |
| **Tool** | `get_budget_plan` | Read the current budget config and computed period-by-period calendar with reasons |
| **Tool** | `update_budget` | Change budget amount, cadence (`daily`/`weekly`/`monthly`/`yearly`/`custom`), custom days, unit label, or strategy |
| **Resource** | `wishy://wishlist` | Live JSON snapshot of all wishlist items |
| **Resource** | `wishy://plan` | Live JSON snapshot of the computed budget schedule |

---

## Download Smallest Android APK (`arm64-v8a`)

GitHub Actions automatically tests and builds an ultra-compact **`arm64-v8a` release APK (~8.0 MB)** tailored for modern 64-bit Android devices (Android 8.0 / API 26+) using:

- `--target-platform android-arm64 --split-per-abi` (zero `armeabi-v7a` / `x86_64` bloat)
- Full R8 code minification + Android resource shrinking + locale stripping
- Compressed standalone `jniLibs` + Dart obfuscation (`--obfuscate --split-debug-info`)
- Automatic icon font tree-shaking (`99.4%–100%` reduction)

Download the latest APK from:
- **[Direct Latest APK (`wishy-arm64-v8a.apk`)](https://github.com/ZeroNeroIV/wishy/releases/latest/download/wishy-arm64-v8a.apk)**
- **[GitHub Releases](https://github.com/ZeroNeroIV/wishy/releases)** (auto-bumped SemVer latest release on every push to `master`)
- **[GitHub Actions Artifacts](https://github.com/ZeroNeroIV/wishy/actions/workflows/android-apk.yml)**

---

## Local Development & Testing

```bash
# Fetch dependencies
flutter pub get

# Run unit, MCP HTTP integration, and Material 3 widget tests
flutter test

# Run on Android, iOS, or lightweight Windows desktop simulator (412x860)
flutter run

# Build the smallest arm64-v8a release APK locally
flutter build apk --release \
  --target-platform android-arm64 \
  --split-per-abi \
  --obfuscate \
  --split-debug-info=build/app/outputs/symbols \
  --tree-shake-icons
```

## Project Structure

```text
lib/
  main.dart                         # App bootstrap & adaptive Light/Dark Material 3 root
  theme/wishy_theme.dart            # M3 ColorScheme, Bricolage Grotesque + Plus Jakarta Sans, 3-tier shapes & depth tokens
  l10n/wishy_strings.dart           # Bilingual English & Arabic (ar) string catalog
  models/                           # WishItem, BudgetConfig, PlanSchedule, McpEvent
  services/
    wish_planner_service.dart       # Explainable budget-splitting & multi-period calendar engine
    wishy_mcp_server.dart           # Built-in MCP JSON-RPC 2.0 HTTP + SSE server
    wishy_controller.dart           # Reactive ChangeNotifier store
    wishy_storage.dart              # Local SharedPreferences JSON persistence
  widgets/                          # Custom Wishy Duotone SVGs, TactileSurface, SculptedFloatingDock, TactileFab, M3 sheets
  screens/                          # OnboardingScreen, WishyShell, HomeScreen, WishesScreen, PlanScreen, YouMcpScreen
test/                               # Planner math, live HTTP MCP server, and Light/Dark UI widget tests
.github/workflows/android-apk.yml   # Automated test + smallest arm64-v8a APK CI & release pipeline
```
