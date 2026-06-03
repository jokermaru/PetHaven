# PetHaven API guidelines (reference)

Read this when comparing proposed changes to team standards.

## Sources

- `CLAUDE.md` — multi-tenancy, RBAC, security, prohibited practices
- `apps/api/README.md` — endpoint tables, status codes, examples

## Conventions in this repo

| Topic | Standard |
|-------|----------|
| Base path | `/api/v1/...` |
| Auth | `Authorization: Bearer` (Sanctum); public auth routes use `throttle:auth` |
| Tenant routes | `auth:sanctum` + `tenant`; `X-Organization-ID` for tenant context |
| Partial updates | `PATCH` (not `PUT`) for resource updates |
| Create | `201` + JSON:API-style `data` wrapper via Resources |
| Delete | `204 No Content` |
| Cross-tenant access | `404` (not `403`) to avoid enumeration |
| Authorization | `permission:<verb>_<resource>` middleware — not hardcoded roles |
| Controllers | Thin: HTTP only → Service → Repository |
| Tenant data | `organization_id` on all business rows; clients cannot set it in body |
| OpenAPI/Swagger | Not yet in repo — note in review if spec/docs are missing for new endpoints |

## Method checklist (detail)

- **GET** — safe reads; paginate collections (`per_page`, max 100)
- **POST** — create; return `201`
- **PATCH** — partial update of existing resource
- **DELETE** — remove; return `204`
- Avoid **PUT** unless full replacement is intentional
- Do not use GET for mutations

## Errors (detail)

Laravel validation errors use the default JSON shape (`message`, `errors`). Confirm:

- Validation failures return `422`
- Auth failures return `401`
- Missing/wrong tenant or permission → `403` where appropriate; cross-tenant resource → `404`
- Consistent field naming in error payloads

## Security (description scope)

- Never trust frontend authorization; enforce middleware/policies
- Strip `organization_id` from client-validated input
- Rate-limit sensitive public endpoints
- No business logic in controllers
