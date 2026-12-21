# Local development setup

## Prerequisites
- Git
- Node.js (LTS) and npm
- PostgreSQL (a local installation or development database)

## Initial setup
1. Clone the repository.
2. Copy `.env.example` to an untracked `.env` when configuring the API.
3. Replace every placeholder with local development values.
4. Install dependencies in each application directory after its package manifest is added.
5. Apply database migrations after the database migration runner is available.

## Security notes
- Never use production credentials in local development.
- Do not commit `.env` files or database dumps containing personal data.
- Seed scripts must be development-only and must not create a known production password.

The frontend, backend scripts, and migration commands will be documented here as those components are introduced.
