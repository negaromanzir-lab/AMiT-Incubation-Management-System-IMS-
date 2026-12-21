-- AMiT IMS initial relational schema
-- Apply with a PostgreSQL migration runner. Do not edit an applied migration.

BEGIN;

CREATE TABLE roles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(32) NOT NULL UNIQUE,
    CONSTRAINT roles_name_allowed CHECK (name IN ('superadmin', 'admin', 'mentor', 'entrepreneur'))
);

INSERT INTO roles (name) VALUES
    ('superadmin'), ('admin'), ('mentor'), ('entrepreneur');

CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    role_id BIGINT NOT NULL REFERENCES roles(id),
    full_name VARCHAR(160) NOT NULL,
    email VARCHAR(254) NOT NULL,
    password_hash TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    email_verified_at TIMESTAMPTZ,
    last_login_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT users_email_unique UNIQUE (email),
    CONSTRAINT users_email_normalized CHECK (email = LOWER(BTRIM(email))),
    CONSTRAINT users_password_hash_nonempty CHECK (LENGTH(BTRIM(password_hash)) > 0)
);

CREATE TABLE public_applications (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    applicant_name VARCHAR(160) NOT NULL,
    email VARCHAR(254) NOT NULL,
    phone VARCHAR(40),
    organization_name VARCHAR(180),
    proposed_venture VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(24) NOT NULL DEFAULT 'submitted',
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    reviewed_at TIMESTAMPTZ,
    reviewed_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    review_notes TEXT,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT applications_status_allowed CHECK (status IN ('submitted', 'under_review', 'accepted', 'rejected', 'withdrawn'))
);

CREATE INDEX public_applications_status_submitted_idx
    ON public_applications (status, submitted_at DESC);
CREATE INDEX public_applications_email_idx
    ON public_applications (LOWER(email));

CREATE TABLE invitation_tokens (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    application_id BIGINT NOT NULL UNIQUE REFERENCES public_applications(id) ON DELETE CASCADE,
    token_hash TEXT NOT NULL UNIQUE,
    expires_at TIMESTAMPTZ NOT NULL,
    consumed_at TIMESTAMPTZ,
    created_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT invitation_token_hash_nonempty CHECK (LENGTH(BTRIM(token_hash)) > 0)
);

CREATE INDEX invitation_tokens_expiry_idx ON invitation_tokens (expires_at)
    WHERE consumed_at IS NULL;

CREATE TABLE entrepreneurs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL UNIQUE REFERENCES users(id) ON DELETE RESTRICT,
    application_id BIGINT UNIQUE REFERENCES public_applications(id) ON DELETE RESTRICT,
    organization_name VARCHAR(180),
    profile_summary TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE cohorts (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    start_date DATE,
    end_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'planned',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT cohorts_dates_valid CHECK (end_date IS NULL OR start_date IS NULL OR end_date >= start_date),
    CONSTRAINT cohorts_status_allowed CHECK (status IN ('planned', 'active', 'completed', 'archived'))
);

CREATE TABLE projects (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entrepreneur_id BIGINT NOT NULL REFERENCES entrepreneurs(id) ON DELETE RESTRICT,
    cohort_id BIGINT REFERENCES cohorts(id) ON DELETE SET NULL,
    title VARCHAR(200) NOT NULL,
    summary TEXT,
    stage VARCHAR(32) NOT NULL DEFAULT 'idea',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT projects_stage_allowed CHECK (stage IN ('idea', 'validation', 'prototype', 'growth', 'completed', 'paused'))
);

CREATE INDEX projects_entrepreneur_idx ON projects (entrepreneur_id);
CREATE INDEX projects_cohort_idx ON projects (cohort_id);

CREATE TABLE mentor_assignments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    mentor_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    project_id BIGINT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    assigned_by BIGINT REFERENCES users(id) ON DELETE SET NULL,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ended_at TIMESTAMPTZ,
    CONSTRAINT mentor_assignment_dates_valid CHECK (ended_at IS NULL OR ended_at >= assigned_at)
);

CREATE UNIQUE INDEX mentor_assignments_active_unique
    ON mentor_assignments (mentor_user_id, project_id)
    WHERE ended_at IS NULL;
CREATE INDEX mentor_assignments_project_idx ON mentor_assignments (project_id);

CREATE TABLE milestones (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id BIGINT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    due_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    completed_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT milestones_status_allowed CHECK (status IN ('pending', 'in_progress', 'completed', 'blocked'))
);

CREATE INDEX milestones_project_due_idx ON milestones (project_id, due_date);

CREATE TABLE mentorship_sessions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id BIGINT NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    mentor_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    scheduled_at TIMESTAMPTZ NOT NULL,
    duration_minutes SMALLINT NOT NULL DEFAULT 60,
    meeting_url TEXT,
    notes TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'scheduled',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT mentorship_duration_valid CHECK (duration_minutes BETWEEN 1 AND 600),
    CONSTRAINT mentorship_status_allowed CHECK (status IN ('scheduled', 'completed', 'cancelled', 'no_show'))
);

CREATE INDEX mentorship_sessions_project_schedule_idx
    ON mentorship_sessions (project_id, scheduled_at DESC);
CREATE INDEX mentorship_sessions_mentor_schedule_idx
    ON mentorship_sessions (mentor_user_id, scheduled_at DESC);

CREATE TABLE notifications (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(180) NOT NULL,
    body TEXT NOT NULL,
    notification_type VARCHAR(40) NOT NULL,
    read_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX notifications_user_unread_idx
    ON notifications (user_id, created_at DESC)
    WHERE read_at IS NULL;

CREATE TABLE audit_events (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    actor_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    action VARCHAR(120) NOT NULL,
    entity_type VARCHAR(80) NOT NULL,
    entity_id TEXT,
    metadata JSONB NOT NULL DEFAULT '{}'::JSONB,
    ip_address INET,
    user_agent TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX audit_events_actor_created_idx ON audit_events (actor_user_id, created_at DESC);
CREATE INDEX audit_events_entity_idx ON audit_events (entity_type, entity_id);
CREATE INDEX audit_events_created_idx ON audit_events (created_at DESC);

COMMIT;
