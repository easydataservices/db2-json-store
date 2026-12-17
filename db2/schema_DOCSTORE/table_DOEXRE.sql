-- Table DOCUMENT_EXTERNAL_REF

CREATE TABLE doexre
(
  document_type_id SMALLINT NOT NULL,
  document_id BIGINT NOT NULL,
  external_ref_id BIGINT NOT NULL
)
  ORGANIZE BY ROW
  IN dat_docstore INDEX in idx_docstore
  COMPRESS YES
  WITH RESTRICT ON DROP;

CREATE ALIAS document_external_ref FOR TABLE doexre;

ALTER TABLE doexre
ADD CONSTRAINT doexre_pk PRIMARY KEY (document_type_id, document_id);

ALTER TABLE doexre
ADD CONSTRAINT doexre_docind_fk1 FOREIGN KEY (document_type_id, document_id) REFERENCES docind;

ALTER TABLE doexre
ADD CONSTRAINT doexre_extref_fk1 FOREIGN KEY (document_type_id, external_ref_id) REFERENCES extref;

CREATE INDEX doexre_ix1 ON doexre(document_type_id, external_ref_id, document_id);
