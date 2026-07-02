class OrderSerializer
  include JSONAPI::Serializer

  attributes :number, :state, :subtotal_cents, :discount_cents,
             :shipping_cents, :tax_cents, :total_cents, :currency, :created_at

  has_many :items, serializer: OrderItemSerializer
end
