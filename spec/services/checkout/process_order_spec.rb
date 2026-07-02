require "rails_helper"

RSpec.describe Checkout::ProcessOrder do
  let(:buyer)   { create(:user) }
  let(:cart)    { create(:cart, user: buyer) }
  let(:address) { { full_name: "Buyer", postal_code: "1", prefecture: "T", city: "C", line1: "L" } }

  it "splits the cart into one order per seller shop" do
    v1 = create(:product_variant, price_cents: 1000, stock_quantity: 5)
    v2 = create(:product_variant, price_cents: 2000, stock_quantity: 5)
    cart.items.create!(product_variant: v1, quantity: 1)
    cart.items.create!(product_variant: v2, quantity: 1)

    result = described_class.new(cart: cart, user: buyer, shipping_address: address).call

    expect(result).to be_success
    expect(result.orders.size).to eq(2)
    expect(cart.reload).to be_converted
  end

  it "applies a percentage coupon and charges the balance" do
    variant = create(:product_variant, price_cents: 1000, stock_quantity: 5)
    cart.items.create!(product_variant: variant, quantity: 2)
    create(:coupon, code: "TAKE10", discount_type: :percentage, value: 10)

    result = described_class.new(cart: cart, user: buyer, shipping_address: address, coupon_code: "TAKE10").call
    order = result.orders.first

    # subtotal 2000 − 10% (200) = 1800; +500 shipping; +10% tax on 1800 (180) = 2480
    expect(order.discount_cents).to eq(200)
    expect(order.total_cents).to eq(2_480)
  end

  it "rolls back the whole checkout when an item is out of stock" do
    variant = create(:product_variant, price_cents: 1000, stock_quantity: 1)
    cart.items.create!(product_variant: variant, quantity: 1)
    variant.update_column(:stock_quantity, 0)

    result = described_class.new(cart: cart, user: buyer, shipping_address: address).call

    expect(result).not_to be_success
    expect(Order.count).to eq(0)
  end
end
