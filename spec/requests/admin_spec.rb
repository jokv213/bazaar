require "rails_helper"

RSpec.describe "Admin (Avo)", type: :request do
  it "keeps non-admins out of /admin (route hidden → 404)" do
    sign_in create(:user)
    get "/admin"
    expect(response.status).to be_in([ 302, 404 ])
  end

  it "lets admins reach /admin" do
    sign_in create(:user, :admin)
    get "/admin"
    expect(response).not_to redirect_to(new_user_session_path)
    expect(response.status).to be_in([ 200, 301, 302 ])
  end
end
