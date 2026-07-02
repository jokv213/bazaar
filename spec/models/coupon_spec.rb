require "rails_helper"

RSpec.describe Coupon, type: :model do
  let(:subtotal) { Money.new(1000, "JPY") }

  it "computes a percentage discount" do
    coupon = build(:coupon, discount_type: :percentage, value: 10)
    expect(coupon.discount_for(subtotal)).to eq(Money.new(100, "JPY"))
  end

  it "caps a fixed discount at the subtotal" do
    coupon = build(:coupon, discount_type: :fixed, value: 5000)
    expect(coupon.discount_for(subtotal)).to eq(subtotal)
  end

  it "returns zero when expired" do
    coupon = build(:coupon, discount_type: :percentage, value: 10, expires_at: 1.day.ago)
    expect(coupon.discount_for(subtotal)).to eq(Money.new(0, "JPY"))
  end

  it "returns zero when the usage limit is exhausted" do
    coupon = build(:coupon, value: 10, usage_limit: 1, used_count: 1)
    expect(coupon).not_to be_usable
  end
end
