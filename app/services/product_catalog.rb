class ProductCatalog
  def initialize(workspace)
    @workspace = workspace
  end

  def search(filters = {})
    query = TesoteProduct.where(workspace: @workspace)
    query = query.where("attributes @> ?", filters[:attributes].to_json) if filters[:attributes]
    query = query.where("attributes ? ?", filters[:has_key]) if filters[:has_key]
    query = query.where("(attributes->>'color') = ?", filters[:color]) if filters[:color]
    query
  end

  def expand_variants
    ActiveRecord::Base.connection.exec_query(<<~SQL, "ExpandVariants", [@workspace.id]).to_a
      SELECT p.id, p.name, v->>'sku' AS variant_sku,
             (v->>'price_cents')::BIGINT AS price_cents,
             v->'attributes' AS variant_attrs
      FROM products p, jsonb_array_elements(p.variants) v
      WHERE p.workspace_id = $1
    SQL
  end

  def update_attribute(product_id, key, value)
    ActiveRecord::Base.connection.exec_query(<<~SQL, "UpdateAttr", [value.to_json, key, product_id])
      UPDATE products SET attributes = jsonb_set(attributes, ARRAY[$2], $1::JSONB)
      WHERE id = $3
    SQL
  end
end
