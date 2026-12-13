package com.easydataservices.open.db2jsonstore.dao;

/**
 * Enum class of filter types.
 */
enum FilterType {
  DOCUMENT_ID("GLOBAL"),
  DOCUMENT_TYPE_ID("GLOBAL"),
  DOCUMENT_INSERTED_TS("DOCUMENT"),
  DOCUMENT_TAG("DOCUMENT_TAG"),
  DOCUMENT_TAG_VALUE("DOCUMENT_TAG"),
  EXTERNAL_REF("EXTERNAL_REF"),
  JSON_BIGINT("JSON_PATH"),
  JSON_DOUBLE("JSON_PATH"),
  JSON_STRING("JSON_PATH");

  private final String predicateGroup;

  private FilterType(String predicateGroup) {
    this.predicateGroup = predicateGroup;
  }

  public String getPredicateGroup() {
    return predicateGroup;
  }
}
