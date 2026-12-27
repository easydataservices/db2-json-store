ALTER MODULE info
ADD FUNCTION external_ref_tag_name(p_document_type_id SMALLINT, p_tag_id SMALLINT) RETURNS VARCHAR(30)
RETURN
  (
    SELECT tag FROM tag WHERE document_type_id = p_document_type_id AND tag_id = p_tag_id AND tag_type = 'EXTERNAL_REF' WITH CS
  )@
