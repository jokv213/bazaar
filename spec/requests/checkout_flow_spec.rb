require "rails_helper"

RSpec.describe "Buyer checkout flow", type: :request do
  let(:buyer)    { create(:user) }
  let(:shop)     { create(:shop) }
  let(:product)  { create(:product, shop: shop) }
  let!(:variant) { create(:product_variant, product: product, price_cents: 1000, stock_quantity: 5) }

  before { sign_in buyer }

  it "adds an item to the cart, checks out, and creates a paid order" do
    post cart_items_path, params: { product_variant_id: variant.id, quantity: 2 }
    expect(response).to redirect_to(cart_path)

    get cart_path
    expect(response.body).to include(product.title)

    expect do
      post checkout_path, params: {
        address: {
          full_name: "Buyer One", postal_code: "150-0001",
          prefecture: "Tokyo", city: "Shibuya", line1: "1-2-3 Jingumae"
        }
      }
    end.to change(Order, :count).by(1)

    expect(response).to redirect_to(orders_path)

    order = buyer.orders.last
    expect(order).to be_paid
    expect(order.payment).to be_paid
    # subtotal 2000 + shipping 500 + tax (10% of 2000 = 200)
    expect(order.total_cents).to eq(2_700)
    expect(variant.reload.stock_quantity).to eq(3)
  end

  it "rejects checkout with an empty cart" do
    get checkout_path
    expect(response).to redirect_to(cart_path)
  end
end
