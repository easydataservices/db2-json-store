ALTER MODULE private
ADD PROCEDURE add_index_varchar_entry
(
  p_document_type_id SMALLINT, p_document_id BIGINT, p_index_id SMALLINT, p_json_path VARCHAR(1000), p_json_document CLOB(2M)
)
BEGIN
  DECLARE v_value VARCHAR(1000);

  -- Shortcut exit if index entry already exists
  IF EXISTS
  (
    SELECT
      *
    FROM
      json_string_index_value
    WHERE
      index_id = p_index_id AND document_type_id = p_document_type_id AND document_id = p_document_id
    WITH RR
  ) THEN
    RETURN;
  END IF;

  -- Add entry from JSON value (if found)
  SET v_value = JSON_VALUE(p_json_document, p_json_path RETURNING VARCHAR(1000));
  IF v_value IS NOT NULL THEN
    INSERT INTO json_string_index_value(index_id, document_type_id, document_id, value)
    VALUES
      (p_index_id, p_document_type_id, p_document_id, v_value);
  END IF;
END@
