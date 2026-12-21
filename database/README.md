# PostgreSQL database

## Migration
- `migrations/001_initial_schema.sql` creates the initial AMiT IMS relational schema and the four supported roles.
- Apply migrations in numeric order using a PostgreSQL migration runner or a controlled `psql` session.
- Back up the target database before applying migrations outside local development.
- Never modify a migration after it has been applied to a shared environment; add a new migration instead.

## Applicant-to-entrepreneur onboarding
1. A public applicant submits a row in `public_applications`; no user account is created at this stage.
2. An authorized administrator reviews the application and marks it accepted.
3. The server generates a cryptographically random invitation token, stores only its secure hash in `invitation_tokens`, and sends the raw token through the configured delivery channel.
4. On redemption, the server verifies the token hash, expiry, and unused state. In one database transaction it creates a `users` row with the entrepreneur role, creates the linked `entrepreneurs` row, and marks the invitation consumed.
5. The raw invitation token must never be stored. Enforce single-use redemption with a transaction and row lock (or equivalent atomic conditional update). Hash passwords with a password-hashing algorithm such as Argon2id; never store plaintext passwords.

## Data model
The migration defines users and roles, public applications and invitation tokens, entrepreneur profiles, cohorts, projects, mentor assignments, milestones, mentorship sessions, notifications, and audit events.

## Operational notes
- Use a dedicated least-privilege database account for the application.
- Keep credentials in environment variables, not SQL files or source control.
- Seed data should be development-only. Do not add a default production administrator or known password.
- Authorization checks must be enforced in the API; a role identifier in the browser is not an authorization boundary.
- Audit metadata must not contain passwords, raw invitation tokens, access tokens, or other secrets.
