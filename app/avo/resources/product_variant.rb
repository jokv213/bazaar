class Avo::Resources::ProductVariant < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :product_id, as: :number
    field :sku, as: :text
    field :name, as: :text
    field :price_cents, as: :number
    field :price_currency, as: :text
    field :stock_quantity, as: :number
    field :position, as: :number
    field :options, as: :code
    field :discarded_at, as: :date_time
    field :product, as: :belongs_to
    field :cart_items, as: :has_many
    field :order_items, as: :has_many
  end
end
