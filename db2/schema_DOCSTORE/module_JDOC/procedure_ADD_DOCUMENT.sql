ALTER MODULE jdoc
ADD PROCEDURE add_document
(
  p_document_type_id SMALLINT,
  INOUT p_document_id BIGINT,
  p_external_ref VARCHAR(60),
  p_tags_json_array VARCHAR(2000),
  p_json_document CLOB(2M)
)
BEGIN
  DECLARE v_utc_ts TIMESTAMP(0);
  DECLARE v_check BOOLEAN;
  DECLARE v_is_document_id_external BOOLEAN;
  DECLARE v_is_external_ref_required BOOLEAN;
  DECLARE v_is_invalid_json_blocked BOOLEAN;
  DECLARE v_is_valid_json BOOLEAN;
  DECLARE v_partition_num SMALLINT;

  -- Retrieve document type flags.
  SET (v_is_document_id_external, v_is_external_ref_required, v_is_invalid_json_blocked) =
    (
      SELECT
        is_document_id_external, is_external_ref_required, is_invalid_json_blocked
      FROM
        document_type
      WHERE
       document_type_id = p_document_type_id
      WITH CS
    );
  IF v_is_document_id_external IS NULL THEN
    SIGNAL SQLSTATE 'DS104' SET MESSAGE_TEXT = 'Document type not found';
  END IF;

  -- Check user is authorised to add document
  SET v_check = private.is_adder(p_document_type_id);

  -- Validate JSON document
  SET v_is_valid_json = private.is_json_document(p_json_document);
  IF NOT v_is_valid_json AND v_is_invalid_json_blocked THEN
    SIGNAL SQLSTATE 'DS201' SET MESSAGE_TEXT = 'Invalid JSON document';
  END IF;

  -- Validate tags JSON array
  IF p_tags_json_array IS NOT NULL THEN
    IF NOT private.is_json_array(p_tags_json_array) THEN
      SIGNAL SQLSTATE 'DS203' SET MESSAGE_TEXT = 'Invalid JSON array';
    END IF;
  END IF;

  -- Set document identifier (if unset)
  IF p_document_id IS NULL THEN
    IF v_is_document_id_external THEN
      SIGNAL SQLSTATE 'DS210' SET MESSAGE_TEXT = 'Document identifier must be specified';
    END IF;
    SET p_document_id = NEXT VALUE FOR document_id;
  ELSE
    IF NOT v_is_document_id_external THEN
      SIGNAL SQLSTATE 'DS211' SET MESSAGE_TEXT = 'Document identifier cannot be specified';
    END IF;
  END IF;

  -- Set the partition number based on hashed control value
  SET v_partition_num = private.get_partition_num(p_document_id);

  -- Perform updates
  BEGIN ATOMIC
    -- Set UTC time
    SET v_utc_ts = CURRENT_TIMESTAMP - CURRENT_TIMEZONE;

    -- Insert the index row
    INSERT INTO document_index(document_type_id, document_id, partition_num, inserted_utc_ts, is_valid_json)
    VALUES
      (p_document_type_id, p_document_id, v_partition_num, v_utc_ts, v_is_valid_json);

    -- Insert JSON row
    INSERT INTO document_json(document_type_id, document_id, partition_num, json_document)
    VALUES
      (p_document_type_id, p_document_id, v_partition_num, p_json_document);

    -- Process external reference
    IF p_external_ref IS NULL THEN
      IF v_is_external_ref_required THEN
        SIGNAL SQLSTATE 'DS214' SET MESSAGE_TEXT = 'External reference is required';  
      END IF;
    ELSE
      CALL add_external_ref(p_document_type_id, p_document_id, p_external_ref);
    END IF;

    -- Build all indexes
    FOR r AS
      SELECT index_id FROM json_index WHERE document_type_id = p_document_type_id AND NOT is_delete_pending WITH CS
    DO
      CALL private.add_index_entry(p_document_type_id, p_document_id, r.index_id, p_json_document);
    END FOR;
  
    -- Add audit entry
    CALL private.log_action('ADD_DOCUMENT', p_document_type_id, p_document_id, NULL, NULL, NULL);

    -- Set document tags
    IF p_tags_json_array IS NOT NULL THEN
      CALL jdoc.set_document_tags(p_document_type_id, p_document_id, p_tags_json_array);
    END IF;
  END;
END@
