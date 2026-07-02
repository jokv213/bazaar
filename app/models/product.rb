class Product < ApplicationRecord
  extend FriendlyId
  friendly_id :title, use: :slugged
  include Discard::Model
  include PgSearch::Model
  include PublicActivity::Model
  tracked only: %i[create update],
          owner: ->(controller, _model) { controller&.current_user }

  belongs_to :shop
  belongs_to :category, optional: true
  has_many :variants, class_name: "ProductVariant", dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :order_items, through: :variants
  has_many_attached :images

  accepts_nested_attributes_for :variants, allow_destroy: true, reject_if: :all_blank

  enum :status, { draft: 0, active: 1, archived: 2 }, default: :draft

  pg_search_scope :search_by_keyword,
                  against: { title: "A", description: "B" },
                  using: { tsearch: { prefix: true, dictionary: "simple" } }

  validates :title, presence: true, length: { maximum: 200 }

  scope :visible,  -> { kept.active }
  scope :in_stock, -> { joins(:variants).where("product_variants.stock_quantity > 0").distinct }

  after_save :stamp_published_at, if: -> { saved_change_to_status? && active? }

  def price_range
    prices = variants.map(&:price)
    return nil if prices.empty?

    [ prices.min, prices.max ]
  end

  def min_price = variants.minimum(:price_cents)&.then { |c| Money.new(c, "JPY") }
  def total_stock = variants.sum(:stock_quantity)

  def self.ransackable_attributes(_auth = nil)
    %w[title status average_rating reviews_count created_at]
  end

  def self.ransackable_associations(_auth = nil)
    %w[shop category variants]
  end

  private

  def stamp_published_at
    update_column(:published_at, Time.current) if published_at.nil?
  end
end
