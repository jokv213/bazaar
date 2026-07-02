class Review < ApplicationRecord
  include Discard::Model

  belongs_to :user
  belongs_to :product, counter_cache: :reviews_count

  validates :rating, inclusion: { in: 1..5 }
  validates :user_id, uniqueness: { scope: :product_id }

  after_save_commit :refresh_product_rating
  after_discard :refresh_product_rating

  scope :recent, -> { order(created_at: :desc) }

  private

  def refresh_product_rating
    avg = product.reviews.kept.average(:rating) || 0
    product.update_column(:average_rating, avg.round(2))
  end
end
