class OrderItemSerializer
  include JSONAPI::Serializer

  attributes :title_snapshot, :sku_snapshot, :quantity, :unit_price_cents, :currency
end
