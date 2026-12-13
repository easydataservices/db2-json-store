package com.easydataservices.open.db2jsonstore.dao;

/**
 * Enum class of filter comparison operators.
 */
public enum FilterOperator {
  BETWEEN("BETWEEN"),
  LIKE("LIKE"),
  IN("IN"),
  NOT_IN("NOT IN"),
  EQ("="),
  NE("!="),
  GE(">="),
  GT(">"),
  LE("<="),
  LT("<");

  private final String sqlOperator;

  private FilterOperator(String sqlOperator) {
    this.sqlOperator = sqlOperator;
  }

  public String getSqlOperator() {
    return sqlOperator;
  }
}
