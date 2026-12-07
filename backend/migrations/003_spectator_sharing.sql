ALTER TABLE runs ADD COLUMN spectator_sharing_since TIMESTAMPTZ;

CREATE INDEX run_points_run_recorded_idx ON run_points (run_id, recorded_at DESC);
