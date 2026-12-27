CREATE OR REPLACE MODULE info;

-- List indexes for specified document type
ALTER MODULE info
PUBLISH FUNCTION get_indexes(p_document_type_id SMALLINT)
  RETURNS TABLE
  (
    index_id SMALLINT,
    index_name VARCHAR(30),
    json_path VARCHAR(1000),
    value_data_type VARCHAR(20),
    inserted_utc_ts TIMESTAMP(0),
    is_build_pending BOOLEAN,
    is_delete_pending BOOLEAN
  );

-- Return document type identifier for specified document type name
ALTER MODULE info
PUBLISH FUNCTION document_type_id(p_document_type_name VARCHAR(30)) RETURNS SMALLINT;

-- Return document type name for specified document type identifier
ALTER MODULE info
PUBLISH FUNCTION document_type_name(p_document_type_id SMALLINT) RETURNS VARCHAR(30);

-- Return document tag identifier for specified document tag name
ALTER MODULE info
PUBLISH FUNCTION document_tag_id(p_document_type_id SMALLINT, p_tag VARCHAR(30)) RETURNS SMALLINT;

-- Return document tag name for specified document tag identifier
ALTER MODULE info
PUBLISH FUNCTION document_tag_name(p_document_type_id SMALLINT, p_tag_id SMALLINT) RETURNS VARCHAR(30);

-- Return external reference tag identifier for specified external reference tag name
ALTER MODULE info
PUBLISH FUNCTION external_ref_tag_id(p_document_type_id SMALLINT, p_tag VARCHAR(30)) RETURNS SMALLINT;

-- Return external reference tag name for specified external reference tag identifier
ALTER MODULE info
PUBLISH FUNCTION external_ref_tag_name(p_document_type_id SMALLINT, p_tag_id SMALLINT) RETURNS VARCHAR(30);
