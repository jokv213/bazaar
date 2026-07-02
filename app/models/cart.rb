class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :items, class_name: "CartItem", dependent: :destroy
  has_many :product_variants, through: :items

  enum :status, { active: 0, converted: 1, abandoned: 2 }, default: :active

  def subtotal
    cents = items.includes(:product_variant).sum { |i| i.unit_price.cents * i.quantity }
    Money.new(cents, "JPY")
  end

  def item_count = items.sum(:quantity)
  def empty? = items.empty?

  # Group cart items by seller shop — checkout creates one order per shop.
  def grouped_by_shop
    items.includes(product_variant: { product: :shop }).group_by { |i| i.product_variant.product.shop }
  end
end
