package com.easydataservices.open.db2jsonstore.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;
import com.easydataservices.open.db2jsonstore.dao.DocumentSearchBuilder;

/**
 * Class for executing a document search. The search will return a list of document identifiers of documents meeting the
 * search criteria.
 */
public class DocumentSearchDao {
  private static final String className = DocumentSearchDao.class.getName();
  private static final Logger logger = Logger.getLogger(className);
  private Connection connection;
  private short documentTypeId;
  private int limit;
  private PreparedStatement statement;
  private List<Long> documentIdList = new ArrayList<Long>();

  /**
   * Constructor.
   * @param builder (@link DocumentSearchBuilder builder object).
   */
  public DocumentSearchDao(DocumentSearchBuilder builder) {
    this.connection = builder.connection;
    this.documentTypeId = builder.documentTypeId;
    this.limit = builder.limit;
    this.statement = builder.statement;
  }

  /**
   * Execute prepared search and return list of qualifying documents.
   * @return List of document identifiers in ascending order.
   */
  public List<Long> exec() throws SQLException {
    // Log start.
    logger.finer(() -> String.format("ENTRY %s", this));

    // Execute query to retrieve document.
    try (ResultSet resultSet = statement.executeQuery()) {
      while (resultSet.next()) {
        long documentId = resultSet.getLong(1);
        documentIdList.add(documentId);
      }
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s", this));
    return documentIdList;
  }
}
