-- Deploy: schemas/checks/views/disagreements
-- made with <3 @ constructive.io
-- requires: schemas/checks
-- requires: lf-postgres:schemas/lf/tables/events

-- Tags at which reactors that should agree did not: within one federation, two sources
-- logged different values on the same port at the same logical tag. Lingua Franca's
-- timestamped connections guarantee this view is empty.
CREATE VIEW checks.disagreements AS
SELECT federation, port, logical_time, microstep,
       jsonb_object_agg(source, value ORDER BY source) AS logged
FROM lf.events
GROUP BY federation, port, logical_time, microstep
HAVING count(DISTINCT value) > 1;
