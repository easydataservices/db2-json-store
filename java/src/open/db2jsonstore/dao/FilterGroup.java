package com.easydataservices.open.db2jsonstore.dao;

import java.util.ArrayList;
import java.util.List;
import com.easydataservices.open.db2jsonstore.dao.Filter;

/**
 * Class representing a group of defined filters.
 */
class FilterGroup {
  private List<Filter> filters = new ArrayList<Filter>();

  public void addFilter(Filter filter) {
    filters.add(filter);
  }

  public List<Filter> getFilters() {
    return filters;
  }
}
