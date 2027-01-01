ALTER MODULE admin
ADD PROCEDURE set_duplicate_external_ref_blocked(p_document_type_id SMALLINT, p_is_blocked BOOLEAN)
BEGIN
  DECLARE v_is_blocked BOOLEAN;

  -- Look up current setting
  SET v_is_blocked =
    (SELECT is_duplicate_external_ref_blocked FROM document_type WHERE document_type_id = p_document_type_id WITH RS);
  IF v_is_blocked IS NULL THEN
    SIGNAL SQLSTATE 'DS104' SET MESSAGE_TEXT = 'Document type not found';
  END IF;

  -- Shortcut exit if there is no change
  IF v_is_blocked IS NOT DISTINCT FROM p_is_blocked THEN
    RETURN;
  END IF;

  -- Perform updates
  BEGIN ATOMIC
    UPDATE document_type SET is_duplicate_external_ref_blocked = p_is_blocked WHERE document_type_id = p_document_type_id;
  
    -- Add audit entry
    IF p_is_blocked THEN
      CALL private.log_action('SET_DUPLICATE_EXTERNAL_REF_BLOCKED', p_document_type_id, NULL, NULL, NULL, NULL);
    ELSE
      CALL private.log_action('UNSET_DUPLICATE_EXTERNAL_REF_BLOCKED', p_document_type_id, NULL, NULL, NULL, NULL);
    END IF;
  END;
END@
