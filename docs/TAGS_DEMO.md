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
CALL jdoc.set_document_tags(1001, '["FRAUD_CHECK_PENDING"]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(1001));

DOCUMENT_ID          DOCUMENT_TYPE_ID TAG_ID TAG                            INSERTED_UTC_TS     VALUE                                                       
-------------------- ---------------- ------ ------------------------------ ------------------- ------------------------------------------------------------
                1001                2      1 FRAUD_CHECK_PENDING            2026-11-29-19.32.54 -                                                           

  1 record(s) selected.
```

## Set values tags

As user JEREMY, flag document 1001 as having cleared the fraud check with a risk score of 2:
```
CALL jdoc.set_document_tags(1001, '[["FRAUD_CHECK_SCORE", "2"], ["FRAUD_CHECK", "CLEAR"]]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(1001));

DOCUMENT_ID          DOCUMENT_TYPE_ID TAG_ID TAG                            INSERTED_UTC_TS     VALUE                                                       
-------------------- ---------------- ------ ------------------------------ ------------------- ------------------------------------------------------------
                1001                2      1 FRAUD_CHECK_PENDING            2026-11-29-19.32.54 -                                                           
                1001                2      2 FRAUD_CHECK                    2026-11-29-19.40.02 CLEAR                                                       
                1001                2      3 FRAUD_CHECK_SCORE              2026-11-29-19.40.02 2                                                           

  3 record(s) selected.
```

## Unset tag

As user JEREMY, unset the FRAUD_CHECK_PENDING tag:
```
CALL jdoc.unset_document_tags(1001, '["FRAUD_CHECK_PENDING"]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(1001));

DOCUMENT_ID          DOCUMENT_TYPE_ID TAG_ID TAG                            INSERTED_UTC_TS     VALUE                                                       
-------------------- ---------------- ------ ------------------------------ ------------------- ------------------------------------------------------------
                1001                2      2 FRAUD_CHECK                    2026-11-29-19.40.02 CLEAR                                                       
                1001                2      3 FRAUD_CHECK_SCORE              2026-11-29-19.40.02 2                                                           

  2 record(s) selected.
```

## Check audit log

```
SELECT
  log_id, log_utc_ts, CAST(user_name AS VARCHAR(20)) AS user_name, action, document_id, document_type_id, tag_id, index_id
FROM
  audit_log
WHERE
  log_utc_ts >= '2026-11-29-19.27.00'
ORDER BY
  log_id;

LOG_ID               LOG_UTC_TS          USER_NAME            ACTION                         DOCUMENT_ID          DOCUMENT_TYPE_ID TAG_ID INDEX_ID
-------------------- ------------------- -------------------- ------------------------------ -------------------- ---------------- ------ --------
                9012 2026-11-29-19.27.12 JEREMY               ADD_DOCUMENT_TAG                                  -                2      1        -
                9013 2026-11-29-19.27.22 JEREMY               ADD_DOCUMENT_TAG                                  -                2      2        -
                9014 2026-11-29-19.28.28 JEREMY               ADD_TAG_DOMAIN_VALUE                              -                2      2        -
                9015 2026-11-29-19.28.34 JEREMY               ADD_TAG_DOMAIN_VALUE                              -                2      2        -
                9016 2026-11-29-19.29.25 JEREMY               ADD_DOCUMENT_TAG                                  -                2      3        -
                9017 2026-11-29-19.32.54 JEREMY               SET_TAG                                        1001                2      1        -
                9018 2026-11-29-19.40.02 JEREMY               SET_TAG                                        1001                2      2        -
                9019 2026-11-29-19.40.02 JEREMY               SET_TAG                                        1001                2      3        -
                9020 2026-11-29-19.41.46 JEREMY               UNSET_TAG                                      1001                2      1        -

  9 record(s) selected.
```
