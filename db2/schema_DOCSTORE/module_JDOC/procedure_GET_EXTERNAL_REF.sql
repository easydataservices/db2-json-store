ALTER MODULE jdoc
ADD PROCEDURE get_external_ref
(
  p_document_id BIGINT, p_document_type_id SMALLINT, p_external_ref VARCHAR(60), OUT p_external_ref_id BIGINT
)
BEGIN
  DECLARE v_row_count DECIMAL(31);

  -- Insert external reference if new, using document identifier for external reference identifier
  INSERT INTO external_reference(external_ref_id, document_type_id, external_ref, inserted_utc_ts)
  SELECT
    n.external_ref_id, n.document_type_id, n.external_ref, n.inserted_utc_ts
  FROM
    (
      VALUES
        (p_document_id, p_document_type_id, p_external_ref, CURRENT_TIMESTAMP - CURRENT_TIMEZONE)
    ) AS n(external_ref_id, document_type_id, external_ref, inserted_utc_ts)
      LEFT OUTER JOIN
    external_reference AS o
      ON
        o.document_type_id = n.document_type_id AND
        o.external_ref = n.external_ref
  WHERE
    o.external_ref IS NULL;

  -- Add audit entry if a new reference was added
  GET DIAGNOSTICS v_row_count = ROW_COUNT;
  IF v_row_count > 0 THEN
    CALL private.log_action('ADD_EXTERNAL_REF', p_document_id, p_document_id, p_document_type_id, NULL, NULL);
  END IF;

  -- Look up external reference
  SET p_external_ref_id =
    (
      SELECT
        external_ref_id
      FROM
        external_reference
      WHERE
        document_type_id = p_document_type_id AND external_ref = p_external_ref
      WITH CS
    );
  IF p_external_ref_id != p_document_id AND is_duplicate_external_ref_blocked(p_document_type_id) THEN
    SIGNAL SQLSTATE 'DS301' SET MESSAGE_TEXT = 'Disallowed duplicate EXTERNAL_REF';
  END IF;
END@
