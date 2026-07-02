require "rails_helper"

RSpec.describe Product, type: :model do
  it { is_expected.to belong_to(:shop) }
  it { is_expected.to have_many(:variants) }
  it { is_expected.to validate_presence_of(:title) }

  it "generates a friendly slug from the title" do
    product = create(:product, title: "Shiny Copper Kettle")
    expect(product.slug).to eq("shiny-copper-kettle")
  end

  describe ".visible" do
    it "returns only kept, active products" do
      active = create(:product, status: :active)
      create(:product, status: :draft)
      discarded = create(:product, status: :active)
      discarded.discard
      expect(Product.visible).to contain_exactly(active)
    end
  end

  describe "full-text search" do
    it "finds products by keyword" do
      match = create(:product, title: "Blue Ceramic Mug")
      create(:product, title: "Red Leather Notebook")
      expect(Product.search_by_keyword("ceramic")).to include(match)
    end
  end
end
