ALTER MODULE jdoc
ADD FUNCTION get_documents(p_document_type_id SMALLINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    inserted_utc_ts TIMESTAMP(0),
    external_ref VARCHAR(30),
    is_valid_json BOOLEAN,
    json_document CLOB(2M)
  )
RETURN
  SELECT
    document_type_id, document_id, inserted_utc_ts, external_ref, is_valid_json, json_document
  FROM
    json_document
  WHERE
    document_type_id = p_document_type_id AND private.is_viewer(p_document_type_id)
  WITH CS@
