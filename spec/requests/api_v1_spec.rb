require "rails_helper"

RSpec.describe "API v1", type: :request do
  let(:user) { create(:user, password: "password123") }

  def auth_token(email, password)
    post "/api/v1/auth", params: { email: email, password: password }, as: :json
    JSON.parse(response.body)["token"]
  end

  it "issues a JWT for valid credentials" do
    expect(auth_token(user.email, "password123")).to be_present
  end

  it "rejects invalid credentials" do
    post "/api/v1/auth", params: { email: user.email, password: "wrong" }, as: :json
    expect(response).to have_http_status(:unauthorized)
  end

  it "lists products publicly in JSON:API format" do
    create(:product, :with_variant)
    get "/api/v1/products"
    expect(response).to have_http_status(:ok)
    body = JSON.parse(response.body)
    expect(body["data"]).to be_an(Array)
    expect(body["meta"]).to include("count")
  end

  it "requires a token for orders" do
    get "/api/v1/orders"
    expect(response).to have_http_status(:unauthorized)

    token = auth_token(user.email, "password123")
    get "/api/v1/orders", headers: { "Authorization" => "Bearer #{token}" }
    expect(response).to have_http_status(:ok)
  end
end
