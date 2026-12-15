ALTER MODULE jdoc
ADD PROCEDURE remove_document(p_document_type_id SMALLINT, p_document_id BIGINT)
BEGIN
  DECLARE v_deleted_utc_ts TIMESTAMP(0);
  DECLARE v_check BOOLEAN;

  -- Check user is authorised to remove document
  SET v_check = private.is_remover(p_document_type_id);

  -- Look up and lock document
  SET v_deleted_utc_ts =
    (
      SELECT deleted_utc_ts FROM document_index WHERE document_type_id = p_document_type_id AND document_id = p_document_id
      WITH RS USE AND KEEP UPDATE LOCKS
    );

  -- Shortcut exit if document is already removed
  IF v_deleted_utc_ts IS NOT NULL THEN
    RETURN;
  END IF;

  -- Perform updates
  BEGIN ATOMIC
    -- Delete all indexes
    FOR r AS
      SELECT index_id FROM json_index WHERE document_type_id = p_document_type_id AND NOT is_delete_pending WITH CS
    DO
      CALL private.remove_index_entry(p_document_type_id, p_document_id, r.index_id);
    END FOR;

    -- Logically delete the document
    UPDATE document_index
    SET
      deleted_utc_ts = CURRENT_TIMESTAMP - CURRENT_TIMEZONE
    WHERE
      document_type_id = p_document_type_id AND document_id = p_document_id;
    
    -- Add audit entry
    CALL private.log_action('REMOVE_DOCUMENT', p_document_type_id, NULL, p_document_id, NULL, NULL);
  END;
END@
