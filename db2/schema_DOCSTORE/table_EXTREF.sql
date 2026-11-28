-- Table EXTERNAL_REFERENCE

CREATE TABLE extref
(
  external_ref_id BIGINT NOT NULL,
  document_type_id SMALLINT NOT NULL,
  external_ref VARCHAR(60) NOT NULL,
  inserted_utc_ts TIMESTAMP(0) NOT NULL,
  deleted_utc_ts TIMESTAMP(0)
)
  ORGANIZE BY ROW
  IN dat_docstore INDEX in idx_docstore
  COMPRESS YES
  WITH RESTRICT ON DROP;

CREATE ALIAS external_reference FOR TABLE extref;

CREATE UNIQUE INDEX extref_uk1 ON extref(document_type_id, external_ref RANDOM);

ALTER TABLE extref
ADD CONSTRAINT extref_pk PRIMARY KEY (external_ref_id);

ALTER TABLE extref
ADD CONSTRAINT extref_uk1 UNIQUE (document_type_id, external_ref);
