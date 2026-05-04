# PetHaven API

Laravel 11 API Gateway / Core Service for the PetHaven SaaS platform.

This is **`apps/api`** in the PetHaven monorepo — see the root [`CLAUDE.md`](../../CLAUDE.md) for the full engineering charter.

---

## Stack

- PHP 8.2+
- Laravel 11
- MySQL 8 (canonical store)
- Redis (cache, queues, pub/sub — wired in `.env`, switched on later)
- Stripe (billing, webhook-driven)
- Designed for Docker + Kubernetes deployment

---

## Getting Started

```bash
# 1. Install dependencies
composer install

# 2. Configure environment
cp .env.example .env
php artisan key:generate

# 3. Update DB credentials in .env (DB_DATABASE, DB_USERNAME, DB_PASSWORD)

# 4. Create the database, then run migrations
php artisan migrate

# 5. Start the dev server
php artisan serve
```

Health check: `GET /up` (provided by Laravel).

---

## Architecture: Controller → Service → Repository → Model

The API follows a strict layered architecture so business logic stays out of controllers (per CLAUDE.md):

```
HTTP Request
    │
    ▼
Controller        ──── translates HTTP ⇄ application calls only
    │
    ▼
Service           ──── business logic, orchestration, events
    │
    ▼
Repository        ──── data access, tenant scoping, queries
    │
    ▼
Eloquent Model    ──── persistence
```

### Folder layout

```
app/
├── Http/                     Controllers, requests, middleware
├── Models/                   Eloquent models
├── Providers/
│   ├── AppServiceProvider.php
│   └── RepositoryServiceProvider.php   ← interface → concrete bindings
├── Repositories/
│   ├── Contracts/
│   │   └── RepositoryInterface.php     ← generic CRUD contract
│   ├── Eloquent/                       ← concrete repositories live here
│   └── BaseRepository.php              ← default Eloquent implementation
└── Services/
    ├── Contracts/                      ← optional service interfaces
    └── BaseService.php                 ← base class for services
```

### Adding a new feature

For example, adding **Pets**:

1. Create the migration and Eloquent model: `app/Models/Pet.php`.
2. Define a contract: `app/Repositories/Contracts/PetRepositoryInterface.php` (extends `RepositoryInterface`).
3. Implement it: `app/Repositories/Eloquent/EloquentPetRepository.php` (extends `BaseRepository`, returns `Pet::class` from `model()`).
4. Bind interface → implementation in `RepositoryServiceProvider::$bindings`.
5. Create the service: `app/Services/PetService.php` (extends `BaseService`, type-hints `PetRepositoryInterface`).
6. Inject the service into the controller; the controller only validates input and shapes responses.

### Multi-tenancy

CLAUDE.md mandates that **every business record carries `organization_id`**. Concrete repositories enforce this by overriding `BaseRepository::newQuery()`:

```php
protected function newQuery(): Builder
{
    return parent::newQuery()
        ->where('organization_id', auth()->user()->current_organization_id);
}
```

This guarantees tenant isolation at the data-access layer — services and controllers cannot accidentally leak data across tenants.

---

## Configuration

All environment variables live in `.env` (template: `.env.example`). Notable groups:

| Group        | Variables                                                       |
|--------------|------------------------------------------------------------------|
| Database     | `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, …    |
| Redis        | `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD`, `REDIS_DB`         |
| Stripe       | `STRIPE_KEY`, `STRIPE_SECRET`, `STRIPE_WEBHOOK_SECRET`           |
| Broadcasting | `PUSHER_APP_*` (real-time chat — Laravel WebSockets / Pusher)    |

In Kubernetes, these are overridden via `ConfigMap` (non-secret) and `Secret` (secret) — never bake them into images.

---

## What's intentionally **not** here yet

Per the current ticket scope, this scaffold contains only the foundation. The following are deferred to dedicated tickets:

- Auth / users / organizations migrations and models
- RBAC permissions and policies
- Stripe billing integration
- WebSocket / chat plumbing
- AI service client
- Per-domain repositories and services (Pet, Post, Conversation, …)
- Docker / Kubernetes manifests (live in `infrastructure/`)

---

## Testing

```bash
php artisan test
```

PHPUnit 11 is preinstalled. New repositories should be covered with feature tests against an in-memory SQLite or a dedicated MySQL test database.

---

## Conventions (summary)

- **No business logic in controllers.** Controllers ≤ ~20 lines per action.
- **No Eloquent in services.** Services depend on repository contracts.
- **No hardcoded role checks.** Use permissions and policies.
- **No frontend trust.** Validate everything server-side.
- **No hardcoded URLs/configs.** Everything via `config()` / `.env`.

See the root `CLAUDE.md` for the full list.
