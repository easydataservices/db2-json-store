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
   * Get all tags as a list.
   * @return Document identifier.
   */
  public List<Tag> getList() {
    return tagsList;
  }

  /**
   * Return all tags and values as a JSON array.
   * @return JSON array.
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

  /**
   * Builder class.
   */
  public static class Builder {
    private List<Tag> tagsList = new ArrayList<Tag>();

    /**
     * Add a tag to the list.
     * @param name Tag tag.
     */
    public Builder addTag(Tag tag) {
      tagsList.add(tag);
      return this;
    }

    /**
     * Create a simple tag and add it to the list.
     * @param name Tag name.
     */
    public Builder addTag(String name) {
      tagsList.add(new Tag(name));
      return this;
    }

    /**
     * Create a tag with a value and add it to the list.
     * @param name Tag name.
     * @param value Tag value.
     */
    public Builder addTag(String name, String value) {
      Tag tag = new Tag(name);
      tag.setValue(value);
      tagsList.add(tag);
      return this;
    }
    
    /**
     * Build and return the {@code Tags} list of tags.
     */
    public Tags build() {
      Tags tags = new Tags();
      for (Tag tag : tagsList) {
        tags.tagsList.add(tag);
      }
      return tags;
    }
  }

  /**
   * Helper method to build a tags array.
   */
  private JsonArray toJsonArray() {
    JsonArrayBuilder builder = Json.createArrayBuilder();
    for (Tag tag : tagsList) {
      if (tag.getValue() == null) {
        builder.add(tag.getName());
      }
      else {
        JsonArrayBuilder tagBuilder = Json.createArrayBuilder();
        JsonArray tagArray = tagBuilder.add(tag.getName()).add(tag.getValue()).build();
        builder.add(tagArray);
      }
    }
    JsonArray jsonArray = builder.build();
    return jsonArray;
  }
}
