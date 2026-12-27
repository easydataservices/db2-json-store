ALTER MODULE jdoc
ADD FUNCTION get_external_ref_tags(p_document_type_id SMALLINT, p_external_ref_id BIGINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    external_ref_id BIGINT,
    tag_id SMALLINT,
    tag VARCHAR(30),
    inserted_utc_ts TIMESTAMP(0),
    value VARCHAR(60)
  )
RETURN
  SELECT
    e.document_type_id,
    e.external_ref_id,
    e.tag_id,
    t.tag,
    e.inserted_utc_ts,
    e.value
  FROM
    external_ref_tag AS e
      INNER JOIN
    tag AS t
      ON
        t.document_type_id = e.document_type_id AND
        t.tag_id = e.tag_id
  WHERE
    e.document_type_id = p_document_type_id AND
    e.external_ref_id = p_external_ref_id AND
    private.is_viewer(e.document_type_id)
  WITH CS@
