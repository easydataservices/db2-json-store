# db2-json-store schema build instructions

This page describes how to create all schema objects from the Db2 command line.

See also:
  * [README.md](../README.md)


## Prerequisites

Connect to database as an appropriate administrative user.

Change to the ``db2`` subdirectory, then:
```
db2 -tvf ./schema_DOCSTORE/set_env.sql
db2 -tvf ./schema_DOCSTORE/tablespaces.sql
```

## Schema build

### Tables and views

These commands create all tables, views and sequences:
```
db2 -tf ./schema_DOCSTORE/table_AUDLOG.sql
db2 -tf ./schema_DOCSTORE/table_STOCON.sql
db2 -tf ./schema_DOCSTORE/table_EXTREF.sql
db2 -tf ./schema_DOCSTORE/table_DOCTYP.sql
db2 -tf ./schema_DOCSTORE/table_DOCIND.sql
db2 -tf ./schema_DOCSTORE/table_DOEXRE.sql
db2 -tf ./schema_DOCSTORE/table_DOJSON.sql
db2 -tf ./schema_DOCSTORE/table_JINDEX.sql
db2 -tf ./schema_DOCSTORE/table_JBIGIV.sql
db2 -tf ./schema_DOCSTORE/table_JDBLIV.sql
db2 -tf ./schema_DOCSTORE/table_JSTRIV.sql
db2 -tf ./schema_DOCSTORE/table_JINDCO.sql
db2 -tf ./schema_DOCSTORE/table_JINDHI.sql
db2 -tf ./schema_DOCSTORE/table_TAGZZZ.sql
db2 -tf ./schema_DOCSTORE/table_TADOVA.sql
db2 -tf ./schema_DOCSTORE/table_DOCTAG.sql
db2 -tf ./schema_DOCSTORE/table_EXRETA.sql

db2 -tf ./schema_DOCSTORE/view_JSON_DOCUMENT.sql

db2 -tf ./schema_DOCSTORE/sequence_DOCUMENT_ID.sql
db2 -tf ./schema_DOCSTORE/sequence_LOG_ID.sql
```

### Core components

The following commands create core modules needed for saving and retrieval JSON documents, also to support other optional functionality:
```
db2 -tf ./schema_DOCSTORE/module_PRIVATE.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_GET_PARTITION_NUM.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_JSON_DOCUMENT.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_JSON_ARRAY.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_JSON_PATH.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_TIDY_JSON_PATH.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_ADDER.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_REMOVER.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_VIEWER.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_TAG_DEFINER.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/function_IS_TAG_SETTER.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/procedure_ADD_INDEX_BIGINT_ENTRY.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/procedure_ADD_INDEX_DOUBLE_ENTRY.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/procedure_ADD_INDEX_VARCHAR_ENTRY.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/procedure_ADD_INDEX_ENTRY.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/procedure_REMOVE_INDEX_ENTRY.sql
db2 -td@ -f ./schema_DOCSTORE/module_PRIVATE/procedure_LOG_ACTION.sql

db2 -tf ./schema_DOCSTORE/module_JDOC.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/function_GET_TAGS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_ADD_EXTERNAL_REF.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_ADD_DOCUMENT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_REMOVE_DOCUMENT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/function_GET_DOCUMENT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/function_GET_DOCUMENTS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/function_GET_DOCUMENT_ARRAY_DOCUMENTS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_ADD_TAG.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_ADD_TAG_DOMAIN_VALUE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_REMOVE_TAG.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_REMOVE_TAG_DOMAIN_VALUE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_SET_DOCUMENT_TAGS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_UNSET_DOCUMENT_TAGS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_SET_EXTERNAL_REF_TAGS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/procedure_UNSET_EXTERNAL_REF_TAGS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/function_GET_DOCUMENT_TAGS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/function_GET_DOCUMENT_ARRAY_TAGS.sql
db2 -td@ -f ./schema_DOCSTORE/module_JDOC/function_GET_DOCUMENTS_WITH_TAG.sql

db2 -tf ./schema_DOCSTORE/module_ADMIN.sql
db2 -td@ -f ./schema_DOCSTORE/module_ADMIN/procedure_ADD_DOCUMENT_TYPE.sql
db2 -td@ -f ./schema_DOCSTORE/module_ADMIN/procedure_SET_DOCUMENT_ID_EXTERNAL.sql
db2 -td@ -f ./schema_DOCSTORE/module_ADMIN/procedure_SET_INVALID_JSON_BLOCKED.sql
db2 -td@ -f ./schema_DOCSTORE/module_ADMIN/procedure_SET_EXTERNAL_REF_REQUIRED.sql
db2 -td@ -f ./schema_DOCSTORE/module_ADMIN/procedure_SET_DUPLICATE_EXTERNAL_REF_BLOCKED.sql

db2 -tf ./schema_DOCSTORE/module_INFO.sql
db2 -td@ -f ./schema_DOCSTORE/module_INFO/function_DOCUMENT_TYPE_ID.sql
db2 -td@ -f ./schema_DOCSTORE/module_INFO/function_DOCUMENT_TYPE_NAME.sql
db2 -td@ -f ./schema_DOCSTORE/module_INFO/function_DOCUMENT_TAG_ID.sql
db2 -td@ -f ./schema_DOCSTORE/module_INFO/function_DOCUMENT_TAG_NAME.sql
db2 -td@ -f ./schema_DOCSTORE/module_INFO/function_EXTERNAL_REF_TAG_ID.sql
db2 -td@ -f ./schema_DOCSTORE/module_INFO/function_EXTERNAL_REF_TAG_NAME.sql
db2 -td@ -f ./schema_DOCSTORE/module_INFO/function_GET_INDEXES.sql
```

### Indexing components

Execute these commands to add JSON indexing support.
```
db2 -tf ./schema_DOCSTORE/module_BATCH.sql
db2 -td@ -f ./schema_DOCSTORE/module_BATCH/function_INDEX_LAST_PROCESSED_ID.sql
db2 -td@ -f ./schema_DOCSTORE/module_BATCH/procedure_UPDATE_METADATA.sql
db2 -td@ -f ./schema_DOCSTORE/module_BATCH/procedure_BUILD_INDEX.sql
db2 -td@ -f ./schema_DOCSTORE/module_BATCH/procedure_PURGE_INDEX.sql

db2 -td@ -f ./schema_DOCSTORE/module_ADMIN/procedure_ADD_INDEX.sql
db2 -td@ -f ./schema_DOCSTORE/module_ADMIN/procedure_REMOVE_INDEX.sql

db2 -tf ./schema_DOCSTORE/module_JINDEX.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_USABLE_INDEX_ID.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_UNINDEXED_BIGINT_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_UNINDEXED_DOUBLE_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_UNINDEXED_STRING_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_BIGINT_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_BIGINT_VALUES_EQ.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_BIGINT_VALUES_GE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_BIGINT_VALUES_GT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_BIGINT_VALUES_LE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_BIGINT_VALUES_LT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_BIGINT_VALUES_BETWEEN.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_DOUBLE_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_DOUBLE_VALUES_EQ.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_DOUBLE_VALUES_GE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_DOUBLE_VALUES_GT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_DOUBLE_VALUES_LE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_DOUBLE_VALUES_LT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_DOUBLE_VALUES_BETWEEN.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES_EQ.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES_GE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES_GT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES_LE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES_LT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES_BETWEEN.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_INDEXED_STRING_VALUES_LIKE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_BIGINT_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_BIGINT_VALUES_EQ.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_BIGINT_VALUES_GE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_BIGINT_VALUES_GT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_BIGINT_VALUES_LE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_BIGINT_VALUES_LT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_BIGINT_VALUES_BETWEEN.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_DOUBLE_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_DOUBLE_VALUES_EQ.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_DOUBLE_VALUES_GE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_DOUBLE_VALUES_GT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_DOUBLE_VALUES_LE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_DOUBLE_VALUES_LT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_DOUBLE_VALUES_BETWEEN.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES_EQ.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES_GE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES_GT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES_LE.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES_LT.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES_BETWEEN.sql
db2 -td@ -f ./schema_DOCSTORE/module_JINDEX/function_GET_STRING_VALUES_LIKE.sql
```

## Schema removal

If you want to drop the schema then run the following inside a Db2 shell (``db2 -t``):

```
ALTER TABLE audlog DROP RESTRICT ON DROP;
ALTER TABLE stocon DROP RESTRICT ON DROP;
ALTER TABLE extref DROP RESTRICT ON DROP;
ALTER TABLE doctyp DROP RESTRICT ON DROP;
ALTER TABLE docind DROP RESTRICT ON DROP;
ALTER TABLE doexre DROP RESTRICT ON DROP;
ALTER TABLE dojson DROP RESTRICT ON DROP;
ALTER TABLE jindex DROP RESTRICT ON DROP;
ALTER TABLE jbigiv DROP RESTRICT ON DROP;
ALTER TABLE jdbliv DROP RESTRICT ON DROP;
ALTER TABLE jstriv DROP RESTRICT ON DROP;
ALTER TABLE jindco DROP RESTRICT ON DROP;
ALTER TABLE jindhi DROP RESTRICT ON DROP;
ALTER TABLE tagzzz DROP RESTRICT ON DROP;
ALTER TABLE tadova DROP RESTRICT ON DROP;
ALTER TABLE doctag DROP RESTRICT ON DROP;
ALTER TABLE exreta DROP RESTRICT ON DROP;

DROP TABLE audlog;
DROP TABLE stocon;
DROP TABLE extref;
DROP TABLE doctyp;
DROP TABLE docind;
DROP TABLE doexre;
DROP TABLE dojson;
DROP TABLE jindex;
DROP TABLE jbigiv;
DROP TABLE jdbliv;
DROP TABLE jstriv;
DROP TABLE jindco;
DROP TABLE jindhi;
DROP TABLE tagzzz;
DROP TABLE tadova;
DROP TABLE doctag;
DROP TABLE exreta;

CALL ADMIN_DROP_SCHEMA('DOCSTORE', NULL, 'TEMP', 'DROP_SCHEMA');

DROP TABLESPACES dat_docstore, idx_docstore;

DROP TABLESPACES dat_docstore_0, dat_docstore_1, dat_docstore_2, dat_docstore_3, dat_docstore_4, dat_docstore_5, dat_docstore_6, dat_docstore_7;

DROP TABLESPACES idx_docstore_0, idx_docstore_1, idx_docstore_2, idx_docstore_3, idx_docstore_4, idx_docstore_5, idx_docstore_6, idx_docstore_7;

DROP TABLESPACES lob_docstore_0, lob_docstore_1, lob_docstore_2, lob_docstore_3, lob_docstore_4, lob_docstore_5, lob_docstore_6, lob_docstore_7;

```
