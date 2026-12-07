-- Deploy: schemas/checks/views/disagreements
-- made with <3 @ constructive.io
-- requires: schemas/checks
-- requires: lf-postgres:schemas/lf/tables/events

-- Tags at which reactors that should agree did not: within one federation, two sources
-- logged different values on the same port at the same logical tag. Lingua Franca's
-- timestamped connections guarantee this view is empty.
-- A tag is a disagreement when its sources logged different values, or when a source
-- that logs on this port is missing at that tag.
CREATE VIEW checks.disagreements AS
WITH sources AS (
  SELECT federation, port, count(DISTINCT source) AS n
  FROM lf.events
  GROUP BY federation, port
)
SELECT e.federation, e.port, e.logical_time, e.microstep,
       jsonb_object_agg(e.source, e.value ORDER BY e.source) AS logged
FROM lf.events e
JOIN sources s USING (federation, port)
GROUP BY e.federation, e.port, e.logical_time, e.microstep, s.n
HAVING count(DISTINCT e.value) > 1 OR count(DISTINCT e.source) < s.n;
