require "rails_helper"

RSpec.describe "Engagement features", type: :request do
  describe "invoice PDF" do
    it "renders a PDF for the buyer's order" do
      buyer = create(:user)
      order = create(:order, user: buyer)
      sign_in buyer

      get invoice_order_path(order)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/pdf")
      expect(response.body[0, 4]).to eq("%PDF")
    end
  end

  describe "notifications" do
    it "lists the recipient's notifications" do
      seller = create(:user)
      shop   = create(:shop, owner: seller)
      order  = create(:order, shop: shop)
      OrderPlacedNotifier.with(record: order).deliver(seller)
      sign_in seller

      get notifications_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(order.number)
    end
  end

  describe "posting a review via Turbo Stream" do
    it "creates the review and returns a turbo stream" do
      buyer   = create(:user)
      product = create(:product, :with_variant)
      sign_in buyer

      post product_reviews_path(product),
           params: { review: { rating: 5, title: "Great", body: "Loved it" } },
           headers: { "Accept" => "text/vnd.turbo-stream.html" }

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(product.reviews.count).to eq(1)
    end
  end
end
