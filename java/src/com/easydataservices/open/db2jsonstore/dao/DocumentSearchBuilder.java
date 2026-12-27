package com.easydataservices.open.db2jsonstore.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import com.easydataservices.open.db2jsonstore.dao.DocumentSearchDao;
import com.easydataservices.open.db2jsonstore.dao.Filter;
import com.easydataservices.open.db2jsonstore.dao.FilterGroup;
import com.easydataservices.open.db2jsonstore.dao.FilterOperator;
import com.easydataservices.open.db2jsonstore.dao.FilterType;

/**
 * Builder class, used to prepare a document search for execution by {@link DocumentSearchDao}.
 */
public class DocumentSearchBuilder {
  Connection connection;
  Short documentTypeId;
  Integer limit;
  PreparedStatement statement;
  private Filter<Timestamp> filterUtcTs;
  private boolean isFirstPredicateFilter = true;
  private boolean isFirstSubqueryFilter = true;
  private FilterGroup filterGroup = new FilterGroup();
  private List<Object> parameters = new ArrayList<Object>();
  StringBuilder sql = new StringBuilder("SELECT document_id FROM (");

  /**
   * Constructor for new search of the specified document type.
   * @param connection (@link Connection) to JSON store database.
   * @param documentTypeId Identifier specifying document type.
   */
  public DocumentSearchBuilder(Connection connection, short documentTypeId) {
    this.documentTypeId = documentTypeId;
    this.connection = connection;
  }

  /**
   * Set limit on number of documents returned by search.
   * @param limit Maximum number of documents to return.
   * @return This object.
   */
  public DocumentSearchBuilder limit(int limit) {
    if (limit < 1)
      throw new IllegalArgumentException("Limit must be a positive integer");
    if (this.limit != null)
      throw new IllegalStateException("Limit already specified");
    this.limit = limit;
    return this;
  }
  
  /**
   * Filter by document identifier comparison.
   * @param operator {@link FilterOperator} comparison operator.
   * @param documentIds Document identifier or identifiers used by comparison.
   * @return This object.
   */
  public DocumentSearchBuilder filterDocumentId(FilterOperator operator, Long[] documentIds) {
    if (operator == null)
      throw new IllegalArgumentException("filterDocumentId arguments cannot be null");
    Filter filter = new Filter<Long>(FilterType.DOCUMENT_ID, operator, documentIds);
    filterGroup.addFilter(filter);
    return this;
  }

  /**
   * Specify filter by tag name.
   * @param tagName Tag name.
   * @return This object.
   */
  public DocumentSearchBuilder filterTag(String tagName) {
    if (tagName == null)
      throw new IllegalArgumentException("filterTag argument cannot be null");
    Filter filter = new Filter<String>(FilterType.DOCUMENT_TAG, FilterOperator.EQ, new String[] {tagName});
    filterGroup.addFilter(filter);
    return this;
  }

  /**
   * Specify filter by tag value.
   * @param tagName Tag name.
   * @param operator {@link FilterOperator} comparison operator.
   * @param tagValues Comparison value or values.
   * @return This object.
   */
  public DocumentSearchBuilder filterTagValue(String tagName, FilterOperator operator, String[] tagValues) {
    if (tagName == null)
      throw new IllegalArgumentException("filterTag argument cannot be null");
    if (operator == null)
      throw new IllegalArgumentException("operator argument cannot be null");
    if (tagValues == null)
      throw new IllegalArgumentException("tagValues argument cannot be null");
    if (tagValues.length == 0)
      throw new IllegalArgumentException("tagValues must have at least one value");
    List<String> valueList = new ArrayList<String>();
    valueList.add(tagName);
    for (String tagValue : tagValues) {
      valueList.add(tagValue);
    }
    String[] values = valueList.toArray(new String[0]);
    Filter filter = new Filter<String>(FilterType.DOCUMENT_TAG_VALUE, FilterOperator.EQ, values);
    filterGroup.addFilter(filter);
    return this;
  }

  /**
   * Specify filter by timestamp (i.e. that documents were added).
   * @param operator {@link FilterOperator} comparison operator.
   * @param timestamps Comparison UTC timestamp or timestamps.
   */
  public DocumentSearchBuilder filterUtcTs(FilterOperator operator, Timestamp[] timestamps) {
    if (operator == null)
      throw new IllegalArgumentException("operator argument cannot be null");
    if (timestamps == null)
      throw new IllegalArgumentException("timestamps argument cannot be null");
    if (timestamps.length == 0)
      throw new IllegalArgumentException("timestamps array cannot be empty");
    Filter filter = new Filter<Timestamp>(FilterType.DOCUMENT_INSERTED_TS, operator, timestamps);
    filterGroup.addFilter(filter);
    return this;
  }

  /**
   * Build the search query, returning fully prepared search object.
   * @return {@link DocumentSearch} object.
   */
  public DocumentSearchDao build() throws SQLException {
    // Set undefined fetch limit to default.
    if (limit == null)
      limit = 5000;

    // Build subqueries.
    for (Filter filter : filterGroup.getFilters()) {
      switch (filter.getType()) {
        case DOCUMENT_TAG:
          buildTagFilterSubquery(filter);
          break;
        case DOCUMENT_INSERTED_TS:
          buildUtcTsFilterSubquery(filter);
          break;
        default:
          break;
      }
    }

    // If no other filter is specified then add default document type filter.
    if (isFirstSubqueryFilter) {
      combineFilterSubqueries("SELECT document_id FROM TABLE(docstore.jdoc.get_documents(?))");
      parameters.add(documentTypeId);
    }
    
    // Build predicates.
    sql.append(")");
    for (Filter filter : filterGroup.getFilters()) {
      switch (filter.getType()) {
        case DOCUMENT_ID:
          buildDocumentIdFilterPredicate(filter);
          break;
        default:
          break;
      }
    }

    // Finalise search query.
    sql.append(" ORDER BY 1 FETCH FIRST " + limit + " ROWS ONLY");
    statement = connection.prepareStatement(sql.toString());
    setParameters();

System.out.println(sql);
    // Return document search DAO object.
    return new DocumentSearchDao(this);
  }

  /**
   * Build predicate for document identifier filter.
   * @param filter Document identifier filter.
   */
  private void buildDocumentIdFilterPredicate(Filter<Long> filter) {
    final String predicate =
      "document_id " + filter.getOperator().getSqlOperator() + " ";
    combineFilterPredicates(predicate);
    buildPredicateParameterMarkers(filter);
    for (Long parameter : (Long[]) filter.getValues()) {
      parameters.add(parameter);
    }
  }

  /**
   * Build subquery for tag filter.
   * @param filter Tag filter.
   */
  private void buildTagFilterSubquery(Filter<String> filter) {
    final String subquery =
      "SELECT document_id FROM TABLE(docstore.jdoc.get_documents_with_tag(?, docstore.info.document_tag_id(?, ?)))";
    combineFilterSubqueries(subquery);
    parameters.add(documentTypeId);
    parameters.add(documentTypeId);
    parameters.add(filter.getValues()[0]);
  }

  /**
   * Build subquery for timestamp filter.
   * @param filter Tag filter.
   */
  private void buildUtcTsFilterSubquery(Filter<Timestamp> filter) {
    final String subquery =
      "SELECT document_id FROM TABLE(docstore.jdoc.get_documents(?)) WHERE inserted_utc_ts "
      + filter.getOperator().getSqlOperator() + " ";
    combineFilterSubqueries(subquery);
    buildPredicateParameterMarkers(filter);
    parameters.add(documentTypeId);
    for (Timestamp parameter : (Timestamp[]) filter.getValues()) {
      parameters.add(parameter);
    }
  }

  /**
   * Combine filter subqueries using INTERSECT.
   * @param filterSql New filter query SQL.
   */
  private void combineFilterSubqueries(String filterSql) {
    if (! isFirstSubqueryFilter)
      sql.append(" INTERSECT ");
    sql.append(filterSql);
    isFirstSubqueryFilter = false;
  }

  /**
   * Combine filter predicates using AND.
   * @param filterSql New filter query SQL.
   */
  private void combineFilterPredicates(String filterSql) {
    if (isFirstPredicateFilter)
      sql.append(" WHERE ");
    else
      sql.append(" AND ");
    sql.append(filterSql);
    isFirstPredicateFilter = false;
  }

  /**
   * Add predicate parameter markets to query.
   * @param filter Filter on which predicate is based.
   */
  private <T> void buildPredicateParameterMarkers(Filter<T> filter) {
    switch (filter.getOperator()) {
      case EQ, NE, GE, GT, LE, LT:
        sql.append("?");
        break;
      case BETWEEN:
        sql.append("? AND ?");
        break;
      case IN, NOT_IN:
        sql.append("(");
        buildParameterInListSql(filter.getValues().length);
        sql.append(")");
        break;
      default:
        throw new UnsupportedOperationException("FilterOperator " + filter.getOperator() + " not allowed in this context");
    }
  }

  /**
   * Add comma-separated parameter markers to query.
   * @param count Number of parameter markers to add.
   */
  private void buildParameterInListSql(int count) {
    if (count < 1 || count > 100)
      throw new IllegalArgumentException("count of parameter markers must be between 1 and 100");
    StringBuilder markerSql = new StringBuilder("?");
    for (int i = 1; i < count; i++) {
      markerSql.append(", ?");
    }
    sql.append(markerSql.toString());
  }

  /**
   * Set statement parameters.
   */
  private void setParameters() throws SQLException {
    int index = 1;
    for (Object parameter : parameters) {
      switch (parameter.getClass().getSimpleName()) {
        case "Integer":
          statement.setInt(index, (Integer) parameter);
          break;
        case "Long":
          statement.setLong(index, (Long) parameter);
          break;
        case "Short":
          statement.setShort(index, (Short) parameter);
          break;
        case "String":
          statement.setString(index, (String) parameter);
          break;
        case "Timestamp":
          statement.setTimestamp(index, (Timestamp) parameter);
          break;
        default:
          throw new IllegalStateException("Unhandled type " + parameter.getClass().getSimpleName());
      }
      index = index + 1;
    }
  }
}
