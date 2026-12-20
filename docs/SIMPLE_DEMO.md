# db2-json-store simple demo with SQL API

This page shows some simple usage examples using the SQL API. For further details of supported procedures and functions see [module_JDOC.sql](../db2/schema_DOCSTORE/module_JDOC.sql) and [module_INFO.sql](../db2/schema_DOCSTORE/module_INFO.sql).

See also:
  * [README.md](../README.md)

---

In these examples, the database security administrator (SECADM) user creates and assigns roles to user JEREMY. An admin user configures a document type, specifying the new roles to allow insertion, deletion and retrieval of documents of that document type. User JEREMY then adds, views and removes various JSON documents in the document store.

## Create security roles

As the SECADM user, create security roles for an Organisation document type:
```
CREATE ROLE view_organisation;
DB20000I  The SQL command completed successfully.

CREATE ROLE add_organisation;
DB20000I  The SQL command completed successfully.

CREATE ROLE remove_organisation;
DB20000I  The SQL command completed successfully.

CREATE ROLE define_tag_organisation;
DB20000I  The SQL command completed successfully.

CREATE ROLE set_tag_organisation;
DB20000I  The SQL command completed successfully.

GRANT ROLE view_organisation TO USER JEREMY;
DB20000I  The SQL command completed successfully.

GRANT ROLE add_organisation TO USER JEREMY;
DB20000I  The SQL command completed successfully.

GRANT ROLE remove_organisation TO USER JEREMY;
DB20000I  The SQL command completed successfully.

GRANT ROLE define_tag_organisation TO USER JEREMY;
DB20000I  The SQL command completed successfully.

GRANT ROLE set_tag_organisation TO USER JEREMY;
DB20000I  The SQL command completed successfully.
```

## Add organisation document type

As the admin user, add a new Organisation document type:
```
CALL admin.add_document_type(1, 'Organisation', 'VIEW_ORGANISATION', 'ADD_ORGANISATION', 'REMOVE_ORGANISATION', 'DEFINE_TAG_ORGANISATION', 'SET_TAG_ORGANISATION');

  Return Status = 0
```

## Add and retrieve JSON documents

This section shows a few different scenarios and features.

As user JEREMY:
```
-- Add a document
CALL jdoc.add_document(1, NULL, '2026v1_ACME', null, '{"name" : "ACME Corp", "sector" : "Conglomerate", "account_num" : 1234}');

  Value of output parameters
  --------------------------
  Parameter Name  : P_DOCUMENT_ID
  Parameter Value : 1

  Return Status = 0

-- Add another document
CALL jdoc.add_document(1, NULL, '2025v1_CleanFresh', null, '{"name" : "Clean & Fresh Grocers", "sector" : "Supermarket", "account_num" : 8213}');

  Value of output parameters
  --------------------------
  Parameter Name  : P_DOCUMENT_ID
  Parameter Value : 2

  Return Status = 0

-- Retrieve a document
SELECT
  document_type_id,
  document_id,
  inserted_utc_ts,
  info.document_type_name(document_type_id) AS document_type_name,
  external_ref,
  cast(json_document AS VARCHAR(85)) AS json_document
FROM
  TABLE(jdoc.get_document(1, 1));

DOCUMENT_TYPE_ID DOCUMENT_ID          INSERTED_UTC_TS     DOCUMENT_TYPE_NAME             EXTERNAL_REF                   JSON_DOCUMENT                                                                        
---------------- -------------------- ------------------- ------------------------------ ------------------------------ -------------------------------------------------------------------------------------
               1                    1 2026-12-20-17.38.56 Organisation                   2026v1_ACME                    {"name" : "ACME Corp", "sector" : "Conglomerate", "account_num" : 1234}              

  1 record(s) selected.

-- Remove a document
CALL jdoc.remove_document(1, 1);

  Return Status = 0

-- Retrieve a document
SELECT
  document_type_id,
  document_id,
  inserted_utc_ts,
  info.document_type_name(document_type_id) AS document_type_name,
  external_ref,
  cast(json_document AS VARCHAR(85)) AS json_document
FROM
  TABLE(jdoc.get_document(1, 2));

DOCUMENT_TYPE_ID DOCUMENT_ID          INSERTED_UTC_TS     DOCUMENT_TYPE_NAME             EXTERNAL_REF                   JSON_DOCUMENT                                                                        
---------------- -------------------- ------------------- ------------------------------ ------------------------------ -------------------------------------------------------------------------------------
               1                    2 2026-12-20-17.39.04 Organisation                   2025v1_CleanFresh              {"name" : "Clean & Fresh Grocers", "sector" : "Supermarket", "account_num" : 8213}   

  1 record(s) selected.

-- Retrieve the removed document
SELECT
  document_type_id,
  document_id,
  inserted_utc_ts,
  info.document_type_name(document_type_id) AS document_type_name,
  external_ref,
  cast(json_document AS VARCHAR(85)) AS json_document
FROM
  TABLE(jdoc.get_document(1, 1));

DOCUMENT_ID          INSERTED_UTC_TS     DOCUMENT_TYPE_NAME             EXTERNAL_REF                   JSON_DOCUMENT                                                                        
-------------------- ------------------- ------------------------------ ------------------------------ -------------------------------------------------------------------------------------

  0 record(s) selected.

-- Attempt to add an updated document for organisation name change, using duplicate reference
CALL jdoc.add_document(1, NULL, '2025v1_CleanFresh', null, '{"name" : "Clean & Fresh", "sector" : "Supermarket", "account_num" : 8213}');
SQL0438N  Application raised error or warning with diagnostic text: 
"Disallowed duplicate EXTERNAL_REF".  SQLSTATE=DS301
```

As admin user:
```
-- Allow duplicate external references for the document type
CALL admin.set_duplicate_external_ref_blocked(1, FALSE);

  Return Status = 0
```
> Note: Reversing this change will not only block further duplicates; any existing duplicates will remain.

As user JEREMY:
```
-- Attempt to add an updated document for organisation name change, using duplicate reference 
CALL jdoc.add_document(1, NULL, '2025v1_CleanFresh', null, '{"name" : "Clean & Fresh", "sector" : "Supermarket", "account_num" : 8213}');

  Value of output parameters
  --------------------------
  Parameter Name  : P_DOCUMENT_ID
  Parameter Value : 4

  Return Status = 0

-- Attempt to add a document with incorrect JSON
CALL jdoc.add_document(1, NULL, 'myBadJson', null, '{"name" : "Bad Boyz Inc", "sector" : bogus}');
SQL0438N  Application raised error or warning with diagnostic text: "Invalid 
JSON document".  SQLSTATE=DS201
```

As admin user:
```
-- Permit incorrect JSON to be stored for the document type
CALL admin.set_invalid_json_blocked(1, FALSE);
DB20000I  The SQL command completed successfully.

  Return Status = 0
```

As user JEREMY:
```
-- Attempt to add a document with incorrect JSON
CALL jdoc.add_document(1, NULL, 'myBadJson', null, '{"name" : "Bad Boyz Inc", "sector" : bogus}');

  Value of output parameters
  --------------------------
  Parameter Name  : P_DOCUMENT_ID
  Parameter Value : 5

  Return Status = 0
```

As admin user:
```
-- Display all documents of a specified document type:
SELECT
  d.document_type_id,
  d.document_id,
  d.inserted_utc_ts,
  info.document_type_name(d.document_type_id) AS document_type_name,
  d.external_ref,
  d.is_valid_json,
  CAST(d.json_document AS VARCHAR(85)) AS json_document
FROM
  TABLE(jdoc.get_documents(info.document_type_id('Organisation'))) AS s
    CROSS JOIN
  TABLE(jdoc.get_document(s.document_type_id, s.document_id)) AS d;

DOCUMENT_TYPE_ID DOCUMENT_ID          INSERTED_UTC_TS     DOCUMENT_TYPE_NAME             EXTERNAL_REF                   IS_VALID_JSON JSON_DOCUMENT                                                                        
---------------- -------------------- ------------------- ------------------------------ ------------------------------ ------------- -------------------------------------------------------------------------------------
               1                    2 2026-12-20-17.39.04 Organisation                   2025v1_CleanFresh                          1 {"name" : "Clean & Fresh Grocers", "sector" : "Supermarket", "account_num" : 8213}   
               1                    4 2026-12-20-17.40.38 Organisation                   2025v1_CleanFresh                          1 {"name" : "Clean & Fresh", "sector" : "Supermarket", "account_num" : 8213}           
               1                    5 2026-12-20-17.41.49 Organisation                   myBadJson                                  0 {"name" : "Bad Boyz Inc", "sector" : bogus}                                          

  3 record(s) selected.
```

## Check audit log

```
SELECT
  log_id, log_utc_ts, CAST(user_name AS VARCHAR(20)) AS user_name, action, document_type_id, document_id, external_ref_id, tag_id, index_id
FROM
  audit_log
ORDER BY
  log_id;

LOG_ID               LOG_UTC_TS          USER_NAME            ACTION                         DOCUMENT_TYPE_ID DOCUMENT_ID          EXTERNAL_REF_ID      TAG_ID INDEX_ID
-------------------- ------------------- -------------------- ------------------------------ ---------------- -------------------- -------------------- ------ --------
                   1 2026-12-20-17.38.48 JEREMY               ADD_DOCUMENT_TYPE                             1                    -                    -      -        -
                   2 2026-12-20-17.38.56 JEREMY               ADD_EXTERNAL_REF                              1                    -                    1      -        -
                   3 2026-12-20-17.38.57 JEREMY               ADD_DOCUMENT                                  1                    1                    -      -        -
                   4 2026-12-20-17.39.04 JEREMY               ADD_EXTERNAL_REF                              1                    -                    2      -        -
                   5 2026-12-20-17.39.04 JEREMY               ADD_DOCUMENT                                  1                    2                    -      -        -
                   6 2026-12-20-17.39.28 JEREMY               REMOVE_DOCUMENT                               1                    1                    -      -        -
                   8 2026-12-20-17.40.30 JEREMY               ALLOW_DUPLICATE_REF                           1                    -                    -      -        -
                   9 2026-12-20-17.40.38 JEREMY               ADD_EXTERNAL_REF                              1                    -                    4      -        -
                  10 2026-12-20-17.40.38 JEREMY               ADD_DOCUMENT                                  1                    4                    -      -        -
                  11 2026-12-20-17.41.43 JEREMY               ALLOW_INVALID_JSON                            1                    -                    -      -        -
                  12 2026-12-20-17.41.49 JEREMY               ADD_EXTERNAL_REF                              1                    -                    5      -        -
                  13 2026-12-20-17.41.49 JEREMY               ADD_DOCUMENT                                  1                    5                    -      -        -

  12 record(s) selected.
```
