class Order < ApplicationRecord
  include AASM
  include PublicActivity::Model
  tracked only: %i[create]

  belongs_to :user, optional: true
  belongs_to :shop
  belongs_to :coupon, optional: true
  has_many :items, class_name: "OrderItem", dependent: :destroy
  has_one  :payment, dependent: :destroy
  has_one  :shipment, dependent: :destroy

  monetize :subtotal_cents, as: :subtotal,     with_model_currency: :currency
  monetize :discount_cents, as: :discount,     with_model_currency: :currency
  monetize :shipping_cents, as: :shipping_fee, with_model_currency: :currency
  monetize :tax_cents,      as: :tax,          with_model_currency: :currency
  monetize :total_cents,    as: :total,        with_model_currency: :currency

  enum :state, {
    pending: 0, paid: 1, fulfilled: 2, shipped: 3, delivered: 4, cancelled: 5, refunded: 6
  }

  before_validation :assign_number, on: :create
  validates :number, presence: true, uniqueness: true

  aasm column: :state, enum: true do
    state :pending, initial: true
    state :paid, :fulfilled, :shipped, :delivered, :cancelled, :refunded

    event :pay do
      transitions from: :pending, to: :paid, after: :touch_placed_at
    end
    event :fulfill do
      transitions from: :paid, to: :fulfilled
    end
    event :ship do
      transitions from: :fulfilled, to: :shipped
    end
    event :deliver do
      transitions from: :shipped, to: :delivered
    end
    event :cancel do
      transitions from: %i[pending paid fulfilled], to: :cancelled
    end
    event :refund do
      transitions from: %i[paid fulfilled shipped delivered], to: :refunded
    end
  end

  scope :recent, -> { order(created_at: :desc) }

  def self.ransackable_attributes(_auth = nil)
    %w[number state total_cents created_at placed_at]
  end

  def self.ransackable_associations(_auth = nil)
    %w[shop user items]
  end

  private

  def assign_number
    self.number ||= "BZ-#{SecureRandom.alphanumeric(10).upcase}"
  end

  def touch_placed_at
    update_column(:placed_at, Time.current)
  end
end
