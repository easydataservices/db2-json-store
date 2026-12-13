ALTER MODULE jdoc
ADD FUNCTION get_document(p_document_id BIGINT)
  RETURNS TABLE
  (
    document_id BIGINT,
    inserted_utc_ts TIMESTAMP(0),
    document_type_id SMALLINT,
    external_ref VARCHAR(30),
    is_valid_json BOOLEAN,
    json_document CLOB(2M)
  )
RETURN
  SELECT
    document_id, inserted_utc_ts, document_type_id, external_ref, is_valid_json, json_document
  FROM
    (SELECT * FROM json_document WHERE document_id = p_document_id)
  WHERE
    private.is_viewer(document_type_id)
  WITH CS@
