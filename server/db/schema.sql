CREATE TABLE users (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    name TEXT NOT NULL,

    roll_number TEXT NOT NULL UNIQUE
        CHECK (
            roll_number ~ '^cb\.[a-z]{2,4}\.[a-z0-9]*[a-z][0-9]{5}$'
        ),

    email TEXT NOT NULL UNIQUE
        CHECK (
            email = roll_number || '@cb.students.amrita.edu'
        ),

    password_hash TEXT NOT NULL,

    role TEXT NOT NULL DEFAULT 'student'
        CHECK (role IN ('student', 'organiser')),

    email_verified_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE events (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    organiser_id INT NOT NULL REFERENCES users(id),

    title TEXT NOT NULL,
    description TEXT,
    venue TEXT NOT NULL,

    capacity INT NOT NULL CHECK (capacity > 0),
    seats_taken INT NOT NULL DEFAULT 0,

    starts_at TIMESTAMPTZ NOT NULL,
    ends_at TIMESTAMPTZ NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CHECK (seats_taken >= 0 AND seats_taken <= capacity),
    CHECK (ends_at > starts_at)
);

CREATE TABLE registrations (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    user_id INT NOT NULL REFERENCES users(id),
    event_id INT NOT NULL REFERENCES events(id),

    status TEXT NOT NULL DEFAULT 'pending'
        CHECK (status IN (
            'pending',
            'confirmed',
            'waitlisted',
            'cancelled',
            'rejected',
            'checked_in',
            'expired'
        )),

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    UNIQUE (user_id, event_id)
);

CREATE TABLE registration_history (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    registration_id INT NOT NULL
        REFERENCES registrations(id),

    old_status TEXT
        CHECK (old_status IN (
            'pending',
            'confirmed',
            'waitlisted',
            'cancelled',
            'rejected',
            'checked_in',
            'expired'
        )),

    new_status TEXT NOT NULL
        CHECK (new_status IN (
            'pending',
            'confirmed',
            'waitlisted',
            'cancelled',
            'rejected',
            'checked_in',
            'expired'
        )),

    changed_by INT REFERENCES users(id),

    reason TEXT,

    changed_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CHECK (old_status IS DISTINCT FROM new_status)
);
CREATE TABLE checkins (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    registration_id INT NOT NULL UNIQUE
        REFERENCES registrations(id),

    checked_in_by INT NOT NULL
        REFERENCES users(id),

    checked_in_at TIMESTAMPTZ NOT NULL DEFAULT now()
);