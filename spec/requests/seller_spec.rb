require "rails_helper"

RSpec.describe "Seller area", type: :request do
  let(:seller) { create(:user) }
  let!(:shop)  { create(:shop, owner: seller) }

  before { sign_in seller }

  it "renders the dashboard" do
    get seller_root_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Dashboard")
  end

  it "lists products" do
    create(:product, :with_variant, shop: shop)
    get seller_products_path
    expect(response).to have_http_status(:ok)
  end

  it "creates a product with a variant" do
    category = create(:category)
    expect do
      post seller_products_path, params: {
        product: {
          title: "Brand New Widget", description: "desc",
          category_id: category.id, status: "active",
          variants_attributes: { "0" => { sku: "BNW-1", name: "M", price_cents: 2500, stock_quantity: 10 } }
        }
      }
    end.to change(shop.products, :count).by(1)
    expect(response).to redirect_to(seller_products_path)
  end

  it "exports orders as xlsx" do
    create(:order, shop: shop)
    get seller_orders_path(format: :xlsx)
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to include("spreadsheet")
  end

  it "keeps users without a shop out" do
    sign_out seller
    sign_in create(:user)
    get seller_root_path
    expect(response).to redirect_to(root_path)
  end
end
