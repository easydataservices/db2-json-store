ALTER MODULE jdoc
ADD FUNCTION get_external_ref_id(p_document_type_id SMALLINT, p_external_ref VARCHAR(60)) RETURNS BIGINT
BEGIN
  DECLARE v_external_ref_id BIGINT;

  -- Look up and lock external reference
  SET v_external_ref_id =
    (
      SELECT
        external_ref_id
      FROM
        external_reference
      WHERE
        document_type_id = p_document_type_id AND external_ref = p_external_ref
      WITH RR USE AND KEEP UPDATE LOCKS
    );

  -- Return
  RETURN v_external_ref_id;
END@
