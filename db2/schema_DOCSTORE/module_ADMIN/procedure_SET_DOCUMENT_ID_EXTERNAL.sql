ALTER MODULE admin
ADD PROCEDURE set_document_id_external(p_document_type_id SMALLINT, p_is_external BOOLEAN)
BEGIN
  DECLARE v_is_external BOOLEAN;

  -- Look up current setting
  SET v_is_external =
    (SELECT is_document_id_external FROM document_type WHERE document_type_id = p_document_type_id WITH RS);
  IF v_is_external IS NULL THEN
    SIGNAL SQLSTATE 'DS104' SET MESSAGE_TEXT = 'Document type not found';
  END IF;

  -- Shortcut exit if there is no change
  IF v_is_external IS NOT DISTINCT FROM p_is_external THEN
    RETURN;
  END IF;

  -- Perform updates
  BEGIN ATOMIC
    UPDATE document_type SET is_document_id_external = p_is_external WHERE document_type_id = p_document_type_id;
  
    -- Add audit entry
    IF p_is_external THEN
      CALL private.log_action('SET_DOCUMENT_ID_EXTERNAL', p_document_type_id, NULL, NULL, NULL, NULL);
    ELSE
      CALL private.log_action('UNSET_DOCUMENT_ID_EXTERNAL', p_document_type_id, NULL, NULL, NULL, NULL);
    END IF;
  END;
END@
