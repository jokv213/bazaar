class Shop < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged
  include Discard::Model

  belongs_to :owner, class_name: "User", inverse_of: :shop
  has_many :products, dependent: :destroy
  has_many :orders, dependent: :restrict_with_error
  has_many :coupons, dependent: :destroy
  has_many :payouts, dependent: :destroy

  has_one_attached :logo

  enum :status, { pending: 0, active: 1, suspended: 2 }, default: :pending

  geocoded_by :full_address
  after_validation :geocode, if: :should_geocode?

  validates :name, presence: true, length: { maximum: 120 }
  validates :commission_rate,
            numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }

  scope :visible, -> { kept.active }

  def full_address
    [ address, city, country ].compact_blank.join(", ")
  end

  def self.ransackable_attributes(_auth = nil) = %w[name status city created_at]
  def self.ransackable_associations(_auth = nil) = %w[products]

  private

  def should_geocode?
    ENV["GEOCODE"].present? && (address_changed? || city_changed?)
  end
end
