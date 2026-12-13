package com.easydataservices.open.db2jsonstore.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import com.easydataservices.open.db2jsonstore.dao.DocumentSearchBuilder;

/**
 * Class containing methods for building and executing a document search.
 */
public class DocumentSearchDao {
  private Connection connection;
  private short documentTypeId;
  private int limit;
  private PreparedStatement statement;
  private List<Long> documentIdList = new ArrayList<Long>();

  /**
   * Constructor.
   * @param builder (@link DocumentSearchBuilder builder object)
   */
  public DocumentSearchDao(DocumentSearchBuilder builder) {
    this.connection = builder.connection;
    this.documentTypeId = builder.documentTypeId;
    this.limit = builder.limit;
    this.statement = builder.statement;
  }

  /**
   * Execute search and return list of qualifying documents.
   * @return List of document identifiers in ascending order
   */
  public List<Long> exec() throws SQLException {
    int count = 0;
    try (ResultSet resultSet = statement.executeQuery()) {
      while (resultSet.next() && count < limit) {
        documentIdList.add(resultSet.getLong(1));
        count = count + 1;
      }
    }
    return documentIdList;
  }
}
