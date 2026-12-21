# AMiT Innovate — Incubation Management System

A web-based platform for managing the AMiT innovation and incubation lifecycle.

## Planned architecture

- **Frontend:** Browser-based web application
- **Backend:** Node.js and Express
- **Database:** PostgreSQL with versioned SQL migrations
- **Roles:** `superadmin`, `admin`, `mentor`, and `entrepreneur`
- **Public applicants:** Submit applications without an account; accepted applicants can be invited to activate entrepreneur accounts.

## Repository layout

```text
frontend/       Web client
backend/        Express API
database/       SQL migrations and seed scripts
docs/           Architecture and development documentation
tests/          Cross-component and integration tests
```

## Development status

The repository is being initialized. Implementation details, setup instructions, environment variables, and contribution workflow will be documented as the project scaffold is added.

## Security

Never commit real credentials, API keys, database passwords, or production secrets. Use environment variables and a local, untracked `.env` file for development.
