package com.easydataservices.open.db2jsonstore.model;

/**
 * Class representing a tag associated with either a JSON document or an external reference.
 */
public class Tag {
  private String name;
  private String value;

  /**
   * Constructor.
   * @param name Tag name.
   */
  public Tag(String name) throws IllegalArgumentException {
    if (name == null)
      throw new IllegalArgumentException("Tag name cannot be null");
    this.name = name;
  }

  /**
   * Set the tag value.
   * @param value Tag value.
   */
  public void setValue(String value) {
    this.value = value;
  }

  /**
   * Get the tag name.
   * @return Tag name.
   */
  public String getName() {
    return name;
  }

  /**
   * Get the tag value.
   * @return Tag value.
   */
  public String getValue() {
    return value;
  }
}
