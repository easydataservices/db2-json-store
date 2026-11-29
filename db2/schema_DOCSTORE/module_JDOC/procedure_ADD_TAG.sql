ALTER MODULE jdoc
ADD PROCEDURE add_tag
(
  p_document_type_id SMALLINT,
  p_tag_type VARCHAR(20),
  p_tag_id SMALLINT,
  p_tag VARCHAR(30),
  p_is_value_required BOOLEAN,
  p_is_domain_checked BOOLEAN
)
BEGIN
  DECLARE v_utc_ts TIMESTAMP(0);
  DECLARE v_check BOOLEAN;

  -- Check user is authorised to add document
  SET v_check = private.is_tag_definer(p_document_type_id);

  -- Perform updates
  BEGIN ATOMIC
    -- Set UTC time
    SET v_utc_ts = CURRENT_TIMESTAMP - CURRENT_TIMEZONE;

    -- Insert the new tag
    INSERT INTO tag(document_type_id, tag_id, tag, tag_type, is_value_required, is_domain_checked, inserted_utc_ts)
    VALUES
      (p_document_type_id, p_tag_id, p_tag, p_tag_type, p_is_value_required, p_is_domain_checked, v_utc_ts);
  
    -- Add audit entry
    IF p_tag_type = 'DOCUMENT' THEN
      CALL private.log_action('ADD_DOCUMENT_TAG', NULL, NULL, p_document_type_id, p_tag_id, NULL);
    ELSE
      CALL private.log_action('ADD_EXTERNAL_REF_TAG', NULL, NULL, p_document_type_id, p_tag_id, NULL);
    END IF;
  END;
END@
