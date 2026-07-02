FactoryBot.define do
  factory :cart do
    user
  end

  factory :cart_item do
    cart
    product_variant
    quantity { 1 }
  end

  factory :coupon do
    sequence(:code) { |n| "SAVE#{n}" }
    discount_type { :percentage }
    value { 10 }
  end

  factory :order do
    shop
    user
    subtotal_cents { 1980 }
    total_cents { 1980 }
  end

  factory :order_item do
    order
    product_variant
    title_snapshot { "Snapshot Product" }
    sku_snapshot { "SKU-X" }
    quantity { 1 }
    unit_price_cents { 1980 }
  end

  factory :payment do
    order
    amount_cents { 1980 }
  end

  factory :shipment do
    order
  end

  factory :payout do
    shop
    amount_cents { 5000 }
    period_start { Date.current.beginning_of_month }
    period_end   { Date.current.end_of_month }
  end
end
