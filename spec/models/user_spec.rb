require "rails_helper"

RSpec.describe User, type: :model do
  it { is_expected.to have_one(:shop) }
  it { is_expected.to have_many(:orders) }

  it "assigns the buyer role by default" do
    user = create(:user)
    expect(user).to have_role(:buyer)
  end

  it "builds a full name from first and last names" do
    user = build(:user, first_name: "Taro", last_name: "Yamada")
    expect(user.full_name).to eq("Taro Yamada")
  end

  it "is a seller once it owns a shop" do
    seller = create(:user, :seller)
    expect(seller.seller?).to be(true)
  end
end
