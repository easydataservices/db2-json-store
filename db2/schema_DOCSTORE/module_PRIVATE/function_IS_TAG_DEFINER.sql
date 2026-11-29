ALTER MODULE private
ADD FUNCTION is_tag_definer(p_document_type_id SMALLINT) RETURNS BOOLEAN
  DETERMINISTIC
  NO EXTERNAL ACTION
BEGIN
  DECLARE v_define_tag_role VARCHAR(30);

  -- Look up document type
  SET v_define_tag_role =
    (SELECT define_tag_role FROM document_type WHERE document_type_id = p_document_type_id WITH CS);

  -- Signal an exception when the user is not authorised
  IF VERIFY_ROLE_FOR_USER(SESSION_USER, v_define_tag_role) = 0 THEN
    SIGNAL SQLSTATE 'DS401' SET MESSAGE_TEXT = 'Not authorised';
  END IF;

  -- Return
  RETURN TRUE;
END@
