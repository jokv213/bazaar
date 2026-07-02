class Shipment < ApplicationRecord
  include AASM

  belongs_to :order

  enum :state, { pending: 0, shipped: 1, delivered: 2 }

  aasm column: :state, enum: true do
    state :pending, initial: true
    state :shipped, :delivered

    event :ship do
      transitions from: :pending, to: :shipped, after: :stamp_shipped
    end
    event :deliver do
      transitions from: :shipped, to: :delivered, after: :stamp_delivered
    end
  end

  private

  def stamp_shipped   = update_column(:shipped_at, Time.current)
  def stamp_delivered = update_column(:delivered_at, Time.current)
end
