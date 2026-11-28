ALTER MODULE jdoc
ADD FUNCTION is_duplicate_external_ref_blocked(p_document_type_id SMALLINT) RETURNS BOOLEAN
BEGIN
  DECLARE v_is_blocked BOOLEAN;

  -- Look up flag that controls whether or not duplicate external references are allowed
  SET v_is_blocked =
    (SELECT is_duplicate_external_ref_blocked FROM document_type WHERE document_type_id = p_document_type_id WITH CS);

  -- Return
  RETURN v_is_blocked;
END@
