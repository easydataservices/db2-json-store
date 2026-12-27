ALTER MODULE jdoc
ADD FUNCTION get_documents_with_tag(p_document_type_id SMALLINT, p_tag_id SMALLINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    tag_id SMALLINT,
    value VARCHAR(60),
    tag_type VARCHAR(20)
  )
RETURN
  SELECT
    *
  FROM
    (
      SELECT
        document_type_id, document_id, tag_id, value, 'DOCUMENT'
      FROM
        document_tag
      WHERE
        document_type_id = p_document_type_id AND tag_id = p_tag_id AND deleted_utc_ts IS NULL
      UNION ALL
      SELECT
        x.document_type_id, x.document_id, e.tag_id, e.value, 'EXTERNAL_REF'
      FROM
        document_external_ref AS x
          INNER JOIN
        external_ref_tag AS e
          ON
            e.document_type_id = x.document_type_id AND
            e.external_ref_id = x.external_ref_id
      WHERE
        x.document_type_id = p_document_type_id AND e.tag_id = p_tag_id AND e.deleted_utc_ts IS NULL      
    )  
  WHERE
    private.is_viewer(p_document_type_id)  
  WITH CS@
