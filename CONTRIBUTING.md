# Contributing

## Before starting
1. Read the root README and the relevant issue.
2. Confirm the issue scope before making broad architectural changes.
3. Keep credentials and personal data out of commits and test fixtures.

## Branches
Create a focused branch from `main`:
- `feature/<short-description>` for features
- `fix/<short-description>` for fixes
- `docs/<short-description>` for documentation
- `database/<short-description>` for schema and migrations

## Changes and pull requests
1. Keep each pull request focused on one issue.
2. Include setup or migration instructions when relevant.
3. Run the checks relevant to your change and report their results.
4. Link the issue and explain what changed, how it was tested, and any known limitations.
5. Request review before merging. Do not merge your own change without the required project review.

## Code and security
- Prefer clear, consistent names and small modules.
- Validate untrusted input at system boundaries.
- Enforce authorization on the server, not only in the UI.
- Never commit `.env`, secrets, real user data, dependency folders, or build output.
