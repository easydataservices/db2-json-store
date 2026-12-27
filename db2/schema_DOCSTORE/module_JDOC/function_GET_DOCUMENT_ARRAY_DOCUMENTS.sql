ALTER MODULE jdoc
ADD FUNCTION get_document_array_documents(p_document_type_id SMALLINT, p_document_id_array document_id_array)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    inserted_utc_ts TIMESTAMP(0),
    external_ref VARCHAR(30),
    is_valid_json BOOLEAN,
    json_document CLOB(2M)
  )
BEGIN
  FOR r AS
    SELECT
      document_type_id, document_id, inserted_utc_ts, external_ref, is_valid_json, json_document
    FROM
     (
       SELECT
          d.*
        FROM
          json_document AS d
            INNER JOIN
          (
            SELECT DISTINCT t.document_id FROM UNNEST(p_document_id_array) AS t(document_id)
          ) AS a(document_id)
            ON
              a.document_id = d.document_id
        WHERE
          document_type_id = p_document_type_id
      )
    WHERE
      private.is_viewer(document_type_id)
    WITH CS
  DO
    PIPE (r.document_type_id, r.document_id, r.inserted_utc_ts, r.external_ref, r.is_valid_json, r.json_document);
  END FOR;
  RETURN;
END@
