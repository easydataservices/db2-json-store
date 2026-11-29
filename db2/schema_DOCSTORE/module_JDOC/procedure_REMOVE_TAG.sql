ALTER MODULE jdoc
ADD PROCEDURE remove_tag(p_document_type_id SMALLINT, p_tag_id SMALLINT)
BEGIN
  DECLARE v_utc_ts TIMESTAMP(0);
  DECLARE v_check BOOLEAN;
  DECLARE v_tag_type VARCHAR(20);

  -- Check user is authorised to add document
  SET v_check = private.is_tag_definer(p_document_type_id);

  -- Check that the tag exists (and is not marked deleted)
  SET v_tag_type = 
  (
    SELECT tag_type FROM tag WHERE document_type_id = p_document_type_id AND tag_id = p_tag_id AND deleted_utc_ts IS NULL
    WITH RS USE AND KEEP UPDATE LOCKS
  );
  IF v_tag_type IS NULL THEN
    SIGNAL SQLSTATE 'DS102' SET MESSAGE_TEXT = 'Tag not found or not a domain values tag';
  END IF;

  -- Perform updates (if required)
  BEGIN ATOMIC
    -- Set UTC time
    SET v_utc_ts = CURRENT_TIMESTAMP - CURRENT_TIMEZONE;

    -- Remove the tag
    UPDATE tag SET deleted_utc_ts = v_utc_ts WHERE document_type_id = p_document_type_id AND tag_id = p_tag_id;
    
    -- Add audit entry
    IF v_tag_type = 'DOCUMENT' THEN
      CALL private.log_action('REMOVE_DOCUMENT_TAG', NULL, NULL, p_document_type_id, p_tag_id, NULL);
    ELSE
      CALL private.log_action('REMOVE_EXTERNAL_REF_TAG', NULL, NULL, p_document_type_id, p_tag_id, NULL);
    END IF;
  END;
END@
