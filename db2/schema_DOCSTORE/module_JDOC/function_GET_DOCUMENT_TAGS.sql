ALTER MODULE jdoc
ADD FUNCTION get_document_tags(p_document_type_id SMALLINT, p_document_id BIGINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    tag_id SMALLINT,
    tag VARCHAR(30),
    value VARCHAR(60),
    tag_type VARCHAR(20),
    inserted_utc_ts TIMESTAMP(0)
  )
RETURN
  SELECT
    i.document_type_id,
    i.document_id,
    t.tag_id,
    t.tag,
    COALESCE(d.value, e.value),
    t.tag_type,
    COALESCE(d.inserted_utc_ts, e.inserted_utc_ts)
  FROM
    document_index AS i
      CROSS JOIN
    tag AS t
      LEFT OUTER JOIN
    document_external_ref AS r
      ON
        r.document_type_id = i.document_type_id AND
        r.document_id = i.document_id  
      LEFT OUTER JOIN
    document_tag AS d
      ON
        d.document_type_id = i.document_type_id AND
        d.document_id = i.document_id AND
        d.tag_id = t.tag_id AND
        d.deleted_utc_ts IS NULL AND
        t.tag_type = 'DOCUMENT'
      LEFT OUTER JOIN
    external_ref_tag AS e
      ON
        e.document_type_id = r.document_type_id AND
        e.external_ref_id = r.external_ref_id AND
        e.tag_id = t.tag_id AND
        e.deleted_utc_ts IS NULL AND
        t.tag_type = 'EXTERNAL_REF'
  WHERE
    i.document_type_id = p_document_type_id AND
    i.document_id = p_document_id AND
    (e.document_type_id IS NOT NULL OR d.document_type_id IS NOT NULL) AND
    private.is_viewer(p_document_type_id)  
  WITH CS@
