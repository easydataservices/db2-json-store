ALTER MODULE jdoc
ADD PROCEDURE unset_document_tags(p_document_id BIGINT, p_tags_json_array VARCHAR(2000))
BEGIN
  DECLARE v_utc_ts TIMESTAMP(0);
  DECLARE v_document_type_id SMALLINT;
  DECLARE v_check BOOLEAN;

  -- Look up document type
  SET v_document_type_id =
    (SELECT document_type_id FROM document_index WHERE document_id = p_document_id AND deleted_utc_ts IS NULL WITH CS);
  IF v_document_type_id IS NULL THEN
    SIGNAL SQLSTATE 'DS104' SET MESSAGE_TEXT = 'Document not found';
  END IF;

  -- Check user is authorised to set tags
  SET v_check = private.is_tag_setter(v_document_type_id);

  -- Validate tags JSON array
  IF p_tags_json_array IS NOT NULL THEN
    IF NOT private.is_json_array(p_tags_json_array) THEN
      SIGNAL SQLSTATE 'DS202' SET MESSAGE_TEXT = 'Invalid JSON array';
    END IF;
  END IF;

  -- Perform updates
  BEGIN ATOMIC
    -- Set UTC time
    SET v_utc_ts = CURRENT_TIMESTAMP - CURRENT_TIMEZONE;

    -- Insert JSON tags
    IF p_tags_json_array IS NOT NULL THEN
      FOR r AS
        SELECT
          t.tag_id,
          p.value,
          CASE WHEN c.tag_id IS NULL THEN FALSE ELSE TRUE END AS is_existing_tag
        FROM
          TABLE(get_tags(p_tags_json_array)) AS p
            LEFT OUTER JOIN
          tag AS t
            ON
              t.document_type_id = v_document_type_id AND
              t.tag = p.tag AND
              t.tag_type = 'DOCUMENT'
            LEFT OUTER JOIN
          document_tag AS c
            ON
              c.document_id = p_document_id AND
              c.document_type_id = v_document_type_id AND
              c.tag_id = t.tag_id AND
              c.deleted_utc_ts IS NULL
      DO
        -- Validate tags
        IF r.tag_id IS NULL THEN
          SIGNAL SQLSTATE 'DS204' SET MESSAGE_TEXT = 'Invalid document tag';
        END IF; 
        IF r.value IS NOT NULL THEN
          SIGNAL SQLSTATE 'DS209' SET MESSAGE_TEXT = 'Tag value cannot be specified for unset';
        END IF; 

        -- End timestamp current value tags if the new tag has a different value
        IF r.is_existing_tag THEN
          UPDATE document_tag
          SET
            deleted_utc_ts = v_utc_ts - 1 SECOND
          WHERE
            document_id = p_document_id AND
            document_type_id = v_document_type_id AND
            tag_id = r.tag_id AND
            deleted_utc_ts IS NULL;
        END IF;
  
        -- Add audit entry
        CALL private.log_action('UNSET_TAG', NULL, p_document_id, v_document_type_id, r.tag_id, NULL);
      END FOR;
    END IF;
  END;
END@
