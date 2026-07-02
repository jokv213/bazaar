class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product_variant

  monetize :unit_price_cents, as: :unit_price, with_model_currency: :currency

  validates :quantity, numericality: { greater_than: 0, only_integer: true }

  def subtotal = unit_price * quantity
end
