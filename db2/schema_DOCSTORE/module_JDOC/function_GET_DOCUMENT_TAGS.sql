ALTER MODULE jdoc
ADD FUNCTION get_document_tags(p_document_type_id SMALLINT, p_document_id BIGINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    tag_id SMALLINT,
    tag VARCHAR(30),
    inserted_utc_ts TIMESTAMP(0),
    value VARCHAR(60)
  )
RETURN
  SELECT
    d.document_type_id,
    d.document_id,
    d.tag_id,
    t.tag,
    d.inserted_utc_ts,
    d.value
  FROM
    document_tag AS d
      INNER JOIN
    tag AS t
      ON
        t.document_type_id = d.document_type_id AND
        t.tag_id = d.tag_id
  WHERE
    d.document_type_id = p_document_type_id AND
    d.document_id = p_document_id AND
    d.deleted_utc_ts IS NULL AND
    private.is_viewer(d.document_type_id)
  WITH CS@
