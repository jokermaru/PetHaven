---
name: api-design-check
description: Use when designing or extending a REST API to ensure consistency, correct status codes, and security.
---

# API Design Checklist

Evaluate the API endpoints based on the following dimensions:

- [ ] **Method**: Are standard HTTP methods (GET, POST, PUT, DELETE) used correctly?
- [ ] **Errors**: Does the response return standardized error objects?
- [ ] **Documentation**: Are changes reflected in OpenAPI/Swagger?

## Execution Steps

1. Review the existing router/controller files.
2. Compare the proposed changes against team API guidelines.
3. If issues are found, list them out and wait for developer feedback.

## Scope

| Area | Where to look |
|------|----------------|
| Routes | `apps/api/routes/api.php` |
| Controllers | `apps/api/app/Http/Controllers/Api/` |
| Validation | `apps/api/app/Http/Requests/` |
| Responses | `apps/api/app/Http/Resources/` |
| Team guidelines | [reference.md](reference.md) |

## Issue report format

When step 3 applies, list each issue as:

```
- [severity: critical|major|minor] <file or route>
  Problem: ...
  Suggestion: ...
```

Then stop and wait for developer feedback before implementing fixes.
