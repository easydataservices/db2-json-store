ALTER MODULE jdoc
ADD PROCEDURE set_document_tags(p_document_id BIGINT, p_tags_json_array VARCHAR(2000))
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
          t.is_value_required,
          t.is_domain_checked,
          p.value,
          v.domain_value,
          CASE WHEN c.tag_id IS NULL THEN FALSE ELSE TRUE END AS is_existing_tag,
          c.value AS current_value
        FROM
          TABLE(get_tags(p_tags_json_array)) AS p
            LEFT OUTER JOIN
          tag AS t
            ON
              t.document_type_id = v_document_type_id AND
              t.tag = p.tag AND
              t.tag_type = 'DOCUMENT' AND
              t.deleted_utc_ts IS NULL
            LEFT OUTER JOIN
          tag_domain_value AS v
            ON
              v.document_type_id = v_document_type_id AND
              v.tag_id = t.tag_id AND
              v.domain_value = p.value AND
              v.deleted_utc_ts IS NULL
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
        IF r.is_value_required AND r.value IS NULL THEN
          SIGNAL SQLSTATE 'DS206' SET MESSAGE_TEXT = 'Tag requires a value';
        END IF; 
        IF NOT r.is_value_required AND r.value IS NOT NULL THEN
          SIGNAL SQLSTATE 'DS207' SET MESSAGE_TEXT = 'Tag does not permit a value';
        END IF; 
        IF r.is_domain_checked AND r.domain_value IS NULL THEN
          SIGNAL SQLSTATE 'DS208' SET MESSAGE_TEXT = 'Tag value is not in value domain';
        END IF;

        -- End timestamp current value tags if the new tag has a different value
        IF r.is_existing_tag AND r.value != r.current_value THEN
          UPDATE document_tag
          SET
            deleted_utc_ts = v_utc_ts - 1 SECOND
          WHERE
            document_id = p_document_id AND
            document_type_id = v_document_type_id AND
            tag_id = r.tag_id AND
            deleted_utc_ts IS NULL;
        END IF;

        -- Insert a new tag if it does not already exist or exists with a different value
        IF
        (
          (NOT r.is_value_required AND NOT r.is_existing_tag) OR
          (r.is_value_required AND r.value IS DISTINCT FROM r.current_value)
        ) THEN
          INSERT INTO document_tag(document_id, document_type_id, tag_id, inserted_utc_ts, value)
          VALUES
            (p_document_id, v_document_type_id, r.tag_id, v_utc_ts, r.value);
  
          -- Add audit entry
          CALL private.log_action('SET_TAG', NULL, p_document_id, v_document_type_id, r.tag_id, NULL);
        END IF;
      END FOR;
    END IF;
  END;
END@
