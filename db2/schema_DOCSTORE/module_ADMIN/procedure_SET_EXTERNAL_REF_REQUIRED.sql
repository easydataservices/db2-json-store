ALTER MODULE admin
ADD PROCEDURE set_external_ref_required(p_document_type_id SMALLINT, p_is_required BOOLEAN)
BEGIN
  DECLARE v_is_required BOOLEAN;

  -- Look up current setting
  SET v_is_required =
    (SELECT is_external_ref_required FROM document_type WHERE document_type_id = p_document_type_id WITH RS);
  IF v_is_required IS NULL THEN
    SIGNAL SQLSTATE 'DS104' SET MESSAGE_TEXT = 'Document type not found';
  END IF;

  -- Shortcut exit if there is no change
  IF v_is_required IS NOT DISTINCT FROM p_is_required THEN
    RETURN;
  END IF;

  -- Perform updates
  BEGIN ATOMIC
    UPDATE document_type SET is_external_ref_required = p_is_required WHERE document_type_id = p_document_type_id;
  
    -- Add audit entry
    IF p_is_required THEN
      CALL private.log_action('SET_EXTERNAL_REF_REQUIRED', p_document_type_id, NULL, NULL, NULL, NULL);
    ELSE
      CALL private.log_action('UNSET_EXTERNAL_REF_REQUIRED', p_document_type_id, NULL, NULL, NULL, NULL);
    END IF;
  END;
END@
