-- Table EXTERNAL_REF

CREATE TABLE extref
(
  document_type_id SMALLINT NOT NULL,
  external_ref_id BIGINT NOT NULL,
  external_ref VARCHAR(60) NOT NULL,
  inserted_utc_ts TIMESTAMP(0) NOT NULL
)
  ORGANIZE BY ROW
  IN dat_docstore INDEX in idx_docstore
  COMPRESS YES
  WITH RESTRICT ON DROP;

CREATE ALIAS external_ref FOR TABLE extref;

ALTER TABLE extref
ADD CONSTRAINT extref_pk PRIMARY KEY (document_type_id, external_ref_id);

ALTER TABLE extref
ADD CONSTRAINT extref_uk1 UNIQUE (document_type_id, external_ref);
