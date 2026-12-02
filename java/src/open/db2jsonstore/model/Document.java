package com.easydataservices.open.db2jsonstore.model;

/**
 * Class representing a repository JSON document.
 */
public class Document {
  private Long documentId;
  private short documentTypeId;
  private String externalRef;
  private String tagsJsonArray;
  private String jsonDocument;

  /**
   * Constructor for document assigned unique document identifier later by the store.
   * @param documentTypeId Identifier specifying document type
   */
  public Document(short documentTypeId) {
    this.documentTypeId = documentTypeId;
  }

  /**
   * Constructor for document assigned unique document identifier externally.
   * @param documentId Document identifier
   * @param documentTypeId Identifier specifying document type
   */
  public Document(Long documentId, short documentTypeId) {
    this.documentId = documentId;
    this.documentTypeId = documentTypeId;
  }

  /**
   * Get the unique document identifier.
   * @return Document identifier
   */
  public Long getDocumentId() {
    return documentId;
  }

  /**
   * Get document type identifier.
   * @return Identifier specifying document type
   */
  public short getDocumentTypeId() {
    return documentTypeId;
  }

  /**
   * Get external reference.
   * @return External reference
   */
  public String getExternalRef() {
    return externalRef;
  }

  /**
   * Get JSON document.
   * @return JSON document text
   */
  public String getJsonDocument() {
    return jsonDocument;
  }

  /**
   * Set the unique document identifier.
   * @param documentId Document identifier
   */
  public void setDocumentId(Long documentId) {
    this.documentId = documentId;
  }

  /**
   * Set document type identifier.
   * @param documentTypeId Identifier specifying document type
   */
  public void setTypeDocumentId(short documentTypeId) {
    this.documentTypeId = documentTypeId;
  }

  /**
   * Set external reference.
   * @param externalRef External reference
   */
  public void setExternalRef(String externalRef) {
    this.externalRef = externalRef;
  }

  /**
   * Set JSON document.
   * @param jsonDocument JSON document text
   */
  public void setJsonDocument(String jsonDocument) {
    this.jsonDocument = jsonDocument;
  }
}
