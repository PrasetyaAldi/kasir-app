# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Flutter-based Point of Sale (Kasir) application. All development is done **entirely inside Docker** — no Flutter, Dart, or Android/iOS SDK installed on the host machine.

---

## Docker-Based Development

All Flutter commands must be run inside the Docker container. Never run `flutter` or `dart` directly on the host.

### Initial Setup

```bash
# Build the Docker image
docker compose build

# Start the dev environment
docker compose up -d

# Enter the container shell
docker compose exec app bash
```

### Common Flutter Commands (run inside container)

```bash
# Get dependencies
docker compose exec app flutter pub get

# Run the app (web, for browser-based testing)
docker compose exec app flutter run -d web-server --web-port 4000 --web-hostname 0.0.0.0

# Build APK (debug - fast, no signing needed)
docker-compose exec app flutter build apk --debug --dart-define-from-file=.env.json

# Build APK (release - arm64 only, ~37MB)
# NOTE: requires Docker Desktop memory ≥ 4GB; kill background Kotlin daemons first if OOM occurs
docker-compose exec app flutter build apk --release --dart-define-from-file=.env.json --target-platform android-arm64

# Output: build/app/outputs/flutter-apk/app-release.apk

# Build web
docker compose exec app flutter build web

# Run all tests
docker compose exec app flutter test

# Run a single test file
docker compose exec app flutter test test/path/to/test_file.dart

# Analyze code
docker compose exec app flutter analyze

# Format code
docker compose exec app dart format lib/
```

### Docker Compose Structure

The project uses `docker-compose.yml` with a service named `app` based on `ghcr.io/cirruslabs/flutter`. Port `4000` (web) is exposed to the host.

---

## Project Architecture

```
kasir-app/
├── lib/
│   ├── main.dart              # App entry point
│   ├── app.dart               # Root widget & routing
│   ├── core/                  # Shared utilities, constants, theme
│   │   ├── theme/             # Material theme config (colors, typography)
│   │   └── utils/
│   ├── features/              # Feature-first folder structure
│   │   ├── auth/              # Login/session management
│   │   ├── products/          # Product catalog & management
│   │   ├── cart/              # Cart state & logic
│   │   ├── transactions/      # Checkout & transaction history
│   │   └── reports/           # Sales reports & analytics
│   └── shared/                # Reusable widgets & services
├── test/                      # Mirrors lib/ structure
├── Dockerfile
├── docker-compose.yml
└── pubspec.yaml
```

### State Management

Uses **Riverpod** (or **BLoC** — keep consistent with whatever is chosen at project start). Each feature has its own provider/bloc files co-located within the feature folder.

### Navigation

Uses **GoRouter** for declarative routing. Routes are defined in `lib/app.dart`.

---

## Google Stitch MCP Setup

Google Stitch adalah design tool dari Google. MCP server `stitch-mcp` menjembatani Stitch ke Claude Code — tidak perlu API key, cukup login sekali via Google.

### Prerequisites

Node.js harus terinstall di host (bukan di Docker). Cek dengan:
```bash
node -v   # minimal v18
npx -v
```

### Konfigurasi MCP

Konfigurasi sudah ada di `.claude/settings.json`:

```json
{
  "mcpServers": {
    "google-stitch": {
      "command": "npx",
      "args": ["-y", "stitch-mcp"]
    }
  }
}
```

Restart Claude Code setelah konfigurasi. MCP akan meminta login Google saat pertama kali digunakan.

### Tools yang tersedia setelah connect

| Tool | Fungsi |
|---|---|
| `list_projects` | Melihat semua project & screen di Stitch |
| `fetch_screen_code` | Mengambil kode HTML/frontend dari sebuah screen |
| `fetch_screen_image` | Mengambil screenshot screen sebagai base64 |
| `generate_screen_from_text` | Generate screen baru dari deskripsi teks |
| `extract_design_context` | Ekstrak Design DNA (fonts, colors, layout) |

### Contoh penggunaan

```
Ambil design screen checkout dari Stitch project kasir, lalu implementasikan sebagai Flutter widget
```

### Design-to-Flutter Conventions

- Stitch color tokens → `lib/core/theme/app_colors.dart`
- Stitch text styles → `lib/core/theme/app_text_styles.dart`
- Stitch components → `lib/shared/widgets/`
- Feature-specific screens → `lib/features/<feature>/presentation/screens/`

### Design-to-Flutter Conventions

- Stitch color tokens → `lib/core/theme/app_colors.dart`
- Stitch text styles → `lib/core/theme/app_text_styles.dart`
- Stitch components → `lib/shared/widgets/`
- Feature-specific screens → `lib/features/<feature>/presentation/screens/`

---

## Key Dependencies (pubspec.yaml)

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `go_router` | Navigation |
| `drift` or `sqflite` | Local database (transaction storage) |
| `pdf` | Receipt generation |
| `intl` | Currency & date formatting (IDR locale) |

---

## Dockerfile Reference

The `Dockerfile` is based on:
```dockerfile
FROM ghcr.io/cirruslabs/flutter:stable
```

It copies the project, runs `flutter pub get`, and exposes port 4000 for web preview. The `docker-compose.yml` mounts the project directory as a volume so code changes reflect immediately without rebuilding the image.
