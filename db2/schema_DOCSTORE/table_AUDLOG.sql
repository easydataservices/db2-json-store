-- Table AUDIT_LOG

CREATE TABLE audlog
(
  log_id BIGINT NOT NULL,
  log_utc_ts TIMESTAMP(0) NOT NULL,
  user_name VARCHAR(128) NOT NULL,
  action VARCHAR(30) NOT NULL,
  document_type_id SMALLINT,
  external_ref_id BIGINT,
  document_id BIGINT,
  tag_id SMALLINT,
  index_id SMALLINT
)
  ORGANIZE BY ROW
  IN dat_docstore INDEX in idx_docstore
  COMPRESS YES
  WITH RESTRICT ON DROP;

CREATE ALIAS audit_log FOR TABLE audlog;

ALTER TABLE audlog
ADD CONSTRAINT audlog_pk PRIMARY KEY (log_id);

ALTER TABLE audlog
ADD CONSTRAINT audlog_c1 CHECK
(
  action IN
    (
      'ADD_DOCUMENT',
      'ADD_DOCUMENT_TAG',
      'ADD_DOCUMENT_TYPE',
      'ADD_EXTERNAL_REF',
      'ADD_EXTERNAL_REF_TAG',
      'ADD_INDEX',
      'ADD_TAG_DOMAIN_VALUE',
      'ALLOW_DUPLICATE_REF',
      'ALLOW_INVALID_JSON',
      'BLOCK_DUPLICATE_REF',
      'BLOCK_INVALID_JSON',
      'CHANGE_TAG',
      'REMOVE_DOCUMENT',
      'REMOVE_DOCUMENT_TAG',
      'REMOVE_EXTERNAL_REF_TAG',
      'REMOVE_INDEX',
      'REMOVE_TAG_DOMAIN_VALUE',
      'SET_TAG',
      'UNSET_TAG'
    )
);

CREATE INDEX audlog_ix1 ON audlog(log_utc_ts);
