class Address < ApplicationRecord
  belongs_to :user

  validates :full_name, :postal_code, :prefecture, :city, :line1, presence: true

  scope :default_first, -> { order(default: :desc, created_at: :asc) }

  before_save :unset_other_defaults, if: -> { default? && will_save_change_to_default? }

  def to_shipping_hash
    { full_name:, phone:, postal_code:, prefecture:, city:, line1:, line2:, country: }
  end

  def one_line
    "#{postal_code} #{prefecture}#{city}#{line1}#{line2}"
  end

  private

  def unset_other_defaults
    user.addresses.where.not(id: id).update_all(default: false)
  end
end
