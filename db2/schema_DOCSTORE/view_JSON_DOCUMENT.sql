CREATE OR REPLACE VIEW json_document
(
  document_id, inserted_utc_ts, document_type_id, external_ref, is_valid_json, json_document
) AS
SELECT
  i.document_id, i.inserted_utc_ts, i.document_type_id, r.external_ref, i.is_valid_json, j.json_document
FROM
  document_index AS i
    INNER JOIN
  document_json AS j
    ON
      j.document_type_id = i.document_type_id AND
      j.document_id = i.document_id AND
      j.partition_num = i.partition_num AND
      i.deleted_utc_ts IS NULL
    LEFT OUTER JOIN
  (
    SELECT
      d.document_type_id, d.document_id, e.external_ref
    FROM
      document_external_ref AS d
        INNER JOIN
      external_ref AS e
        ON
          e.document_type_id = d.document_type_id AND
          e.external_ref_id = d.external_ref_id
  ) AS r
    ON
      r.document_type_id = i.document_type_id AND
      r.document_id = i.document_id;
