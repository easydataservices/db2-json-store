-- Table external_ref_TAG

CREATE TABLE exreta
(
  document_type_id SMALLINT NOT NULL,
  external_ref_id BIGINT NOT NULL,
  tag_id SMALLINT NOT NULL,
  inserted_utc_ts TIMESTAMP(0) NOT NULL,
  value VARCHAR(60),
  deleted_utc_ts TIMESTAMP(0)
)
  ORGANIZE BY ROW
  IN dat_docstore INDEX in idx_docstore
  COMPRESS YES
  WITH RESTRICT ON DROP;

CREATE ALIAS external_ref_tag FOR TABLE exreta;

ALTER TABLE exreta
ADD CONSTRAINT exreta_pk PRIMARY KEY (document_type_id, external_ref_id, tag_id, inserted_utc_ts);

ALTER TABLE exreta
ADD CONSTRAINT exreta_extref_fk1 FOREIGN KEY (document_type_id, external_ref_id) REFERENCES extref;

ALTER TABLE exreta
ADD CONSTRAINT exreta_tagzzz_fk1 FOREIGN KEY (document_type_id, tag_id) REFERENCES tagzzz;

ALTER TABLE exreta
ADD CONSTRAINT exreta_c1 CHECK (tag_id > 0);

ALTER TABLE exreta
ADD CONSTRAINT exreta_c2 CHECK (deleted_utc_ts >= inserted_utc_ts);

CREATE UNIQUE INDEX exreta_ix1 ON exreta(document_type_id, external_ref_id, tag_id, deleted_utc_ts);

CREATE INDEX exreta_ix2 ON exreta(document_type_id, tag_id, deleted_utc_ts);
