class ProductVariant < ApplicationRecord
  include Discard::Model

  belongs_to :product
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :restrict_with_error

  acts_as_list scope: :product

  monetize :price_cents  # uses the price_currency column

  validates :sku, presence: true, uniqueness: true
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0, only_integer: true }

  scope :available, -> { kept.where("stock_quantity > 0") }

  def in_stock?(qty = 1) = stock_quantity >= qty
  def decrement_stock!(qty) = decrement!(:stock_quantity, qty)
  def label = name.presence || sku
end
