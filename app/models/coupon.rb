class Coupon < ApplicationRecord
  belongs_to :shop, optional: true # null = platform-wide
  has_many :orders, dependent: :nullify

  enum :discount_type, { percentage: 0, fixed: 1 }, default: :percentage

  validates :code, presence: true, uniqueness: { case_sensitive: false }
  validates :value, numericality: { greater_than: 0 }

  scope :live, -> { where("expires_at IS NULL OR expires_at > ?", Time.current) }

  def expired?   = expires_at.present? && expires_at.past?
  def exhausted? = usage_limit.present? && used_count >= usage_limit
  def usable?    = !expired? && !exhausted?

  def discount_for(subtotal_money)
    return Money.new(0, subtotal_money.currency) unless usable?

    if percentage?
      subtotal_money * (value / 100.0)
    else
      [ Money.new(value, subtotal_money.currency), subtotal_money ].min
    end
  end
end
