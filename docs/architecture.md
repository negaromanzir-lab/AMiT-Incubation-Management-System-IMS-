# Initial architecture

## Application boundary
AMiT IMS is a browser-based application backed by a Node.js/Express API and PostgreSQL.

```text
Browser client (frontend)
        |
        | HTTPS / JSON API
        v
Express API (backend)
        |
        v
PostgreSQL (database/migrations)
```

## Roles and onboarding
The authenticated role set is exactly:
- `superadmin`
- `admin`
- `mentor`
- `entrepreneur`

Public applicants do not need an account to submit an application. An accepted applicant is invited to activate an entrepreneur account; the invitation must be single-use and time-limited. Public applicants are not an additional authenticated role.

## Planned repository responsibilities
- `frontend/`: browser UI and client-side routing.
- `backend/`: Express application, API routes, middleware, services, and data access.
- `database/migrations/`: ordered, version-controlled SQL migrations.
- `database/seeds/`: development-only seed data.
- `docs/`: architecture, setup, and operational documentation.
- `tests/`: integration and cross-component tests.

This is the initial boundary description. Detailed module contracts and deployment decisions should be recorded as their implementation is agreed.
