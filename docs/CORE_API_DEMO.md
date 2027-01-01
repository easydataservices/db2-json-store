# db2-json-store core API demo

This page shows how you can:
* Segment the JSON store by document type
* Add, retrieve and remove JSON documents
* Use tags with documents and external references
* Override default JSON store behaviour for a document type

## Overview

In this demo, we define two document types, and add some documents of each type to the JSON store.

The first document type, Schema, is used to store JSON Schema documents, i.e. metadata to describe other types of JSON documents held in the JSON store.

The second document type is Address. This is for documents that define a postal address.

## Setup

### Create security roles

As the database SECADM user, create security roles for the new document types:
```
CREATE ROLE schema_admin;
DB20000I  The SQL command completed successfully.

CREATE ROLE schema_viewer;
DB20000I  The SQL command completed successfully.

CREATE ROLE address_admin;
DB20000I  The SQL command completed successfully.

CREATE ROLE address_app;
DB20000I  The SQL command completed successfully.
```

### Grant roles

> Note: For the examples below, users must have been granted the roles necessary for the operations performed.

## API usage examples

### Add document types

As the admin user, add a new Schema document type with document type identifier 1:

```
CALL admin.add_document_type(1, 'Schema', 'SCHEMA_VIEWER', 'SCHEMA_ADMIN', 'SCHEMA_ADMIN', 'SCHEMA_ADMIN', 'SCHEMA_ADMIN');

  Return Status = 0
```

As the admin user, add a new Address document type with document type identifier 102:
```
CALL admin.add_document_type(102, 'Address', 'ADDRESS_APP', 'ADDRESS_APP', 'ADDRESS_APP', 'ADDRESS_ADMIN', 'ADDRESS_APP');

  Return Status = 0
```

### Change the Schema document type to use external document identifiers

The default behaviour for document types is to assign document identifiers from a JSON store internal sequence. However, in some cases it is desirable for identifiers to be assigned _externally_ by the user or application.

For example, in the case of the Schema document type, what we are storing in essentially reference data. We may want to assign new document identifiers externally, so that the identifiers are consistent across Production and Test systems.

In the case of dynamic data, we may sometimes prefer to assign identifiers generated within a related external system.

###### Example

As the admin user, change the Schema document type to require the document identifier of new documents to be assigned externally:
```
CALL admin.set_document_id_external(info.document_type_id('Schema'), TRUE);

  Return Status = 0
```

Note that (as above) we can use the INFO.DOCUMENT_TYPE_ID function to return a document type identifier, instead of supplying it directly. For example:
```
SELECT * FROM (VALUES(info.document_type_id('Address'))) AS t(document_type_id);

DOCUMENT_TYPE_ID
----------------
             102

  1 record(s) selected.
```

### Add a Schema document

As the admin user, add a Schema document that defines the JSON schema of the Address document type. Note that we set the external reference ``Address`` as a cross-reference.

```
CALL jdoc.add_document(info.document_type_id('Schema'), 1, 'Address', NULL, '{ "$id" : "https://example.com/address.schema.json", "$schema" : "https://json-schema.org/draft/2020-12/schema", "description" : "Address format", "type" : "object", "properties" : { "street_address" : { "type" : "string" }, "locality" : { "type" : "string" }, "region" : { "type" : "string" }, "postcode" : { "type" : "string" }, "country_code" : { "type" : "string" } } }');

  Value of output parameters
  --------------------------
  Parameter Name  : P_DOCUMENT_ID
  Parameter Value : 1

  Return Status = 0
```

Note also that we supplied a document identier, 1, in the second parameter. If we were to pass NULL instead, the call would fail with error ``DS210 Document identifier must be specified``.

### Add Address documents

When adding Address document, we use the same stored procedure call, but we must _not_ set the second parameter.

###### SQL example

```
CALL jdoc.add_document(info.document_type_id('Address'), NULL, 'CU1232', NULL, '{ "street_address" : "429 Remuera Road", "locality" : "Remuera", "region" : "Auckland", "postcode" : "1050", "country" : "NZ" }');

  Value of output parameters
  --------------------------
  Parameter Name  : P_DOCUMENT_ID
  Parameter Value : 1

  Return Status = 0
```

Note that the document identifier assigned here from the internal sequence is also 1, the same as we used for our Schema docuemnt above. JSON store documents are uniquely identified by a combination of document type and document identifiers. This is consistent with the design philosophy that every document type defines a fully independent tenant within the JSON store.

###### Java example

The following snippet demonstrates a similar call with the Java API:
```
  final short ADDRESS_DOCUMENT_TYPE_ID = 102;

  Document document = new Document(ADDRESS_DOCUMENT_TYPE_ID);
  document.setExternalRef("CU1232");
  document.setJsonDocument("{\"street_address\" : \"45 Moir Street\", \"locality\" : \"Mangawhai\", \"region\" : \"Northland\", \"postcode\" : \"0505\", \"country\" : \"NZ\"}");
  applicationDao.addDocument(document);

  System.out.println(document.getDocumentId());
```

However, when we test this code in a program we get an error, ``DS213 Disallowed duplicate external reference``:
```
jeremy@penguin:/mnt/chromeos/MyFiles/linux/git/db2-json-store/java$ java -cp dist/db2-json-store.jar:/opt/ibm/db2/V12.1/java/db2jcc4.jar com.easydataservices.open.db2jsonstore.Test
Exception in thread "main" com.ibm.db2.jcc.am.SqlException: DB2 SQL Error: SQLCODE=-438, SQLSTATE=DS213, SQLERRMC=Disallowed duplicate external reference, DRIVER=4.34.30
        at com.ibm.db2.jcc.am.b5.a(b5.java:815)
        at com.ibm.db2.jcc.am.b5.a(b5.java:66)
        at com.ibm.db2.jcc.am.b5.a(b5.java:140)
        at com.ibm.db2.jcc.am.kq.b(kq.java:2515)
        at com.ibm.db2.jcc.am.kq.c(kq.java:2496)
        at com.ibm.db2.jcc.t4.aa.n(aa.java:933)
        at com.ibm.db2.jcc.t4.aa.f(aa.java:152)
        at com.ibm.db2.jcc.t4.p.e(p.java:81)
        at com.ibm.db2.jcc.t4.au.k(au.java:175)
        at com.ibm.db2.jcc.am.kq.ao(kq.java:2457)
        at com.ibm.db2.jcc.am.kr.a(kr.java:4869)
        at com.ibm.db2.jcc.am.CallableStatement.b(CallableStatement.java:136)
        at com.ibm.db2.jcc.am.CallableStatement.a(CallableStatement.java:105)
        at com.ibm.db2.jcc.am.CallableStatement.execute(CallableStatement.java:95)
        at com.easydataservices.open.db2jsonstore.dao.ApplicationDao.addDocument(Unknown Source)
        at com.easydataservices.open.db2jsonstore.Test.process(Unknown Source)
        at com.easydataservices.open.db2jsonstore.Test.main(Unknown Source)
```

This is because the previous SQL example already inserted a document using the same external reference.

### Allow duplicate external references

By default, the JSON store blocks non-unique external references.

> __Why this behaviour?__
>
> The default behaviour assumes that an external reference is an alternative unique identifier for the same document in a related system. There are two situations where this assumption does not hold:
> 1. The external reference is indeed an alternative unique identifier for the document; however we hold multiple versions of the same document within the JSON store
> 1. The external reference is being used to identify a related, owning entity; in the case of our example here, this is the Customer with that Address.

###### Example

For the Address document type, we need to permit duplicate external references. As the admin user:
```
CALL admin.set_duplicate_external_ref_blocked(info.document_type_id('Address'), FALSE);

  Return Status = 0
```

> Note: Reversing this change will not only block new duplicates; any existing duplicates will remain.

The failed Java execution will now succeed when retried:

```
jeremy@penguin:/mnt/chromeos/MyFiles/linux/git/db2-json-store/java$ java -cp dist/db2-json-store.jar:/opt/ibm/db2/V12.1/java/db2jcc4.jar com.easydataservices.open.db2jsonstore.Test
5
```

## Define tags

Defining new tags is an occasional administration activity that would typically be related to a new application release. Tags can be defined for documents or for external references.

In the examples below, we use the SQL API to define tags for documents and external references with the Address document type. The user defining the tags must have the ADDRESS_ADMIN role already created.

###### Example: Define simple document tags

Simple tags are tags without a related value.

In the example below, we create 3 simple document tags to associate with addresses:
```
CALL jdoc.add_tag(102, 'DOCUMENT', 1, 'RURAL', FALSE, FALSE);

  Return Status = 0

CALL jdoc.add_tag(102, 'DOCUMENT', 2, 'DELIVERY_ADDRESS', FALSE, FALSE);

  Return Status = 0

CALL jdoc.add_tag(102, 'DOCUMENT', 3, 'INVOICE_ADDRESS', FALSE, FALSE);

  Return Status = 0
```

###### Example: Define external reference tag with domain values

Tags with domain values can only have values from a defined domain.

In the example below, we define an external reference tag with domain values to associate with customers:
```
CALL jdoc.add_tag(102, 'EXTERNAL_REF', 4, 'CUSTOMER_TYPE', TRUE, TRUE);

  Return Status = 0

CALL jdoc.add_tag_domain_value(102, 4, 'ORGANISATION');

  Return Status = 0

CALL jdoc.add_tag_domain_value(102, 4, 'INDIVIDUAL');

  Return Status = 0
```

###### Example: Define document tag with unrestricted values

Tags with unrestricted values can be associated with any value.

In the example below, we create a document tag that can hold a comment about an address: 
```
CALL jdoc.add_tag(102, 'DOCUMENT', 5, 'COMMENT', TRUE, FALSE);

  Return Status = 0
```

### Add an Address document with initial document tags

Document tags can be defined when adding new documents. This can be done using the SQL or the Java API.

Note that external reference tags must be set separately; they cannot be set when adding a document.

###### SQL example

```
CALL jdoc.add_document(102, NULL, 'CU6727', '["DELIVERY_ADDRESS", "RURAL", ["COMMENT", "Not sure this address is real?!"]]', '{"street_address" : "Reid Farm, River Road", "locality" : "RD3", "region" : "Cambridge", "postcode" : "3494", "country" : "NZ"}');

  Value of output parameters
  --------------------------
  Parameter Name  : P_DOCUMENT_ID
  Parameter Value : 6

  Return Status = 0
```

###### Java example

The following snippet demonstrates a similar call with the Java API:
```
  final short ADDRESS_DOCUMENT_TYPE_ID = 102;

  Document document = new Document(ADDRESS_DOCUMENT_TYPE_ID);
  document.setExternalRef("CU3619");
  Tags tags =
    new Tags.Builder()
      .addTag("DELIVERY_ADDRESS")
      .addTag("INVOICE_ADDRESS")
      .addTag("COMMENT", "Open weekdays 8.30am to 4.30pm")
      .build();
  document.setDocumentTags(tags);
  document.setJsonDocument("{\"street_address\" : \"101 Esk Street\", \"locality\" : \"Invercargill\", \"region\" : \"Southland\", \"postcode\" : \"9840\", \"country\" : \"NZ\"}");
  applicationDao.addDocument(document);

  System.out.println(document.getDocumentId());
```

Example execution:
```
jeremy@penguin:/mnt/chromeos/MyFiles/linux/git/db2-json-store/java$ java -cp dist/db2-json-store.jar:/opt/ibm/db2/V12.1/java/db2jcc4.jar com.easydataservices.open.db2jsonstore.Test
8
```

## Update document tags

Document tags can be set or unset for existing documents.

###### SQL example

```
CALL jdoc.set_document_tags(102, 1, '["DELIVERY_ADDRESS", ["COMMENT", "Use side door"]]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(102, 1));

DOCUMENT_TYPE_ID DOCUMENT_ID          TAG_ID TAG                            VALUE                                                        TAG_TYPE             INSERTED_UTC_TS    
---------------- -------------------- ------ ------------------------------ ------------------------------------------------------------ -------------------- -------------------
             102                    1      2 DELIVERY_ADDRESS               -                                                            DOCUMENT             2027-01-01-22.23.57
             102                    1      5 COMMENT                        Use side door                                                DOCUMENT             2027-01-01-22.23.57

  2 record(s) selected.
```

## Unset document tags

We can remove existing document tags.

###### SQL example

```
CALL jdoc.unset_document_tags(102, 6, '["COMMENT", "RURAL"]');

  Return Status = 0

SELECT * FROM TABLE(jdoc.get_document_tags(102, 6));

DOCUMENT_TYPE_ID DOCUMENT_ID          TAG_ID TAG                            VALUE                                                        TAG_TYPE             INSERTED_UTC_TS    
---------------- -------------------- ------ ------------------------------ ------------------------------------------------------------ -------------------- -------------------
             102                    6      2 DELIVERY_ADDRESS               -                                                            DOCUMENT             2027-01-01-21.52.28

  1 record(s) selected.
```

## Search for documents with tag

Use table function JDOC.GET_DOCUMENTS_WITH_TAG to find which documents have a particular tag:
```
CALL jdoc.set_document_tags(102, 1003, '[["FRAUD_CHECK_SCORE", "1"], ["FRAUD_CHECK", "CLEAR"]]');

SELECT * FROM TABLE(jdoc.get_documents_with_tag(102, info.document_tag_id(102, 'COMMENT')));

DOCUMENT_TYPE_ID DOCUMENT_ID          TAG_ID VALUE                                                        TAG_TYPE            
---------------- -------------------- ------ ------------------------------------------------------------ --------------------
             102                    8      5 Open weekdays 8.30am to 4.30pm                               DOCUMENT            
             102                    1      5 Use side door                                                DOCUMENT            

  2 record(s) selected.
```

## Check audit log

```
SELECT
  log_id, log_utc_ts, CAST(user_name AS VARCHAR(20)) AS user_name, action, document_type_id, document_id, external_ref_id, tag_id, index_id
FROM
  audit_log
ORDER BY
  log_id;

LOG_ID               LOG_UTC_TS          USER_NAME            ACTION                                   DOCUMENT_TYPE_ID DOCUMENT_ID          EXTERNAL_REF_ID      TAG_ID INDEX_ID
-------------------- ------------------- -------------------- ---------------------------------------- ---------------- -------------------- -------------------- ------ --------
                   1 2027-01-01-19.37.08 JEREMY               ADD_DOCUMENT_TYPE                                       1                    -                    -      -        -
                   2 2027-01-01-19.37.13 JEREMY               ADD_DOCUMENT_TYPE                                     102                    -                    -      -        -
                   3 2027-01-01-19.49.17 JEREMY               SET_DOCUMENT_ID_EXTERNAL                                1                    -                    -      -        -
                   4 2027-01-01-20.43.12 JEREMY               ADD_EXTERNAL_REF                                        1                    -                    1      -        -
                   5 2027-01-01-20.43.12 JEREMY               ADD_DOCUMENT                                            1                    1                    -      -        -
                   6 2027-01-01-20.50.54 JEREMY               ADD_EXTERNAL_REF                                      102                    -                    1      -        -
                   7 2027-01-01-20.50.54 JEREMY               ADD_DOCUMENT                                          102                    1                    -      -        -
                   8 2027-01-01-21.07.11 JEREMY               ADD_EXTERNAL_REF                                      102                    -                    2      -        -
                   9 2027-01-01-21.07.11 JEREMY               ADD_DOCUMENT                                          102                    2                    -      -        -
                  12 2027-01-01-21.14.39 JEREMY               UNSET_DUPLICATE_EXTERNAL_REF_BLOCKED                  102                    -                    -      -        -
                  13 2027-01-01-21.15.09 JEREMY               ADD_EXTERNAL_REF                                      102                    -                    5      -        -
                  14 2027-01-01-21.15.09 JEREMY               ADD_DOCUMENT                                          102                    5                    -      -        -
                  15 2027-01-01-21.47.56 JEREMY               ADD_DOCUMENT_TAG                                      102                    -                    -      1        -
                  16 2027-01-01-21.48.10 JEREMY               ADD_DOCUMENT_TAG                                      102                    -                    -      2        -
                  17 2027-01-01-21.48.19 JEREMY               ADD_DOCUMENT_TAG                                      102                    -                    -      3        -
                  18 2027-01-01-21.48.45 JEREMY               ADD_EXTERNAL_REF_TAG                                  102                    -                    -      4        -
                  19 2027-01-01-21.48.51 JEREMY               ADD_TAG_DOMAIN_VALUE                                  102                    -                    -      4        -
                  20 2027-01-01-21.48.54 JEREMY               ADD_TAG_DOMAIN_VALUE                                  102                    -                    -      4        -
                  21 2027-01-01-21.49.07 JEREMY               ADD_DOCUMENT_TAG                                      102                    -                    -      5        -
                  22 2027-01-01-21.52.28 JEREMY               ADD_EXTERNAL_REF                                      102                    -                    6      -        -
                  23 2027-01-01-21.52.28 JEREMY               ADD_DOCUMENT                                          102                    6                    -      -        -
                  24 2027-01-01-21.52.28 JEREMY               SET_TAG                                               102                    6                    -      5        -
                  25 2027-01-01-21.52.28 JEREMY               SET_TAG                                               102                    6                    -      2        -
                  26 2027-01-01-21.52.28 JEREMY               SET_TAG                                               102                    6                    -      1        -
                  27 2027-01-01-21.57.38 JEREMY               ADD_EXTERNAL_REF                                      102                    -                    7      -        -
                  28 2027-01-01-21.57.38 JEREMY               ADD_DOCUMENT                                          102                    7                    -      -        -
                  29 2027-01-01-21.57.38 JEREMY               SET_TAG                                               102                    7                    -      2        -
                  30 2027-01-01-21.57.38 JEREMY               SET_TAG                                               102                    7                    -      3        -
                  31 2027-01-01-22.02.49 JEREMY               ADD_EXTERNAL_REF                                      102                    -                    8      -        -
                  32 2027-01-01-22.02.49 JEREMY               ADD_DOCUMENT                                          102                    8                    -      -        -
                  33 2027-01-01-22.02.49 JEREMY               SET_TAG                                               102                    8                    -      5        -
                  34 2027-01-01-22.02.49 JEREMY               SET_TAG                                               102                    8                    -      2        -
                  35 2027-01-01-22.02.49 JEREMY               SET_TAG                                               102                    8                    -      3        -
                  36 2027-01-01-22.23.57 JEREMY               SET_TAG                                               102                    1                    -      5        -
                  37 2027-01-01-22.23.57 JEREMY               SET_TAG                                               102                    1                    -      2        -
                  38 2027-01-01-22.28.42 JEREMY               UNSET_TAG                                             102                    6                    -      5        -
                  39 2027-01-01-22.28.42 JEREMY               UNSET_TAG                                             102                    6                    -      1        -
                  40 2027-01-01-22.28.43 JEREMY               UNSET_TAG                                             102                    6                    -      5        -
                  41 2027-01-01-22.28.43 JEREMY               UNSET_TAG                                             102                    6                    -      1        -
                  42 2027-01-01-22.37.10 JEREMY               SET_TAG                                               102                    1                    -      5        -

  40 record(s) selected.
```
