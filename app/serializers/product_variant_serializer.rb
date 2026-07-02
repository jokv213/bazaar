class ProductVariantSerializer
  include JSONAPI::Serializer

  attributes :sku, :name, :price_cents, :price_currency, :stock_quantity
end
