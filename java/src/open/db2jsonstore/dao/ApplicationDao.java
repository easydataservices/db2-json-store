package com.easydataservices.open.db2jsonstore.dao;

import java.io.IOException;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Connection;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.logging.Logger;
import java.util.ArrayList;
import java.util.List;
import com.easydataservices.open.db2jsonstore.model.Document;
import com.easydataservices.open.db2jsonstore.model.Tag;
import com.easydataservices.open.db2jsonstore.model.Tags;

public class ApplicationDao {
  private static final String className = ApplicationDao.class.getName();
  private static final Logger logger = Logger.getLogger(className);
  private Connection connection;

  /**
   * Constructor.
   * @param connection (@link Connection) to JSON store database
   */
  public ApplicationDao(Connection connection) {
    this.connection = connection;
  }

  /**
   * Write a document to the JSON store database.
   * @param document {@link Document} to write
   */
  public void addDocument(Document document) throws SQLException, IOException
  {
    final String sql = "CALL docstore.jdoc.add_document(?, ?, ?, ?, ?)";

    // Log start.
    logger.finer(() -> String.format("ENTRY %s", this));

    // Call stored procedure to add document.
    try (CallableStatement statement = connection.prepareCall(sql)) {
      statement.registerOutParameter(1, Types.BIGINT);
      if (document.getDocumentId() != null)
        statement.setLong(1, document.getDocumentId());
      statement.setShort(2, document.getDocumentTypeId());
      statement.setString(3, document.getExternalRef());
      if (document.getTags() == null)
        statement.setString(4, null);
      else
        statement.setString(4, document.getTags().toJson());
      statement.setString(5, document.getJsonDocument());
      statement.execute();
      document.setDocumentId(statement.getLong(1));
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s", this));
  }

  /**
   * Retrieve a document from the JSON store database.
   * @param documentId Document identifier
   */
  public Document retrieveDocument(long documentId) throws SQLException
  {
    final String sql = "SELECT document_id, document_type_id, external_ref, json_document FROM TABLE(docstore.jdoc.get_document(?))";
    Document document;

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s", this, documentId));

    // Execute query to retrieve document.
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      statement.setLong(1, documentId);
      try (ResultSet resultSet = statement.executeQuery()) {
        if (resultSet.next()) {
          document = new Document(resultSet.getShort(2));
          document.setDocumentId(resultSet.getLong(1));
          document.setExternalRef(resultSet.getString(3));
          document.setJsonDocument(resultSet.getString(4));
        }
        else {
          document = null;
        }
      }
    }

    // Retrieve tags for document.
    Tags tags = retrieveTags(documentId);
    document.setTags(tags);

    // Log end.
    logger.finer(() -> String.format("RETURN %s %s", this, document));
    return document;
  }

  /**
   * Return list of documents added to the JSON store database since the specified UTC timestamp.
   * @param documentTypeId Identifier specifying document type
   * @param utcTs UTC timestamp
   */
  public List<Long> listDocumentsSinceTs(short documentTypeId, Timestamp utcTs) throws SQLException
  {
    final String sql = "SELECT document_id FROM TABLE(docstore.jdoc.get_documents_from_ts(?, ?))";
    List<Long> documentList = new ArrayList<Long>();

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s", this, new Object[] {documentTypeId, utcTs}));

    // Execute query to retrieve document.
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      statement.setShort(1, documentTypeId);
      statement.setTimestamp(2, utcTs);
      try (ResultSet resultSet = statement.executeQuery()) {
        while (resultSet.next()) {
          documentList.add(resultSet.getLong(1));
        }
      }
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s %s", this, documentList));
    return documentList;
  }

  /**
   * Retrieve tags for the specified document from the JSON store database.
   * @param documentId Document identifier
   */
  private Tags retrieveTags(long documentId) throws SQLException
  {
    final String sql = "SELECT tag, value FROM TABLE(docstore.jdoc.get_document_tags(?))";
    Tags tags;
    int count = 0;

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s", this, documentId));

    // Execute query to retrieve document.
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      statement.setLong(1, documentId);
      Tags.Builder builder = new Tags.Builder();
      try (ResultSet resultSet = statement.executeQuery()) {
        while (resultSet.next()) {
          Tag tag = new Tag(resultSet.getString(1));
          tag.setValue(resultSet.getString(2));
          builder.addTag(tag);
          count = count + 1;
        }
      }
      if (count == 0)
        tags = null;
      else
        tags = builder.build();
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s %s", this, tags));
    return tags;
  }
}
