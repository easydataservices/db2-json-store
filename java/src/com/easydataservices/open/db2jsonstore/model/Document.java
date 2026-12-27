package com.easydataservices.open.db2jsonstore.model;

import com.easydataservices.open.db2jsonstore.model.Tags;

/**
 * Class representing a repository JSON document.
 */
public class Document {
  private Long documentId;
  private short documentTypeId;
  private String externalRef;
  private Tags documentTags;
  private String jsonDocument;

  /**
   * Constructor for document assigned unique document identifier later by the store.
   * @param documentTypeId Identifier specifying document type.
   */
  public Document(short documentTypeId) {
    this.documentTypeId = documentTypeId;
  }

  /**
   * Constructor for document assigned unique document identifier externally.
   * @param documentTypeId Identifier specifying document type.
   * @param documentId Document identifier.
   */
  public Document(short documentTypeId, long documentId) {
    this.documentTypeId = documentTypeId;
    this.documentId = documentId;
  }

  /**
   * Set the unique document identifier.
   * @param documentId Document identifier.
   */
  public void setDocumentId(long documentId) {
    this.documentId = documentId;
  }

  /**
   * Set external reference.
   * @param externalRef External reference.
   */
  public void setExternalRef(String externalRef) {
    this.externalRef = externalRef;
  }

  /**
   * Set JSON document.
   * @param jsonDocument JSON document text.
   */
  public void setJsonDocument(String jsonDocument) {
    this.jsonDocument = jsonDocument;
  }

  /**
   * Set document tags list.
   * @param tags {@link Tags} list.
   */
  public void setDocumentTags(Tags documentTags) {
    this.documentTags = documentTags;
  }

  /**
   * Get the unique document identifier.
   * @return Document identifier.
   */
  public Long getDocumentId() {
    return documentId;
  }

  /**
   * Get document type identifier.
   * @return Identifier specifying document type.
   */
  public short getDocumentTypeId() {
    return documentTypeId;
  }

  /**
   * Get external reference.
   * @return External reference.
   */
  public String getExternalRef() {
    return externalRef;
  }

  /**
   * Get JSON document.
   * @return JSON document text.
   */
  public String getJsonDocument() {
    return jsonDocument;
  }

  /**
   * Get document tags list.
   * @return {@link Tags} list.
   */
  public Tags getDocumentTags() {
    return documentTags;
  }
}
