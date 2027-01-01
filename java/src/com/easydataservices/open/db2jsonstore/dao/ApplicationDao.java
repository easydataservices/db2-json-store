package com.easydataservices.open.db2jsonstore.dao;

import java.io.IOException;
import java.sql.CallableStatement;
import java.sql.Array;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.logging.Logger;
import com.easydataservices.open.db2jsonstore.model.Document;
import com.easydataservices.open.db2jsonstore.model.Tag;
import com.easydataservices.open.db2jsonstore.model.Tags;
import com.easydataservices.open.db2jsonstore.model.TagType;

/**
 * Class supporting core application data access to the Db2 JSON store.
 */
public class ApplicationDao {
  private static final String className = ApplicationDao.class.getName();
  private static final Logger logger = Logger.getLogger(className);
  private Connection connection;

  /**
   * Constructor.
   * @param connection {@link Connection} to JSON store database.
   */
  public ApplicationDao(Connection connection) {
    this.connection = connection;
  }

  /**
   * Persist a document to the JSON store database.
   * @param document {@link Document} to persist.
   */
  public void addDocument(Document document) throws SQLException, IOException
  {
    final String sql = "CALL docstore.jdoc.add_document(?, ?, ?, ?, ?)";

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s", this, document));

    // Call stored procedure to add document.
    try (CallableStatement statement = connection.prepareCall(sql)) {
      statement.registerOutParameter(2, Types.BIGINT);
      statement.setShort(1, document.getDocumentTypeId());
      statement.setObject(2, document.getDocumentId(), Types.BIGINT);
      statement.setString(3, document.getExternalRef());
      if (document.getDocumentTags() == null)
        statement.setString(4, null);
      else
        statement.setString(4, document.getDocumentTags().toJson());
      statement.setString(5, document.getJsonDocument());
      statement.execute();
      document.setDocumentId(statement.getLong(2));
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s", this));
  }

  /**
   * Persist new and updated document tags in the JSON store database for the specified document.
   * @param documentTypeId Identifier specifying document type.
   * @param documentId Document identifier.
   * @param tags New and updated document tags.
   */
  public void setDocumentTags(short documentTypeId, long documentId, Tags tags) throws SQLException, IOException
  {
    final String sql = "CALL docstore.jdoc.set_document_tags(?, ?, ?)";

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s %s %s", this, documentTypeId, documentId, tags));

    // Call stored procedure to set tags.
    try (CallableStatement statement = connection.prepareCall(sql)) {
      statement.registerOutParameter(2, Types.BIGINT);
      statement.setShort(1, documentTypeId);
      statement.setLong(2, documentId);
      if (tags == null)
        statement.setString(3, null);
      else
        statement.setString(3, tags.toJson());
      statement.execute();
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s", this));
  }

  /**
   * Remove the specified document tags from the JSON store database for the specified document.
   * @param documentTypeId Identifier specifying document type.
   * @param documentId Document identifier.
   * @param tags Tags to remove.
   */
  public void unsetDocumentTags(short documentTypeId, long documentId, Tags tags) throws SQLException, IOException
  {
    final String sql = "CALL docstore.jdoc.unset_document_tags(?, ?, ?)";

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s %s %s", this, documentTypeId, documentId, tags));

    // Call stored procedure to unset the tag.
    try (CallableStatement statement = connection.prepareCall(sql)) {
      statement.registerOutParameter(2, Types.BIGINT);
      statement.setShort(1, documentTypeId);
      statement.setLong(2, documentId);
      if (tags == null)
        statement.setString(3, null);
      else
        statement.setString(3, tags.toJson());
      statement.execute();
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s", this));
  }

  /**
   * Retrieve a single document from the JSON store database.
   * @param documentTypeId Identifier specifying document type.
   * @param documentId Document identifier.
   * @return Retrieved document, or {@code null} if not found.
   */
  public Document retrieveDocument(short documentTypeId, long documentId) throws SQLException
  {
    final String sql = "SELECT document_type_id, document_id, external_ref, json_document FROM TABLE(docstore.jdoc.get_document(?, ?))";
    Document document;

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s %s", this, documentTypeId, documentId));

    // Execute query to retrieve document.
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      statement.setShort(1, documentTypeId);
      statement.setLong(2, documentId);
      try (ResultSet resultSet = statement.executeQuery()) {
        if (resultSet.next()) {
          document = new Document(resultSet.getShort(1), resultSet.getLong(2));
          document.setExternalRef(resultSet.getString(3));
          document.setJsonDocument(resultSet.getString(4));
          Tags documentTags = retrieveTags(TagType.DOCUMENT_TAG, documentTypeId, documentId);
          document.setDocumentTags(documentTags);        }
        else {
          document = null;
        }
      }
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s %s", this, document));
    return document;
  }

  /**
   * Retrieve a specified list of documents from the JSON store database.
   * @param documentTypeId Identifier specifying document type.
   * @param documentIdList Array of document identifiers.
   * @return List of retrieved documents.
   */
  public List<Document> retrieveDocuments(short documentTypeId, List<Long> documentIdList) throws SQLException
  {
    final String sql = "SELECT document_type_id, document_id, external_ref, json_document FROM"
      + " TABLE(docstore.jdoc.get_document_array_documents(?, ?)) ORDER BY document_id";
    List<Document> documentList = new ArrayList<Document>();

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s %s", this, documentTypeId, documentIdList));

    // Retrieve map of documents and their document tags.
    Map<Long, Tags> documentTagsMap = retrieveTags(TagType.DOCUMENT_TAG, documentTypeId, documentIdList);

    // Execute query to retrieve documents, adding related tags from the map.
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      Array documentIdArray = null;
      try {
        documentIdArray = connection.createArrayOf("BIGINT", documentIdList.toArray(new Long[0]));
        statement.setShort(1, documentTypeId);
        statement.setArray(2, documentIdArray);
        try (ResultSet resultSet = statement.executeQuery()) {
          while (resultSet.next()) {
            Document document = new Document(resultSet.getShort(1), resultSet.getLong(2));
            document.setExternalRef(resultSet.getString(3));
            document.setJsonDocument(resultSet.getString(4));
            document.setDocumentTags(documentTagsMap.get(document.getDocumentId()));
            documentList.add(document);
          }
        }
      }
      finally {
        if (documentIdArray != null) {
          documentIdArray.free();
        }
      }
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s %s", this, documentList));
    return documentList;
  }

  /**
   * Retrieve tags for the specified document from the JSON store database.
   * @param tagType Type of tags to retrieve.
   * @param documentTypeId Identifier specifying document type.
   * @param documentId Document identifier.
   * @return Tags object containing all retrieved tags.
   */
  public Tags retrieveTags(TagType tagType, short documentTypeId, long documentId) throws SQLException
  {
    final String sql = "SELECT tag, value FROM TABLE(docstore.jdoc.get_document_tags(?, ?)) WHERE tag_type = '"
      + tagType.getSqlTagType() + "'";
    Tags tags;
    int count = 0;

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s %s %s", this, tagType, documentTypeId, documentId));

    // Execute query to retrieve tags for specified document.
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      statement.setShort(1, documentTypeId);
      statement.setLong(2, documentId);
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

  /**
   * Retrieve tags for the specified list of documents from the JSON store database.
   * @param tagType Type of tags to retrieve.
   * @param documentTypeId Identifier specifying document type.
   * @param documentIdList Array of document identifiers.
   * @return Map of document identifiers and Tags objects.
   */
  public Map<Long, Tags> retrieveTags(TagType tagType, short documentTypeId, List<Long> documentIdList) throws SQLException
  {
    final String sql = "SELECT document_id, tag, value FROM TABLE(docstore.jdoc.get_document_array_tags(?, ?)) WHERE tag_type = '"
      + tagType.getSqlTagType() + "' ORDER BY document_id";
    Map<Long, Tags> map = new HashMap<Long, Tags>();

    // Log start.
    logger.finer(() -> String.format("ENTRY %s %s %s %s", this, tagType, documentTypeId, documentIdList));

    // Execute query to retrieve tags for specified documents.
    try (PreparedStatement statement = connection.prepareStatement(sql)) {
      Array documentIdArray = null;
      try {
        documentIdArray = connection.createArrayOf("BIGINT", documentIdList.toArray(new Long[0]));
        statement.setShort(1, documentTypeId);
        statement.setArray(2, documentIdArray);
        try (ResultSet resultSet = statement.executeQuery()) {
          long documentId = 0;
          Tags.Builder builder = null;
          while (resultSet.next()) {
            if (resultSet.getLong(1) != documentId) {
              createTagsMapping(documentId, builder, map);
              documentId = resultSet.getLong(1);
              builder = new Tags.Builder();
            }
            Tag tag = new Tag(resultSet.getString(2));
            tag.setValue(resultSet.getString(3));
            builder.addTag(tag);
          }
          createTagsMapping(documentId, builder, map);
        }
      }
      finally {
        if (documentIdArray != null) {
          documentIdArray.free();
        }
      }
    }

    // Log end.
    logger.finer(() -> String.format("RETURN %s %s", this, map));
    return map;
  }

  /**
   * Auxiliary method.
   */
  private void createTagsMapping(long documentId, Tags.Builder builder, Map<Long, Tags> map) {
    if (documentId > 0) {
      Tags tags = builder.build();
      map.put(documentId, tags);
    }
  }
}
