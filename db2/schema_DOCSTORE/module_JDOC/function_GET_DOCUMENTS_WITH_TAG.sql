ALTER MODULE jdoc
ADD FUNCTION get_documents_with_tag(p_document_type_id SMALLINT, p_tag_id SMALLINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    p_tag_id SMALLINT,
    tag_value VARCHAR(60),
    tag_inserted_utc_ts TIMESTAMP(0)
  )
RETURN
  SELECT
    document_type_id, document_id, tag_id, value, inserted_utc_ts
  FROM
    document_tag
  WHERE
    document_type_id = p_document_type_id AND
    tag_id = p_tag_id AND
    deleted_utc_ts IS NULL AND
    private.is_viewer(p_document_type_id)
  WITH CS@
