package com.easydataservices.open.db2jsonstore.dao;

/**
 * Class representing a defined filter.
 */
class Filter<T> {
  private FilterType type;
  private FilterOperator operator;
  private T[] values;

  public Filter(FilterType type, FilterOperator operator, T[] values) {
    this.type = type;
    this.operator = operator;
    this.values = values;
  }

  public FilterType getType() {
    return type;
  }

  public FilterOperator getOperator() {
    return operator;
  }

  public T[] getValues() {
    return values;
  }
}
