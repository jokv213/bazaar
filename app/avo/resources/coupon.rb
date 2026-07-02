class Avo::Resources::Coupon < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :shop_id, as: :number
    field :code, as: :text
    field :discount_type, as: :select, enum: ::Coupon.discount_types
    field :value, as: :number
    field :usage_limit, as: :number
    field :used_count, as: :number
    field :expires_at, as: :date_time
    field :shop, as: :belongs_to
    field :orders, as: :has_many
  end
end
