-- Upgrade an existing sleepyNASA database from the previous install schema.
-- Back up the database before running this script. Run it once.

USE sleepyNASA;

-- Use the related row ID as the unique identifier instead of a separate ID.
ALTER TABLE biometric_profiles
    DROP PRIMARY KEY,
    DROP COLUMN profile_id,
    ADD UNIQUE KEY uq_biometric_profiles_user_id (user_id);

ALTER TABLE missed_events
    DROP PRIMARY KEY,
    DROP COLUMN missed_event_id,
    ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

-- Audit rows must remain after their source rows are deleted.
ALTER TABLE pre_sleep_behaviors_audit
    DROP FOREIGN KEY pre_sleep_behaviors_audit_ibfk_1,
    ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE daily_sleep_logs_audit
    DROP FOREIGN KEY daily_sleep_logs_audit_ibfk_1,
    MODIFY COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE schedule_events_audit
    DROP FOREIGN KEY fk_events_audit,
    ADD COLUMN created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;
