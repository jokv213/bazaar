class Payout < ApplicationRecord
  include AASM

  belongs_to :shop

  monetize :amount_cents, as: :amount, with_model_currency: :currency

  enum :state, { pending: 0, paid: 1 }

  validates :period_start, :period_end, presence: true

  aasm column: :state, enum: true do
    state :pending, initial: true
    state :paid

    event :mark_paid do
      transitions from: :pending, to: :paid, after: :stamp_paid
    end
  end

  private

  def stamp_paid
    update_column(:paid_at, Time.current)
  end
end
