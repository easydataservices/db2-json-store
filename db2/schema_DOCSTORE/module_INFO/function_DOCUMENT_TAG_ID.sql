ALTER MODULE info
ADD FUNCTION document_tag_id(p_document_type_id SMALLINT, p_tag VARCHAR(30)) RETURNS SMALLINT
RETURN
  (
    SELECT tag_id FROM tag WHERE document_type_id = p_document_type_id AND tag = p_tag AND tag_type = 'DOCUMENT' WITH CS
  )@
