# PetHaven Mobile

Health-first SaaS mobile app for pet owners, veterinarians, and breeders. Part of the PetHaven monorepo (`apps/mobile`).

---

## About

PetHaven Mobile is the Flutter frontend for the PetHaven platform. It connects to the Laravel API Gateway (`apps/api`) and provides:

- Pet profile management (create, view, update, delete)
- Community feed (posts and comments)
- Real-time chat over Laravel Reverb
- AI-powered pet health insights (planned)
- Subscription and billing management via Stripe (planned)

---

## Tech Stack

| Area | Technology |
|------|-----------|
| Framework | Flutter 3.44+ |
| Language | Dart 3.12+ |
| UI | Material 3 |
| State management | Riverpod 3 (`flutter_riverpod`, `riverpod_annotation`) |
| Navigation | go_router 17 |
| HTTP client | Dio 5 |
| WebSocket client | web_socket_channel |
| Environment config | flutter_dotenv |
| Secure token storage | flutter_secure_storage |
| Code generation | riverpod_generator + build_runner |

---

## Architecture

Clean architecture with four layers:

```
lib/
├── core/
│   ├── constants/       API and app-wide constants
│   ├── errors/          Sealed failure types (Server, Network, Auth, Cache)
│   ├── network/         Dio ApiClient + Riverpod provider
│   ├── theme/           Material 3 light/dark themes
│   └── utils/           Result<T> type, GoRouter definition
│
├── data/
│   ├── models/          JSON-serializable model classes
│   └── repositories/    Concrete repository implementations
│
├── domain/
│   ├── entities/        Pure Dart entity classes
│   ├── repositories/    Abstract repository interfaces
│   └── usecases/        Single-responsibility use case classes
│
└── presentation/
    ├── pages/           UI pages (auth, home, discover, community, profile)
    ├── providers/       Riverpod notifiers and providers
    └── widgets/         Shared widgets (bottom nav bar scaffold)
```

Navigation uses `go_router` routes with a shared `IndexedStack` bottom navigation:
**Home · Discover · Community · Profile**

---

## Theme and Color Palette

The app-wide Material 3 theme is defined in:

```text
lib/core/theme/app_theme.dart
```

Current palette:

| Token | Hex | Usage |
|-------|-----|-------|
| Primary | `#2E8B7D` | Main buttons, focused controls, selected navigation |
| Secondary | `#6EC6B8` | Supporting highlights and containers |
| Accent | `#F4A261` | Warm emphasis color |
| Background | `#FAFAFA` | Default page background |
| Surface | `#FFFFFF` | Cards, sheets, input surfaces |
| Text | `#1F2937` | Main light-theme text |

To change the color theme later:

1. Open `lib/core/theme/app_theme.dart`.
2. Update the color constants at the top of `AppTheme`:

```dart
static const primary = Color(0xFF2E8B7D);
static const secondary = Color(0xFF6EC6B8);
static const accent = Color(0xFFF4A261);
static const background = Color(0xFFFAFAFA);
static const surface = Color(0xFFFFFFFF);
static const text = Color(0xFF1F2937);
```

3. Run:

```bash
dart format lib/core/theme/app_theme.dart
flutter analyze
flutter test
```

---

## Requirements

| Requirement | Minimum version |
|-------------|----------------|
| Flutter SDK | 3.44.0 |
| Dart SDK | 3.12.0 |
| Android | API 21 (Android 5.0) |
| iOS | 14.0 |
| PetHaven API | Running at the URL set in `.env` |

**Install Flutter** (if not already installed):

```bash
# macOS via Homebrew
brew install --cask flutter

# or clone directly
git clone https://github.com/flutter/flutter.git -b stable ~/development/flutter
export PATH="$PATH:$HOME/development/flutter/bin"
```

Verify installation:

```bash
flutter doctor
```

---

## Setup

### 1. Install dependencies

```bash
cd apps/mobile
flutter pub get
```

### 2. Configure environment

```bash
cp .env.example .env
```

Edit `.env` and set the API and Reverb URLs:

```env
API_BASE_URL=http://localhost:8000/api/v1
BROADCAST_AUTH_URL=http://localhost:8000/broadcasting/auth
REVERB_APP_KEY=pethaven-local-key
REVERB_HOST=localhost
REVERB_PORT=8080
REVERB_SCHEME=http
```

> For Android emulators use `10.0.2.2` for API/Reverb hosts.  
> For physical devices use your machine's LAN IP, e.g. `192.168.1.x`.

### 3. Run code generation

Required after any change to files annotated with `@riverpod`:

```bash
dart run build_runner build
```

For watch mode during development:

```bash
dart run build_runner watch
```

---

## Running the App

### Development

```bash
flutter run
```

Select a target when prompted, or pass a device ID:

```bash
flutter run -d <device-id>    # specific device
flutter run -d chrome         # web
flutter run -d macos          # macOS desktop
```

List connected devices:

```bash
flutter devices
```

### Build

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (requires macOS + Xcode)
flutter build ios --release

# Web
flutter build web --release
```

---

## Testing

```bash
# Run all tests
flutter test

# With coverage
flutter test --coverage
```

---

## Code Quality

```bash
# Static analysis
flutter analyze

# Format code
dart format lib/
```

---

## Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `API_BASE_URL` | PetHaven API base URL | `http://localhost/api/v1` |

The `.env` file is bundled as a Flutter asset (see `pubspec.yaml → assets`). Never commit secrets to version control; `.env` is in `.gitignore`.
