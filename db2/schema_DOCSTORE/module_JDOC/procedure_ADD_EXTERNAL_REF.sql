ALTER MODULE jdoc
ADD PROCEDURE add_external_ref
(
  p_document_type_id SMALLINT, p_document_id BIGINT, p_external_ref VARCHAR(60)
)
BEGIN
  DECLARE v_is_duplicate_external_ref_blocked BOOLEAN;
  DECLARE v_is_existing_ref BOOLEAN DEFAULT FALSE;

  -- Retrieve document type flag.
  SET v_is_duplicate_external_ref_blocked =
    (SELECT is_duplicate_external_ref_blocked FROM document_type WHERE document_type_id = p_document_type_id WITH CS);
  IF v_is_duplicate_external_ref_blocked IS NULL THEN
    SIGNAL SQLSTATE 'DS104' SET MESSAGE_TEXT = 'Document type not found';
  END IF;

  -- Insert external reference if new, using document identifier for external reference identifier
  BEGIN
    DECLARE CONTINUE HANDLER FOR SQLSTATE '23505'
      SET v_is_existing_ref = TRUE;

    INSERT INTO external_ref(document_type_id, external_ref_id, external_ref, inserted_utc_ts)
    VALUES
      (p_document_type_id, p_document_id, p_external_ref, CURRENT_TIMESTAMP - CURRENT_TIMEZONE);
    CALL private.log_action('ADD_EXTERNAL_REF', p_document_type_id, NULL, p_document_id, NULL, NULL);
  END;

  -- Return error for duplicate external reference, if not allowed
  IF v_is_existing_ref AND v_is_duplicate_external_ref_blocked THEN
    SIGNAL SQLSTATE 'DS213' SET MESSAGE_TEXT = 'Disallowed duplicate external reference';
  END IF;

  -- Insert document cross-reference to existing external reference row
  INSERT INTO document_external_ref(document_type_id, document_id, external_ref_id)
  SELECT
    document_type_id, p_document_id, external_ref_id
  FROM
    external_ref
  WHERE
    document_type_id = p_document_type_id AND external_ref = p_external_ref
  WITH CS;
END@
