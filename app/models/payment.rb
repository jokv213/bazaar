class Payment < ApplicationRecord
  include AASM

  belongs_to :order

  monetize :amount_cents, as: :amount, with_model_currency: :currency

  enum :state, { pending: 0, authorized: 1, paid: 2, failed: 3, refunded: 4 }

  aasm column: :state, enum: true do
    state :pending, initial: true
    state :authorized, :paid, :failed, :refunded

    event :authorize do
      transitions from: :pending, to: :authorized
    end
    event :capture do
      transitions from: %i[pending authorized], to: :paid, after: :mark_paid
    end
    event :fail do
      transitions from: %i[pending authorized], to: :failed
    end
    event :refund do
      transitions from: :paid, to: :refunded
    end
  end

  private

  def mark_paid
    update_column(:paid_at, Time.current)
  end
end
