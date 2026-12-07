-- Verify: schemas/checks/views/disagreements

SELECT federation, port, logical_time, microstep, logged FROM checks.disagreements WHERE false;
