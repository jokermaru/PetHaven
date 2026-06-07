# PetHaven

PetHaven is a multi-tenant, health-first SaaS platform for pet owners, veterinarians, and breeders.

This monorepo currently contains:

- `apps/api` — Laravel API Gateway / Core API
- `apps/mobile` — Flutter mobile/web app
- `infrastructure/docker` — local Docker services

## Requirements

- PHP 8.2+ (PHP 8.5 currently works with the local compatibility patch)
- Composer
- Docker Desktop
- Flutter 3.44+
- Dart 3.12+
- MySQL client tooling is optional; MySQL runs through Docker

Recommended local Flutter path if installed manually:

```bash
export PATH="$PATH:/Users/jokermaru/development/flutter/bin"
```

## Local Account

The default seeder creates this local admin account:

```text
Email: admin@pethaven.test
Password: password123
Role: admin
Organization: PetHaven Demo
```
```text
Email: demo@pethaven.test
Password: password123
Role: admin
Organization: PetHaven Demo
```

The admin user is seeded by `apps/api/database/seeders/LocalAdminSeeder.php`.

## 1. Start Infrastructure

From the repository root:

```bash
docker compose -f infrastructure/docker/docker-compose.dev.yml up -d
```

This starts local MySQL:

```text
Host: 127.0.0.1
Port: 3307
Database: pethaven
Username: pethaven
Password: secret
```

Verify containers:

```bash
docker ps
```

## 2. Configure and Start the Laravel API

```bash
cd apps/api
composer install
cp .env.example .env
php artisan key:generate
```

Confirm these values in `apps/api/.env`:

```env
APP_URL=http://localhost:8000
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3307
DB_DATABASE=pethaven
DB_USERNAME=pethaven
DB_PASSWORD=secret
```

Run migrations and seed required data:

```bash
php artisan migrate --seed
php artisan storage:link
```

`storage:link` exposes uploaded avatars and pet photos at `/storage/...`.

For a fully clean local database:

```bash
php artisan migrate:fresh --seed
```

The seed step creates:

- RBAC roles and permissions
- `PetHaven Demo` organization
- `admin@pethaven.test` admin user
- Admin membership in the demo organization

Start the API:

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

Use `0.0.0.0` so Flutter web, emulators, and physical devices can reach the API through your machine IP.

Start the WebSocket server in a second terminal:

```bash
cd apps/api
php artisan reverb:start --host=0.0.0.0 --port=8080
```

Reverb powers real-time chat broadcasts on private `conversation.{id}` channels.

Verify API health:

```bash
curl http://localhost:8000/up
```

Verify admin login:

```bash
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Accept: application/json" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@pethaven.test",
    "password": "password123",
    "device_name": "local"
  }'
```

## 3. Configure and Start Flutter

```bash
cd apps/mobile
flutter pub get
cp .env.example .env
```

Set `API_BASE_URL` and Reverb values in `apps/mobile/.env`.

Use one of these values:

```env
# Chrome or iOS simulator on the same Mac
API_BASE_URL=http://localhost:8000/api/v1
BROADCAST_AUTH_URL=http://localhost:8000/broadcasting/auth
REVERB_HOST=localhost

# Android emulator
API_BASE_URL=http://10.0.2.2:8000/api/v1
BROADCAST_AUTH_URL=http://10.0.2.2:8000/broadcasting/auth
REVERB_HOST=10.0.2.2

# Physical device on the same Wi-Fi
API_BASE_URL=http://<your-mac-lan-ip>:8000/api/v1
BROADCAST_AUTH_URL=http://<your-mac-lan-ip>:8000/broadcasting/auth
REVERB_HOST=<your-mac-lan-ip>

REVERB_APP_KEY=pethaven-local-key
REVERB_PORT=8080
REVERB_SCHEME=http
```

Find your Mac LAN IP:

```bash
ipconfig getifaddr en0
```

Example:

```env
API_BASE_URL=http://192.168.8.39:8000/api/v1
BROADCAST_AUTH_URL=http://192.168.8.39:8000/broadcasting/auth
REVERB_HOST=192.168.8.39
```

Run Riverpod code generation after dependency install or provider changes:

```bash
dart run build_runner build
```

Start Flutter:

```bash
flutter run
```

For Chrome:

```bash
flutter run -d chrome
```

After changing `.env`, use hot restart (`R` in the Flutter terminal), not hot reload, because `.env` is loaded during app startup.

## 4. Login in Flutter

Use:

```text
Email: admin@pethaven.test
Password: password123
```

The Flutter login screen calls:

```text
POST /api/v1/auth/login
```

On success, the app stores the Sanctum token with `flutter_secure_storage` and sends it as:

```text
Authorization: Bearer <token>
```

## Common Issues

### `net::ERR_CONNECTION_REFUSED`

The API is not reachable at the URL in `apps/mobile/.env`.

Check:

```bash
curl http://localhost:8000/up
curl http://<your-mac-lan-ip>:8000/up
```

If LAN IP fails, restart API with:

```bash
php artisan serve --host=0.0.0.0 --port=8000
```

### Flutter still uses the old API URL

Press `R` in the Flutter terminal for hot restart.

### Android emulator cannot reach `localhost`

Use:

```env
API_BASE_URL=http://10.0.2.2:8000/api/v1
```

### API returns `Unauthenticated`

Login first. Protected routes require a Sanctum Bearer token.

Tenant-scoped API routes also require a resolved organization. The seeded admin has `current_organization_id` set to `PetHaven Demo`.

## Quality Checks

API:

```bash
cd apps/api
php artisan test
```

Flutter:

```bash
cd apps/mobile
flutter analyze
flutter test
```
