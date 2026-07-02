require "rails_helper"

RSpec.describe Order, type: :model do
  it { is_expected.to belong_to(:shop) }
  it { is_expected.to have_many(:items) }
  it { is_expected.to have_one(:payment) }

  it "auto-assigns a unique BZ- number" do
    expect(create(:order).number).to match(/\ABZ-[A-Z0-9]{10}\z/)
  end

  describe "state machine" do
    let(:order) { create(:order) }

    it "starts pending" do
      expect(order).to be_pending
    end

    it "runs the full lifecycle and stamps placed_at on payment" do
      order.pay!
      expect(order).to be_paid
      expect(order.placed_at).to be_present
      order.fulfill!
      order.ship!
      order.deliver!
      expect(order).to be_delivered
    end

    it "cannot ship before fulfilling" do
      order.pay!
      expect { order.ship! }.to raise_error(AASM::InvalidTransition)
    end
  end
end
