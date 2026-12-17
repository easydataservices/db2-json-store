ALTER MODULE batch
ADD FUNCTION index_last_processed_id(p_index_id SMALLINT, p_operation_type VARCHAR(20)) RETURNS BIGINT
BEGIN
  FOR r AS
    SELECT operation_type, last_processed_id FROM json_index_history WHERE index_id = p_index_id ORDER BY start_utc_ts DESC
    FETCH FIRST 1 ROW ONLY WITH CS
  DO
    IF r.operation_type = p_operation_type THEN
      RETURN r.last_processed_id;
    END IF;
  END FOR;
  RETURN 0;
END@
