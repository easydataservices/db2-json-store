-- Table DOCUMENT_TYPE

CREATE TABLE doctyp
(
  document_type_id SMALLINT NOT NULL,
  document_type_name VARCHAR(30) NOT NULL,
  is_document_id_external BOOLEAN NOT NULL DEFAULT FALSE,
  is_external_ref_required BOOLEAN NOT NULL DEFAULT TRUE,
  is_duplicate_external_ref_blocked BOOLEAN NOT NULL DEFAULT TRUE,
  is_invalid_json_blocked BOOLEAN NOT NULL DEFAULT TRUE,
  view_document_role VARCHAR(30) NOT NULL,
  add_document_role VARCHAR(30),
  remove_document_role VARCHAR(30),
  define_tag_role VARCHAR(30),
  set_tag_role VARCHAR(30)
)
  ORGANIZE BY ROW
  IN dat_docstore INDEX in idx_docstore
  WITH RESTRICT ON DROP;

CREATE ALIAS document_type FOR TABLE doctyp;

ALTER TABLE doctyp
ADD CONSTRAINT doctyp_pk PRIMARY KEY (document_type_id);

ALTER TABLE doctyp
ADD CONSTRAINT doctyp_uk1 UNIQUE (document_type_name);

ALTER TABLE doctyp
ADD CONSTRAINT doctyp_c1 CHECK (document_type_id > 0);

ALTER TABLE doctyp
ADD CONSTRAINT doctyp_c2 CHECK (document_type_name != '');
