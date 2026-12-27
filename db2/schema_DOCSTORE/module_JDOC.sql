CREATE OR REPLACE MODULE jdoc;

ALTER MODULE jdoc
PUBLISH TYPE document_id_array AS BIGINT ARRAY[200];

-- Return flag indicating whether duplicate external references are blocked for the specified document type
ALTER MODULE jdoc
PUBLISH FUNCTION is_duplicate_external_ref_blocked(p_document_type_id SMALLINT) RETURNS BOOLEAN;

-- Return flag indicating whether invalid JSON documents are blocked for the specified document type
ALTER MODULE jdoc
PUBLISH FUNCTION is_invalid_json_blocked(p_document_type_id SMALLINT) RETURNS BOOLEAN;

-- Add a document
ALTER MODULE jdoc
PUBLISH PROCEDURE add_document
(
  p_document_type_id SMALLINT,
  INOUT p_document_id BIGINT,
  p_external_ref VARCHAR(30),
  p_tags_json_array VARCHAR(2000),
  p_json_document CLOB(2M)
);

-- Remove a document
ALTER MODULE jdoc
PUBLISH PROCEDURE remove_document(p_document_type_id SMALLINT, p_document_id BIGINT);

-- Retrieve a single, specific document
ALTER MODULE jdoc
PUBLISH FUNCTION get_document(p_document_type_id SMALLINT, p_document_id BIGINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    inserted_utc_ts TIMESTAMP(0),
    external_ref VARCHAR(30),
    is_valid_json BOOLEAN,
    json_document CLOB(2M)
  );

-- Retrieve all documents of the specified document type
ALTER MODULE jdoc
PUBLISH FUNCTION get_documents(p_document_type_id SMALLINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    inserted_utc_ts TIMESTAMP(0),
    external_ref VARCHAR(30),
    is_valid_json BOOLEAN,
    json_document CLOB(2M)
  );

-- Retrieve documents of the specified document type matching document identifiers in the specified array
ALTER MODULE jdoc
PUBLISH FUNCTION get_document_array_documents(p_document_type_id SMALLINT, p_document_id_array document_id_array)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    inserted_utc_ts TIMESTAMP(0),
    external_ref VARCHAR(30),
    is_valid_json BOOLEAN,
    json_document CLOB(2M)
  );

-- Add a tag for the specified document type
ALTER MODULE jdoc
PUBLISH PROCEDURE add_tag
(
  p_document_type_id SMALLINT,
  p_tag_type VARCHAR(20),
  p_tag_id SMALLINT,
  p_tag VARCHAR(30),
  p_is_value_required BOOLEAN,
  p_is_domain_checked BOOLEAN
);

-- Add a tag domain value
ALTER MODULE jdoc
PUBLISH PROCEDURE add_tag_domain_value(p_document_type_id SMALLINT, p_tag_id SMALLINT, p_domain_value VARCHAR(60));

-- Remove a tag from the specified document type
ALTER MODULE jdoc
PUBLISH PROCEDURE remove_tag(p_document_type_id SMALLINT, p_tag_id SMALLINT);

-- Remove a tag domain value
ALTER MODULE jdoc
PUBLISH PROCEDURE remove_tag_domain_value(p_document_type_id SMALLINT, p_tag_id SMALLINT, p_domain_value VARCHAR(60));

-- Set tags for specified document
ALTER MODULE jdoc
PUBLISH PROCEDURE set_document_tags(p_document_type_id SMALLINT, p_document_id BIGINT, p_tags_json_array VARCHAR(2000));

-- Unset tags for specified document
ALTER MODULE jdoc
PUBLISH PROCEDURE unset_document_tags(p_document_type_id SMALLINT, p_document_id BIGINT, p_tags_json_array VARCHAR(2000));

-- Set tags for specified external reference
ALTER MODULE jdoc
PUBLISH PROCEDURE set_external_ref_tags(p_document_type_id SMALLINT, p_external_ref_id BIGINT, p_tags_json_array VARCHAR(2000));

-- Unset tags for specified external reference
ALTER MODULE jdoc
PUBLISH PROCEDURE unset_external_ref_tags(p_document_type_id SMALLINT, p_external_ref_id BIGINT, p_tags_json_array VARCHAR(2000));

-- Retrieve current document and external reference tags for specified document
ALTER MODULE jdoc
PUBLISH FUNCTION get_document_tags(p_document_type_id SMALLINT, p_document_id BIGINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    tag_id SMALLINT,
    tag VARCHAR(30),
    value VARCHAR(60),
    tag_type VARCHAR(20),
    inserted_utc_ts TIMESTAMP(0)
  );

-- Retrieve current document and external reference tags for specified document type matching document identifiers in the
-- specified array
ALTER MODULE jdoc
PUBLISH FUNCTION get_document_array_tags(p_document_type_id SMALLINT, p_document_id_array document_id_array)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    tag_id SMALLINT,
    tag VARCHAR(30),
    value VARCHAR(60),
    tag_type VARCHAR(20),
    inserted_utc_ts TIMESTAMP(0)
  );

-- Retrieve all documents of the specified document type and with the specified document of external reference tag
ALTER MODULE jdoc
PUBLISH FUNCTION get_documents_with_tag(p_document_type_id SMALLINT, p_tag_id SMALLINT)
  RETURNS TABLE
  (
    document_type_id SMALLINT,
    document_id BIGINT,
    tag_id SMALLINT,
    value VARCHAR(60),
    tag_type VARCHAR(20)
  );
