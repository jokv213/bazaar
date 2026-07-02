class ProductSerializer
  include JSONAPI::Serializer

  attributes :title, :slug, :description, :status, :average_rating, :reviews_count

  attribute :min_price_cents do |product|
    product.variants.minimum(:price_cents)
  end

  belongs_to :shop
  has_many :variants, serializer: ProductVariantSerializer
end
