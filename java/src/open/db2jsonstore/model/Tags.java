package com.easydataservices.open.db2jsonstore.model;

import jakarta.json.Json;
import jakarta.json.JsonArray;
import jakarta.json.JsonArrayBuilder;
import java.io.IOException;
import java.io.StringWriter;
import java.io.Writer;
import java.util.List;
import java.util.ArrayList;
import com.easydataservices.open.db2jsonstore.model.Tag;

/**
 * Class representing a list tags associated with a JSON document or external reference.
 */
public class Tags {
  private List<Tag> tagsList = new ArrayList<Tag>();

  /**
   * Inner class representing a single tag with option value.
   */
  public class Tag {
    String name;
    String value;
  
    /**
     * Private constructor.
     */
    private Tag(String name) {
      this.name = name;
    }

    /**
     * Get tag name.
     * @return Tag name
     */
    public String getName() {
      return name;
    }

    /**
     * Get tag value.
     * @return Tag value or {@null} for no value
     */
    public String getValue() {
      return value;
    }
  }

  /**
   * Get all tags as a list.
   * @return Document identifier
   */
  public List<Tag> getTags() {
    return tagsList;
  }

  /**
   * Add a simple tag to the list.
   * @param name Tag name
   */
  public void addTag(String name) {
    tagsList.add(new Tag(name));
  };

  /**
   * Add a tag with value to the list.
   * @param name Tag name
   * @param value Tag value
   */
  public void addTag(String name, String value) {
    Tag tag = new Tag(name);
    tag.value = value;
    tagsList.add(tag);
  };

  /**
   * Return all tags and values as a JSON array.
   * @return JSON array
   */
  public String toJson() throws IOException {
    String jsonString;

    JsonArray jsonArray = toJsonArray();
    try (Writer writer = new StringWriter()) {
      Json.createWriter(writer).write(jsonArray);
      jsonString = writer.toString();
    }
    return jsonString;
  }

  // Helper method to build a tags array
  private JsonArray toJsonArray() {
    JsonArrayBuilder builder = Json.createArrayBuilder();
    for (Tag tag : tagsList) {
      if (tag.value == null) {
        builder.add(tag.name);
      }
      else {
        JsonArrayBuilder tagBuilder = Json.createArrayBuilder();
        JsonArray tagArray = tagBuilder.add(tag.name).add(tag.value).build();
        builder.add(tagArray);
      }
    }
    JsonArray jsonArray = builder.build();
    return jsonArray;
  }
}
