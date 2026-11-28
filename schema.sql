-- ClubPulse schema: event analytics for a college coding club (SQLite 3.25+ syntax).
PRAGMA foreign_keys = ON;

CREATE TABLE members (
    member_id     INTEGER PRIMARY KEY,
    full_name     TEXT    NOT NULL,
    email         TEXT    NOT NULL UNIQUE,
    department    TEXT    NOT NULL,
    year_of_study INTEGER NOT NULL CHECK (year_of_study BETWEEN 1 AND 4),
    joined_on     TEXT    NOT NULL CHECK (joined_on GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')
);

CREATE TABLE events (
    event_id   INTEGER PRIMARY KEY,
    title      TEXT    NOT NULL,
    event_type TEXT    NOT NULL CHECK (event_type IN ('workshop', 'hackathon', 'contest', 'talk')),
    event_date TEXT    NOT NULL CHECK (event_date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
    venue      TEXT    NOT NULL,
    capacity   INTEGER NOT NULL CHECK (capacity > 0)
);

CREATE TABLE registrations (
    registration_id INTEGER PRIMARY KEY,
    event_id        INTEGER NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    member_id       INTEGER NOT NULL REFERENCES members(member_id) ON DELETE CASCADE,
    registered_on   TEXT    NOT NULL,
    attended        INTEGER NOT NULL DEFAULT 0 CHECK (attended IN (0, 1)),
    rating          INTEGER CHECK (rating BETWEEN 1 AND 5),
    UNIQUE (event_id, member_id),
    -- feedback only makes sense from someone who actually came
    CHECK (rating IS NULL OR attended = 1)
);

CREATE TABLE teams (
    team_id   INTEGER PRIMARY KEY,
    event_id  INTEGER NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
    team_name TEXT    NOT NULL,
    UNIQUE (event_id, team_name)
);

CREATE TABLE team_members (
    team_id   INTEGER NOT NULL REFERENCES teams(team_id) ON DELETE CASCADE,
    member_id INTEGER NOT NULL REFERENCES members(member_id) ON DELETE CASCADE,
    PRIMARY KEY (team_id, member_id)
);

CREATE TABLE scores (
    team_id   INTEGER NOT NULL REFERENCES teams(team_id) ON DELETE CASCADE,
    criterion TEXT    NOT NULL CHECK (criterion IN ('innovation', 'execution', 'presentation')),
    points    INTEGER NOT NULL CHECK (points BETWEEN 0 AND 10),
    PRIMARY KEY (team_id, criterion)
);

CREATE INDEX idx_registrations_member ON registrations(member_id);
CREATE INDEX idx_registrations_event  ON registrations(event_id);
CREATE INDEX idx_events_date          ON events(event_date);

-- Business rule 1: an event can never be over-booked.
CREATE TRIGGER trg_capacity_guard
BEFORE INSERT ON registrations
WHEN (SELECT COUNT(*) FROM registrations WHERE event_id = NEW.event_id)
     >= (SELECT capacity FROM events WHERE event_id = NEW.event_id)
BEGIN
    SELECT RAISE(ABORT, 'event is full');
END;

-- Business rule 2: attendance cannot be marked before the event takes place.
CREATE TRIGGER trg_no_future_attendance
BEFORE UPDATE OF attended ON registrations
WHEN NEW.attended = 1
 AND (SELECT event_date FROM events WHERE event_id = NEW.event_id) > date('now')
BEGIN
    SELECT RAISE(ABORT, 'cannot mark attendance for a future event');
END;

-- Business rule 3: only members who attended can be on a team.
CREATE TRIGGER trg_team_needs_attendance
BEFORE INSERT ON team_members
WHEN NOT EXISTS (
    SELECT 1 FROM registrations r JOIN teams t ON t.event_id = r.event_id
    WHERE t.team_id = NEW.team_id AND r.member_id = NEW.member_id AND r.attended = 1)
BEGIN
    SELECT RAISE(ABORT, 'team members must have attended the event');
END;

-- Reusable views -----------------------------------------------------------

CREATE VIEW v_event_funnel AS
SELECT e.event_id,
       e.title,
       e.event_type,
       e.event_date,
       e.capacity,
       COUNT(r.registration_id)                                        AS registered,
       COALESCE(SUM(r.attended), 0)                                    AS attended,
       ROUND(100.0 * COUNT(r.registration_id) / e.capacity, 1)         AS fill_pct,
       ROUND(100.0 * COALESCE(SUM(r.attended), 0)
             / NULLIF(COUNT(r.registration_id), 0), 1)                 AS show_up_pct,
       ROUND(AVG(r.rating), 2)                                         AS avg_rating
FROM events e
LEFT JOIN registrations r ON r.event_id = e.event_id
GROUP BY e.event_id;

CREATE VIEW v_team_totals AS
SELECT t.team_id, t.event_id, t.team_name, SUM(s.points) AS total_points
FROM teams t
JOIN scores s ON s.team_id = t.team_id
GROUP BY t.team_id;
