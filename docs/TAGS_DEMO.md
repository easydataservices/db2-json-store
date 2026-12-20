# db2-json-store tags demo with SQL API

## Define tags

As user JEREMY, define some tags:
```
-- Add a simple tag
CALL jdoc.add_tag(2, 'DOCUMENT', 1, 'FRAUD_CHECK_PENDING', FALSE, FALSE);

  Return Status = 0

-- Add another tag with a domain value
CALL jdoc.add_tag(2, 'DOCUMENT', 2, 'FRAUD_CHECK', TRUE, TRUE);

  Return Status = 0

CALL jdoc.add_tag_domain_value(2, 2, 'CLEAR');

  Return Status = 0

CALL jdoc.add_tag_domain_value(2, 2, 'FLAGGED');

  Return Status = 0

-- Add a third tag with an unrestricted value
CALL jdoc.add_tag(2, 'DOCUMENT', 3, 'FRAUD_CHECK_SCORE', TRUE, FALSE);

  Return Status = 0
```

## Set simple tag

As user JEREMY, flag document 1001 for a fraud check:
```
CALL jdoc.set_document_tags(2, 1001, '["FRAUD_CHECK_PENDING"]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(2, 1001));

DOCUMENT_TYPE_ID DOCUMENT_ID          TAG_ID TAG                            INSERTED_UTC_TS     VALUE                                                       
---------------- -------------------- ------ ------------------------------ ------------------- ------------------------------------------------------------
               2                 1001      1 FRAUD_CHECK_PENDING            2026-12-20-18.00.14 -                                                           

  1 record(s) selected.
```

## Set values tags

As user JEREMY, flag document 1001 as having cleared the fraud check with a risk score of 2:
```
CALL jdoc.set_document_tags(2, 1001, '[["FRAUD_CHECK_SCORE", "2"], ["FRAUD_CHECK", "CLEAR"]]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(2, 1001));

DOCUMENT_TYPE_ID DOCUMENT_ID          TAG_ID TAG                            INSERTED_UTC_TS     VALUE                                                       
---------------- -------------------- ------ ------------------------------ ------------------- ------------------------------------------------------------
               2                 1001      1 FRAUD_CHECK_PENDING            2026-12-20-18.00.14 -                                                           
               2                 1001      2 FRAUD_CHECK                    2026-12-20-18.00.39 CLEAR                                                       
               2                 1001      3 FRAUD_CHECK_SCORE              2026-12-20-18.00.39 2                                                           

  3 record(s) selected.
```

## Unset tag

As user JEREMY, unset the FRAUD_CHECK_PENDING tag:
```
CALL jdoc.unset_document_tags(2, 1001, '["FRAUD_CHECK_PENDING"]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(2, 1001));

DOCUMENT_TYPE_ID DOCUMENT_ID          TAG_ID TAG                            INSERTED_UTC_TS     VALUE                                                       
---------------- -------------------- ------ ------------------------------ ------------------- ------------------------------------------------------------
               2                 1001      2 FRAUD_CHECK                    2026-12-20-18.00.39 CLEAR                                                       
               2                 1001      3 FRAUD_CHECK_SCORE              2026-12-20-18.00.39 2                                                           

  2 record(s) selected.
```

## Search for documents with tag

Use table function JDOC.GET_DOCUMENTS_WITH_TAG to find which documents have a particular tag:
```
CALL jdoc.set_document_tags(2, 1003, '[["FRAUD_CHECK_SCORE", "1"], ["FRAUD_CHECK", "CLEAR"]]');

SELECT * FROM TABLE(jdoc.get_documents_with_tag(2, info.document_tag_id(2, 'FRAUD_CHECK_SCORE')));

DOCUMENT_TYPE_ID DOCUMENT_ID          P_TAG_ID TAG_VALUE                                                    TAG_INSERTED_UTC_TS
---------------- -------------------- -------- ------------------------------------------------------------ -------------------
               2                 1001        2 CLEAR                                                        2026-12-20-18.00.39
               2                 1003        2 CLEAR                                                        2026-12-20-18.06.24

  2 record(s) selected.
```

## Check audit log

```
SELECT
  log_id, log_utc_ts, CAST(user_name AS VARCHAR(20)) AS user_name, action, document_type_id, document_id, external_ref_id, tag_id, index_id
FROM
  audit_log
WHERE
  log_id > 9016
ORDER BY
  log_id;

LOG_ID               LOG_UTC_TS          USER_NAME            ACTION                         DOCUMENT_TYPE_ID DOCUMENT_ID          EXTERNAL_REF_ID      TAG_ID INDEX_ID
-------------------- ------------------- -------------------- ------------------------------ ---------------- -------------------- -------------------- ------ --------
                9017 2026-12-20-17.59.54 JEREMY               ADD_DOCUMENT_TAG                              2                    -                    -      1        -
                9018 2026-12-20-17.59.58 JEREMY               ADD_DOCUMENT_TAG                              2                    -                    -      2        -
                9019 2026-12-20-18.00.02 JEREMY               ADD_TAG_DOMAIN_VALUE                          2                    -                    -      2        -
                9020 2026-12-20-18.00.05 JEREMY               ADD_TAG_DOMAIN_VALUE                          2                    -                    -      2        -
                9021 2026-12-20-18.00.09 JEREMY               ADD_DOCUMENT_TAG                              2                    -                    -      3        -
                9022 2026-12-20-18.00.14 JEREMY               SET_TAG                                       2                 1001                    -      1        -
                9023 2026-12-20-18.00.39 JEREMY               SET_TAG                                       2                 1001                    -      2        -
                9024 2026-12-20-18.00.39 JEREMY               SET_TAG                                       2                 1001                    -      3        -
                9025 2026-12-20-18.01.03 JEREMY               UNSET_TAG                                     2                 1001                    -      1        -
                9026 2026-12-20-18.06.24 JEREMY               SET_TAG                                       2                 1003                    -      2        -
                9027 2026-12-20-18.06.24 JEREMY               SET_TAG                                       2                 1003                    -      3        -

  11 record(s) selected.
```
