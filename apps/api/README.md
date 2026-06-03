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

# 3. Bring up the local development database (MySQL in Docker)
#    See the "Local development DB" section below for details.
docker compose -f ../../infrastructure/docker/docker-compose.dev.yml up -d

# 4. Run migrations
php artisan migrate

# 5. Start the dev server
php artisan serve
```

Health check: `GET /up` (provided by Laravel).

### Local development DB

PetHaven targets MySQL in production (per CLAUDE.md). For local development, a Docker-Compose stack lives at [`infrastructure/docker/docker-compose.dev.yml`](../../infrastructure/docker/docker-compose.dev.yml):

```bash
# From the repo root:
docker compose -f infrastructure/docker/docker-compose.dev.yml up -d   # start
docker compose -f infrastructure/docker/docker-compose.dev.yml ps       # status
docker compose -f infrastructure/docker/docker-compose.dev.yml logs -f  # tail logs
docker compose -f infrastructure/docker/docker-compose.dev.yml down     # stop (preserves data)
docker compose -f infrastructure/docker/docker-compose.dev.yml down -v  # stop + wipe data
```

| Setting | Value | Notes |
|---------|-------|-------|
| Image    | `mysql:8.0` | pinned for stability |
| Host     | `127.0.0.1` | |
| **Port** | **`3307`**  | not `3306` — avoids clashing with host MySQL/MariaDB |
| Database | `pethaven`  | |
| Username | `pethaven`  | |
| Password | `secret`    | |
| Volume   | `pethaven_mysql_data` | named volume — survives container removal |

If port 3306 is free on your machine and you'd rather use it, edit `docker-compose.dev.yml` and your local `.env` to match.

> **Tests don't need this.** The test suite uses in-memory SQLite (configured in `phpunit.xml`). `php artisan test` runs against an empty :memory: DB regardless of whether MySQL is up.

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
├── Http/
│   ├── Controllers/
│   │   ├── Controller.php              ← base controller
│   │   └── Api/
│   │       └── UserController.php      ← example THIN controller
│   ├── Requests/
│   │   └── UpdateUserRequest.php       ← validation lives here, not in controllers
│   └── Resources/
│       └── UserResource.php            ← response shaping (hides password, etc.)
├── Models/
│   └── User.php                        ← Eloquent model
├── Providers/
│   ├── AppServiceProvider.php
│   └── RepositoryServiceProvider.php   ← interface → concrete bindings
├── Repositories/
│   ├── Contracts/
│   │   ├── RepositoryInterface.php     ← generic CRUD contract
│   │   └── UserRepositoryInterface.php ← per-aggregate query methods
│   ├── Eloquent/
│   │   └── EloquentUserRepository.php  ← concrete implementation
│   └── BaseRepository.php              ← default Eloquent implementation
└── Services/
    ├── BaseService.php                 ← base class for services
    └── UserService.php                 ← example business logic
```

### Worked example: User (Controller → Service → Repository)

The `User` aggregate is wired end-to-end as a reference. New aggregates (Pet, Post, Conversation, …) follow exactly the same shape.

**1. Repository contract** — what the rest of the app sees:

```16:25:apps/api/app/Repositories/Contracts/UserRepositoryInterface.php
interface UserRepositoryInterface extends RepositoryInterface
{
    public function findByEmail(string $email): ?User;
}
```

**2. Eloquent implementation** — the only place that touches the model:

```20:32:apps/api/app/Repositories/Eloquent/EloquentUserRepository.php
class EloquentUserRepository extends BaseRepository implements UserRepositoryInterface
{
    protected function model(): string
    {
        return User::class;
    }

    public function findByEmail(string $email): ?User
    {
        /** @var User|null $user */
        $user = $this->newQuery()->where('email', $email)->first();

        return $user;
    }
}
```

**3. Service** — business logic, transactions, future event dispatch:

```17:24:apps/api/app/Services/UserService.php
class UserService extends BaseService
{
    public function __construct(
        private readonly UserRepositoryInterface $users,
    ) {
    }
```

**4. Controller** — strictly HTTP transport, no logic:

```22:39:apps/api/app/Http/Controllers/Api/UserController.php
class UserController extends Controller
{
    public function __construct(
        private readonly UserService $users,
    ) {
    }

    public function show(int $user): UserResource
    {
        return new UserResource($this->users->getById($user));
    }

    public function update(UpdateUserRequest $request, int $user): UserResource
    {
        return new UserResource(
            $this->users->updateProfile($user, $request->validated()),
        );
    }
}
```

**5. Binding** — interface → concrete in `RepositoryServiceProvider::$bindings`:

```28:31:apps/api/app/Providers/RepositoryServiceProvider.php
    public array $bindings = [
        \App\Repositories\Contracts\UserRepositoryInterface::class
            => \App\Repositories\Eloquent\EloquentUserRepository::class,
    ];
```

**6. Routes** — namespaced under `/api/v1`:

```22:30:apps/api/routes/api.php
Route::prefix('v1')->group(function (): void {
    Route::get('users/{user}', [UserController::class, 'show'])
        ->whereNumber('user')
        ->name('users.show');

    Route::patch('users/{user}', [UserController::class, 'update'])
        ->whereNumber('user')
        ->name('users.update');
});
```

### Adding a new feature (recipe)

For **Pets**:

1. Migration + model: `app/Models/Pet.php`.
2. Contract: `app/Repositories/Contracts/PetRepositoryInterface.php` (extends `RepositoryInterface`).
3. Implementation: `app/Repositories/Eloquent/EloquentPetRepository.php`. Override `newQuery()` to enforce `organization_id` scoping (see Multi-tenancy below).
4. Bind in `RepositoryServiceProvider::$bindings`.
5. Service: `app/Services/PetService.php`.
6. FormRequest(s) for validation, Resource for response shape.
7. Thin controller in `app/Http/Controllers/Api/`.
8. Routes in `routes/api.php`.

### Multi-tenancy

CLAUDE.md mandates that **every business record carries `organization_id`**. Tenant isolation is enforced at three layers:

1. **Schema** — every business table has an `organization_id` FK with `cascadeOnDelete`.
2. **Resolution** — the `tenant` middleware figures out which org this request acts on, validates membership against the pivot table, and publishes the result via the request-scoped `TenantManager`.
3. **Scoping** — tenant-aware models use the `BelongsToTenant` trait, which adds a global query scope and auto-fills `organization_id` on insert.

#### Resolution: the `tenant` middleware

```php
// app/Http/Middleware/ResolveTenant.php
```

Resolution order on every request:

1. `X-Organization-ID: 42` request header (lets a single Sanctum token act on different orgs per request).
2. The authenticated user's `current_organization_id` column (the user's "active" org).

Membership is verified against the `organization_users` pivot — never trusted from the client. Failures:

| Condition | Status | Why |
|---|---|---|
| No header **and** no `current_organization_id` | `403 Forbidden` | "No organization context" — client should call switch-org first |
| Header set, user not a member | `403 Forbidden` | Indistinguishable from "org doesn't exist" — prevents tenant enumeration |
| Header set to non-numeric value | `400 Bad Request` | Malformed input |
| No `auth:sanctum` token | `401 Unauthorized` | Always pair `tenant` after `auth:sanctum` |

Apply via the `tenant` middleware alias (registered in `bootstrap/app.php`):

```php
Route::middleware(['auth:sanctum', 'tenant'])->group(function (): void {
    // every controller in here can rely on `app(TenantManager::class)->require()`
});
```

#### Scoping: the `BelongsToTenant` trait

For any aggregate that's owned by a tenant (Pet, Post, Conversation, Message, …):

```php
use App\Tenancy\BelongsToTenant;

class Pet extends Model
{
    use BelongsToTenant;
    // ... fillable, casts ...
}
```

The trait does two things automatically:

- **Filters reads.** Adds a global scope named `tenant` that appends `WHERE pets.organization_id = <current>` to every query. Out-of-tenant rows are simply invisible — `Pet::find(otherOrgPetId)` returns `null`, which `findOrFail` turns into a `404`. Bypass with `Pet::withoutGlobalScope('tenant')` for legitimate cross-tenant code (admin, background jobs).
- **Auto-fills `organization_id` on insert.** Calling `Pet::create(['name' => 'Rex'])` populates `organization_id` from the current tenant. If no tenant is resolved on the request and no `organization_id` is supplied, creation throws — fail loud, not silent leak.

If no tenant is resolved on the current request (artisan jobs, system code), the scope is a **no-op**. This makes the trait safe to use everywhere without breaking non-HTTP code paths.

#### Container bindings

```php
// app/Providers/RepositoryServiceProvider.php
public array $singletons = [
    \App\Tenancy\TenantManager::class => \App\Tenancy\TenantManager::class,
];
```

The TenantManager is bound as a singleton, but since Laravel's container is rebuilt per HTTP request, "singleton" here means "one per request" — there's no cross-request leakage.

#### Demo endpoint

```http
GET /api/v1/auth/me/organization
Authorization: Bearer <token>
X-Organization-ID: 42         # optional — overrides user.current_organization_id
```

Returns the resolved organization (with the user's `role` from the pivot). Useful for clients to confirm "which tenant am I currently acting on?" — and is exercised by the test suite to validate every middleware code path.

---

## Role-Based Access Control (RBAC)

CLAUDE.md mandates three rules:

> - Use permissions, not hardcoded roles
> - Enforce via middleware/policies
> - Never trust frontend authorization

PetHaven enforces all three:

### Schema

| Table | Purpose |
|---|---|
| `roles` | Four global roles (`owner`, `admin`, `vet`, `breeder`) |
| `permissions` | Six global permissions (`create_pet`, `update_pet`, `delete_pet`, `create_post`, `delete_post`, `manage_users`) |
| `role_permissions` | M:N mapping (composite primary key on both FKs, both `cascadeOnDelete`) |
| `organization_users.role_id` | FK → `roles.id`, **`restrictOnDelete`** (cascade would silently delete members when a role is removed) |

Seeded by [`RolesAndPermissionsSeeder`](database/seeders/RolesAndPermissionsSeeder.php) on every `php artisan migrate:fresh --seed` (and on every test run via `protected $seed = true` in the base TestCase).

### Permission matrix (current)

|  | `create_pet` | `update_pet` | `delete_pet` | `create_post` | `delete_post` | `manage_users` |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| `owner`   | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `admin`   | ✓ | ✓ | ✓ | ✓ | ✓ | ✓ |
| `vet`     | ✓ | ✓ |   | ✓ |   |   |
| `breeder` | ✓ | ✓ | ✓ | ✓ |   |   |

To change a role's permissions, edit `RolesAndPermissionsSeeder::ROLE_PERMISSIONS` and run `php artisan db:seed --class=RolesAndPermissionsSeeder` — `sync()` is used so the mapping converges to whatever the seeder declares.

### Permission resolution

`User::hasPermission(string $slug, ?Organization $org = null): bool` is the single decision point. It:

1. Uses the explicit `$org` argument if provided, else the tenant resolved by the `tenant` middleware.
2. Returns `false` if no tenant context is available (lets middleware decide the right HTTP status).
3. Looks up the user's role via `organization_users.role_id`, then the role's permissions.
4. **Memoizes per-request**, keyed by org id, so repeated checks in one request hit the DB once.

```php
// app/Models/User.php (excerpt)
public function hasPermission(string $permissionSlug, ?Organization $organization = null): bool
{
    $organization ??= app(TenantManager::class)->get();
    if ($organization === null) {
        return false;
    }
    // ... cached lookup of role.permissions ...
}
```

### Middleware: `permission:<slug>`

```php
Route::middleware(['auth:sanctum', 'tenant', 'permission:delete_pet'])
    ->delete('pets/{pet}', [PetController::class, 'destroy']);
```

Each invocation checks ONE permission. Stack the middleware to require multiple (AND semantics). Failure modes:

| Condition | HTTP | Notes |
|---|:---:|---|
| No bearer token | `401` | Stopped earlier by `auth:sanctum` |
| No tenant resolved | `403` | "Permission checks require a resolved tenant" — programmer error (forgot the `tenant` middleware) |
| User lacks the permission | `403` | "Missing permission: …" |

### Assigning roles

```http
POST /api/v1/organization/members
Authorization: Bearer <token>
X-Organization-ID: 42
Content-Type: application/json

{
  "user_id": 5,
  "role": "vet"
}
```

→ `201 Created`

```json
{
  "data": {
    "user": { "id": 5, "name": "...", "email": "..." },
    "role": "vet"
  }
}
```

The endpoint is gated by `permission:manage_users` and the org is read from the resolved tenant (never from URL/body — CLAUDE.md "Never trust frontend authorization").

Behaviour:

- **Idempotent** by `(organization, user)`: re-posting with a different role is treated as a role change (single membership row).
- **Validation:** `user_id` must exist in `users`; `role` must exist in `roles`.
- **Service layer:** `MembershipService::attach()` / `changeRole()` / `detach()`. Future events (`MemberAdded`, `MemberRoleChanged`) plug in here.

---

## Configuration

All environment variables live in `.env` (template: `.env.example`). Notable groups:

| Group        | Variables                                                       |
|--------------|------------------------------------------------------------------|
| Database     | `DB_CONNECTION=mysql`, `DB_HOST`, `DB_PORT`, `DB_DATABASE`, …    |
| Redis        | `REDIS_HOST`, `REDIS_PORT`, `REDIS_PASSWORD`, `REDIS_DB`         |
| Stripe       | `STRIPE_KEY`, `STRIPE_SECRET`, `STRIPE_WEBHOOK_SECRET`           |
| Broadcasting | `BROADCAST_CONNECTION`, `REVERB_*`, `PUSHER_*` (real-time chat) |

In Kubernetes, these are overridden via `ConfigMap` (non-secret) and `Secret` (secret) — never bake them into images.

---

## Authentication

Token-based authentication via [Laravel Sanctum](https://laravel.com/docs/sanctum). Mobile / SPA clients authenticate with a `Bearer` token returned at register/login time.

### Endpoints

| Method | Path                  | Auth          | Throttle  | Purpose                       |
|--------|-----------------------|---------------|-----------|-------------------------------|
| POST   | `/api/v1/auth/register` | public        | `auth` (6/min) | Create user + issue token     |
| POST   | `/api/v1/auth/login`    | public        | `auth` (6/min) | Verify creds + issue token    |
| POST   | `/api/v1/auth/logout`   | `auth:sanctum` | —         | Revoke the current token      |
| GET    | `/api/v1/auth/me`       | `auth:sanctum` | —         | Return the authenticated user |

### Register

```http
POST /api/v1/auth/register
Content-Type: application/json
Accept: application/json

{
  "name": "Joseph Doe",
  "email": "joseph@example.com",
  "password": "super-secret-pw",
  "password_confirmation": "super-secret-pw",
  "device_name": "flutter-app"
}
```

→ `201 Created`

```json
{
  "data": {
    "user": { "id": 1, "name": "Joseph Doe", "email": "joseph@example.com", ... },
    "token": "1|XXXXXXXXXXXXXXXXXX",
    "token_type": "Bearer"
  }
}
```

### Login

Same shape as register minus `name` and `password_confirmation`. Returns the same envelope.

### Authenticated requests

```http
GET /api/v1/auth/me
Authorization: Bearer 1|XXXXXXXXXXXXXXXXXX
Accept: application/json
```

### Security properties (per CLAUDE.md)

- **Validation** lives in `FormRequest`s, not controllers (`RegisterRequest`, `LoginRequest`).
- **Passwords** are hashed via the User model's `password => 'hashed'` cast — never stored plain.
- **Tokens** are stored hashed (Sanctum default) so a DB compromise doesn't yield usable tokens.
- **Account enumeration** is prevented: login failures return the same generic `email` validation error whether the address exists or not.
- **Rate limiting** on `/auth/register` and `/auth/login`: 6/min keyed by email + IP, defined in `AppServiceProvider::configureRateLimiters()`.
- **Logout revokes only the current token** (other devices stay logged in); `AuthService::logoutAllDevices()` is available for forced re-auth (e.g. after a password change).
- **No business logic in controllers**: the controller only translates HTTP ⇄ `AuthService` calls.

### Layered structure

```
HTTP request
   │
   ▼
AuthController            (HTTP transport only)
   │   ├── RegisterRequest / LoginRequest    (validation)
   │   └── AuthResource                      (response shape)
   │
   ▼
AuthService               (token issuance, brute-force-safe login,
   │                       transaction wrapping, future events)
   │
   ▼
UserService               (registration: transaction + future events)
   │
   ▼
UserRepositoryInterface   (Eloquent implementation behind the contract)
   │
   ▼
User (Eloquent)           (HasApiTokens, password cast)
```

---

## Pets

The first real tenant-owned aggregate. Demonstrates the full stack working together: Sanctum auth → tenant resolution → RBAC → repository/service/controller.

### Schema (`pets` table)

| Column            | Type        | Notes                                               |
|-------------------|-------------|-----------------------------------------------------|
| `id`              | bigint      | PK                                                  |
| `organization_id` | FK → orgs   | `cascadeOnDelete` — auto-filled by `BelongsToTenant` |
| `owner_user_id`   | FK → users  | `cascadeOnDelete` — defaults to acting user         |
| `name`            | string(120) | required                                            |
| `species`         | string(32)  | enum: dog, cat, bird, rabbit, reptile, fish, other  |
| `breed`           | string(120) | nullable                                            |
| `date_of_birth`   | date        | nullable, must be ≤ today                           |
| `sex`             | string(16)  | enum: male, female, unknown — defaults to `unknown` |
| `photo_url`       | string(1024)| nullable, validated as URL                          |
| `notes`           | text        | nullable, max 5000 chars                            |
| `deleted_at`      | timestamp   | soft deletes (recoverable)                          |

`species` and `sex` are enforced **application-side** via `App\Enums\PetSpecies` and `App\Enums\PetSex` (CLAUDE.md > DATABASE RULES: "No business logic in DB"). Adding a species is a one-line PHP change rather than a migration.

### Endpoints

All routes require `auth:sanctum` + `tenant`. Writes are gated by per-verb permissions from CLAUDE.md > RBAC.

| Method | Path                       | Permission     | Notes                                       |
|--------|----------------------------|----------------|---------------------------------------------|
| GET    | `/api/v1/pets`             | —              | Paginated, scoped to current tenant         |
| GET    | `/api/v1/pets/{pet}`       | —              | 404 if pet lives in another tenant          |
| POST   | `/api/v1/pets`             | `create_pet`   | `owner_user_id` defaults to acting user     |
| PATCH  | `/api/v1/pets/{pet}`       | `update_pet`   | Can transfer ownership to another member    |
| DELETE | `/api/v1/pets/{pet}`       | `delete_pet`   | Soft delete (sets `deleted_at`), returns 204 |

Reads are open to **any tenant member**: CLAUDE.md does not define a `view_pet` permission, so listing/viewing is implicit for org members.

### Create example

```http
POST /api/v1/pets
Authorization: Bearer 1|XXXXXXXXXXXXX
X-Organization-ID: 42
Content-Type: application/json

{
  "name": "Mochi",
  "species": "cat",
  "breed": "Ragdoll",
  "date_of_birth": "2022-03-15",
  "sex": "female"
}
```

→ `201 Created`

```json
{
  "data": {
    "id": 7,
    "organization_id": 42,
    "owner_user_id": 1,
    "name": "Mochi",
    "species": "cat",
    "breed": "Ragdoll",
    "date_of_birth": "2022-03-15",
    "sex": "female",
    "photo_url": null,
    "notes": null,
    "created_at": "2026-05-04T14:42:00+00:00",
    "updated_at": "2026-05-04T14:42:00+00:00"
  }
}
```

### Tenant isolation guarantees

- `BelongsToTenant` adds a global query scope filtering every read by `organization_id`.
- The same trait auto-fills `organization_id` on insert from the resolved tenant — clients **cannot** spoof it via the request body (the FormRequest also strips it from `validated()`).
- Cross-tenant reads/updates/deletes return `404 Not Found` (the row is invisible to the query, so `findOrFail` raises `ModelNotFoundException`). The same indistinguishable-not-found semantics protect against tenant enumeration.
- Verified end-to-end by `tests/Feature/Pet/PetTenantIsolationTest.php`.

### Layered structure

```
HTTP request
   │
   ▼
PetController                (HTTP transport only — apiResource verbs)
   │   ├── StorePetRequest / UpdatePetRequest   (validation,
   │   │                                          tenant-scoped owner check)
   │   └── PetResource                           (response shape, enum → string)
   │
   ▼
PetService                   (defaults owner = acting user, transactional
   │                          create, future PetCreated event)
   │
   ▼
PetRepositoryInterface       (Eloquent impl; tenant scoping inherited
   │                          from BelongsToTenant — no override needed)
   │
   ▼
Pet (Eloquent)               (BelongsToTenant, SoftDeletes, enum casts)
```

---

## Posts + Comments (community feed)

Posts are tenant-scoped community-feed entries; comments live nested under them. Both reuse the same `BelongsToTenant` trait, the same auth/tenant middleware stack, and the same Controller → Service → Repository layering as Pets.

### Schema

`posts`:
| Column            | Type        | Notes                                    |
|-------------------|-------------|------------------------------------------|
| `id`              | bigint      | PK                                       |
| `organization_id` | FK → orgs   | `cascadeOnDelete`, auto-filled by trait  |
| `author_user_id`  | FK → users  | `cascadeOnDelete`, set server-side       |
| `title`           | string(200) | nullable                                 |
| `body`            | text        | required, max 10 000 chars               |
| `deleted_at`      | timestamp   | soft deletes                             |

`comments`:
| Column            | Type        | Notes                                    |
|-------------------|-------------|------------------------------------------|
| `id`              | bigint      | PK                                       |
| `organization_id` | FK → orgs   | `cascadeOnDelete`, auto-filled by trait  |
| `post_id`         | FK → posts  | `cascadeOnDelete`                        |
| `author_user_id`  | FK → users  | `cascadeOnDelete`, set server-side       |
| `body`            | text        | required, max 5 000 chars                |
| `deleted_at`      | timestamp   | soft deletes                             |

`organization_id` on `comments` is denormalized — it could be derived from `posts.organization_id` — so the `BelongsToTenant` trait can scope every comment query without joining `posts`. CLAUDE.md is explicit: **"ALL business data must include `organization_id`."**

### Endpoints

All routes require `auth:sanctum` + `tenant`. Writes are gated by CLAUDE.md > RBAC permissions.

| Method | Path                                         | Permission     | Notes                                          |
|--------|----------------------------------------------|----------------|------------------------------------------------|
| GET    | `/api/v1/posts`                              | —              | Paginated, tenant-scoped                       |
| GET    | `/api/v1/posts/{post}`                       | —              | 404 across tenants                             |
| POST   | `/api/v1/posts`                              | `create_post`  | `author_user_id` set server-side               |
| DELETE | `/api/v1/posts/{post}`                       | `delete_post`  | Soft delete, returns 204                       |
| GET    | `/api/v1/posts/{post}/comments`              | —              | Paginated, scoped to URL post                  |
| POST   | `/api/v1/posts/{post}/comments`              | `create_post`  | Symmetric with creating posts                  |
| DELETE | `/api/v1/posts/{post}/comments/{comment}`    | `delete_post`  | Verifies comment belongs to URL post           |

### Deliberate omissions

- **No `PATCH /posts/{post}` or `PATCH /comments/{c}` endpoint.** CLAUDE.md > RBAC defines `create_post` and `delete_post` only — no `update_post`. Posts and comments are write-once + delete (Twitter-style). Edit history is a future ticket and will need its own permission slug + migration for audit trail.
- **Comments share `create_post` / `delete_post` permissions with posts.** CLAUDE.md does not define separate `create_comment` / `delete_comment` permissions. If finer granularity is needed later, splitting these is a permission-seeder change plus a one-line route middleware swap.
- **Author self-delete is not yet wired.** Right now `delete_post` is the only path to remove a post or comment, regardless of authorship. With only the four seeded roles, this means vets and breeders cannot delete even their own posts. The fix is a Laravel Policy combining `User::hasPermission('delete_post')` ∨ `$post->author_user_id === $user->id` — deferred to the Policies ticket.

### Cross-resource integrity (URL tampering)

Comments are nested under posts in both URL and data model. The service verifies the relationship explicitly:

```php
public function deleteForPost(int $postId, int $commentId): bool
{
    $this->posts->findOrFail($postId);          // 404 if post not in tenant
    $comment = $this->comments->findOrFail($commentId);

    if ($comment->post_id !== $postId) {
        throw (new ModelNotFoundException())->setModel(Comment::class, [$commentId]);
    }

    return $this->comments->delete($commentId);
}
```

So `DELETE /posts/1/comments/{c}` where comment `c` belongs to post `2` returns `404 Not Found`, not `204`. Verified by `tests/Feature/Comment/CommentCrudTest::test_destroy_returns_404_when_comment_belongs_to_a_different_post`.

### Layered structure

```
HTTP request
   │
   ▼
PostController / CommentController       (HTTP transport only)
   │   ├── Store{Post,Comment}Request    (validation; server sets author + tenant)
   │   └── {Post,Comment}Resource        (response shape)
   │
   ▼
PostService / CommentService             (server-set authorship, transactional
   │                                      writes, parent-post existence checks,
   │                                      URL-tampering 404 for nested deletes,
   │                                      future PostCreated event)
   │
   ▼
PostRepositoryInterface                  (Eloquent impl, tenant-scoped)
CommentRepositoryInterface               (Eloquent impl + paginateForPost)
   │
   ▼
Post / Comment (Eloquent)                (BelongsToTenant, SoftDeletes,
                                          relations: author, post, comments)
```

---

## Chat

Tenant-scoped real-time chat is backed by conversations, participants, messages, and a broadcast event.

### Schema

`conversations`:

| Column | Notes |
|--------|-------|
| `organization_id` | Tenant root; cascade delete |
| `created_by_user_id` | Acting user who started the conversation |

`conversation_participants`:

| Column | Notes |
|--------|-------|
| `organization_id` | Included per multi-tenancy rule |
| `conversation_id` | FK to conversation |
| `user_id` | FK to user |
| `last_read_at` | Nullable; read receipts are future UI work |

`messages`:

| Column | Notes |
|--------|-------|
| `organization_id` | Tenant root; cascade delete |
| `conversation_id` | FK to conversation |
| `sender_user_id` | Acting user; never accepted from client |
| `body` | Required, max 5 000 chars |
| `sent_at` | Message timestamp |

### Endpoints

All routes require `auth:sanctum` + `tenant`.

| Method | Path | Notes |
|--------|------|-------|
| GET | `/api/v1/conversations` | Paginated conversations where the current user is a participant |
| POST | `/api/v1/conversations` | Creates a conversation; accepts `participant_user_ids` and optional `initial_message` |
| GET | `/api/v1/conversations/{conversation}/messages` | Paginated messages for participant only |
| POST | `/api/v1/conversations/{conversation}/messages` | Sends a message and broadcasts `message.sent` |

### Broadcasting

Local real-time chat uses Laravel Reverb (`BROADCAST_CONNECTION=reverb`).

Start the WebSocket server:

```bash
php artisan reverb:start --host=0.0.0.0 --port=8080
```

`App\Events\MessageSent` broadcasts immediately on:

```text
private-conversation.{conversation_id}
```

Payload:

```json
{
  "message": {
    "id": 1,
    "conversation_id": 1,
    "sender_user_id": 1,
    "body": "Hello",
    "sent_at": "2026-06-04T00:00:00+00:00"
  }
}
```

Channel auth is defined in `routes/channels.php` and allows only conversation participants.
`/broadcasting/auth` is registered with `api` + `auth:sanctum`, so mobile/web clients authenticate private channels with the same Bearer token used by the REST API.

---

## What's intentionally **not** here yet

The following are deferred to dedicated tickets:

- Email verification (`MustVerifyEmail`)
- Password reset flow
- Laravel Policies (the permission middleware is in place; row-level rules — author self-delete on posts/comments, "only owners can transfer pet ownership", etc. — are not yet wired up)
- Edit endpoints for posts and comments (need a new `update_post` permission and migrations for edit history)
- Stripe billing integration
- AI service client
- Remaining domain aggregates (`pet_health_records`, `subscriptions`, `plans`)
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
