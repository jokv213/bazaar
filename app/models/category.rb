class Category < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  has_ancestry orphan_strategy: :adopt
  acts_as_list scope: [ :ancestry ]

  has_many :products, dependent: :nullify

  validates :name, presence: true, uniqueness: { scope: :ancestry }

  scope :ordered, -> { order(:position) }

  def self.ransackable_attributes(_auth = nil) = %w[name created_at]
  def self.ransackable_associations(_auth = nil) = %w[products]
end
