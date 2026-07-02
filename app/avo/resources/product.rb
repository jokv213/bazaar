class Avo::Resources::Product < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :shop_id, as: :number
    field :category_id, as: :number
    field :title, as: :text
    field :slug, as: :text
    field :description, as: :textarea
    field :status, as: :select, enum: ::Product.statuses
    field :average_rating, as: :number
    field :reviews_count, as: :number
    field :published_at, as: :date_time
    field :discarded_at, as: :date_time
    field :images, as: :files
    field :shop, as: :belongs_to
    field :category, as: :belongs_to
    field :variants, as: :has_many
    field :reviews, as: :has_many
    field :favorites, as: :has_many
    field :order_items, as: :has_many, through: :variants
  end
end
