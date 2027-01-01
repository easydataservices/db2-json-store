CREATE OR REPLACE MODULE admin;

-- Set rule to control whether document identifier is assigned by external user or from JSON store internal sequence
ALTER MODULE admin
PUBLISH PROCEDURE set_document_id_external(p_document_type_id SMALLINT, p_is_external BOOLEAN);

-- Set or unset rule that new documents of the specified document type must have an external reference
ALTER MODULE admin
PUBLISH PROCEDURE set_external_ref_required(p_document_type_id SMALLINT, p_is_required BOOLEAN);

-- Set or unset rule that new documents must have external references that are unique
ALTER MODULE admin
PUBLISH PROCEDURE set_duplicate_external_ref_blocked(p_document_type_id SMALLINT, p_is_blocked BOOLEAN);

-- Set or unset rule that new documents of the specified document type have valid JSON
ALTER MODULE admin
PUBLISH PROCEDURE set_invalid_json_blocked(p_document_type_id SMALLINT, p_is_blocked BOOLEAN);

-- Add a document type
ALTER MODULE admin
PUBLISH PROCEDURE add_document_type
(
  p_document_type_id SMALLINT,
  p_document_type_name VARCHAR(30),
  p_view_document_role VARCHAR(30),
  p_add_document_role VARCHAR(30),
  p_remove_document_role VARCHAR(30),
  p_define_tag_role VARCHAR(30),
  p_set_tag_role VARCHAR(30)
);

-- Add an index
ALTER MODULE admin
PUBLISH PROCEDURE add_index
(
  p_document_type_id SMALLINT,
  p_index_name VARCHAR(30),
  p_json_path VARCHAR(1000),
  p_value_data_type VARCHAR(20),
  OUT p_index_id SMALLINT
);

-- Remove an index
ALTER MODULE admin
PUBLISH PROCEDURE remove_index
(
  p_document_type_id SMALLINT,
  p_index_name VARCHAR(30)
);
