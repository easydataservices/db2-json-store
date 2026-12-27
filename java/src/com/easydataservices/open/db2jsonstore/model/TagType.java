package com.easydataservices.open.db2jsonstore.model;

/**
 * Enum class of tag types.
 */
public enum TagType {
  DOCUMENT_TAG("DOCUMENT"),
  EXTERNAL_REF_TAG("EXTERNAL_REF");

  private final String sqlTagType;

  private TagType(String sqlTagType) {
    this.sqlTagType = sqlTagType;
  }

  public String getSqlTagType() {
    return sqlTagType;
  }
}
