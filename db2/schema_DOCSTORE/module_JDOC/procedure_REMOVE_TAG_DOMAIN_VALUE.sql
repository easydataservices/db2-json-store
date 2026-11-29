ALTER MODULE jdoc
ADD PROCEDURE remove_tag_domain_value(p_document_type_id SMALLINT, p_tag_id SMALLINT, p_domain_value VARCHAR(60))
BEGIN
  DECLARE v_utc_ts TIMESTAMP(0);
  DECLARE v_check BOOLEAN;

  -- Check user is authorised to change tag
  SET v_check = private.is_tag_definer(p_document_type_id);

  -- Check that the tag exists and is a domain value tag (and is not marked deleted)
  SET v_check = 
  (
    SELECT
      TRUE
    FROM
      tag_domain_value
    WHERE
      document_type_id = p_document_type_id AND tag_id = p_tag_id AND domain_value = p_domain_value AND deleted_utc_ts IS NULL
    WITH RS USE AND KEEP UPDATE LOCKS
  );
  IF v_check IS NULL THEN
    SIGNAL SQLSTATE 'DS103' SET MESSAGE_TEXT = 'Tag domain value not found';
  END IF;

  -- Perform updates
  BEGIN ATOMIC
    -- Set UTC time
    SET v_utc_ts = CURRENT_TIMESTAMP - CURRENT_TIMEZONE;

    -- Remove the tag domain value
    UPDATE tag_domain_value
    SET
      deleted_utc_ts = v_utc_ts
    WHERE
      document_type_id = p_document_type_id AND tag_id = p_tag_id;
  
    -- Add audit entry
    CALL private.log_action('REMOVE_TAG_DOMAIN_VALUE', NULL, NULL, p_document_type_id, p_tag_id, NULL);
  END;
END@
