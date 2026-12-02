package com.easydataservices.open.db2jsonstore.dao;

import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Connection;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.logging.Logger;
import com.easydataservices.open.db2jsonstore.model.Document;

public class ApplicationDao {
  private static final String className = ApplicationDao.class.getName();
  private static final Logger logger = Logger.getLogger(className);
  private Connection connection;

  /**
   * Constructor
   * @param connection (@link Connection) to JSON store database
   */
  public ApplicationDao(Connection connection) {
    this.connection = connection;
  }

  /**
   * Write a document to the JSON store database
   */
  public void addDocument(Document document) throws SQLException
  {
    final String sql = "CALL docstore.jdoc.add_document(?, ?, ?, ?, ?)";

    // Log start
    logger.finer(() -> String.format("ENTRY %s", this));

    // Call stored procedure to add document
    try (CallableStatement statement = connection.prepareCall(sql)) {
      statement.registerOutParameter(1, Types.BIGINT);
      if (document.getDocumentId() != null)
        statement.setLong(1, document.getDocumentId());
      statement.setShort(2, document.getDocumentTypeId());
      statement.setString(3, document.getExternalRef());
      statement.setString(4, null);
      statement.setString(5, document.getJsonDocument());
      statement.execute();
      document.setDocumentId(statement.getLong(1));
    }
    catch (SQLException exception) {
      throw exception;
    }

    // Log end
    logger.finer(() -> String.format("RETURN %s", this));
  }
}
