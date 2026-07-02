class Avo::Resources::Order < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :user_id, as: :number
    field :shop_id, as: :number
    field :coupon_id, as: :number
    field :number, as: :text
    field :state, as: :select, enum: ::Order.states
    field :subtotal_cents, as: :number
    field :discount_cents, as: :number
    field :shipping_cents, as: :number
    field :tax_cents, as: :number
    field :total_cents, as: :number
    field :currency, as: :text
    field :shipping_address, as: :code
    field :placed_at, as: :date_time
    field :user, as: :belongs_to
    field :shop, as: :belongs_to
    field :coupon, as: :belongs_to
    field :items, as: :has_many
    field :payment, as: :has_one
    field :shipment, as: :has_one
  end
end
