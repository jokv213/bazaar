class CartItem < ApplicationRecord
  belongs_to :cart
  belongs_to :product_variant

  delegate :product, to: :product_variant

  validates :quantity, numericality: { greater_than: 0, only_integer: true }
  validate :sufficient_stock

  def unit_price = product_variant.price
  def subtotal   = unit_price * quantity

  private

  def sufficient_stock
    return if product_variant.nil?

    errors.add(:quantity, "exceeds available stock") unless product_variant.in_stock?(quantity)
  end
end
