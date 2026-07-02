class Avo::Resources::Payout < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :shop_id, as: :number
    field :amount_cents, as: :number
    field :currency, as: :text
    field :state, as: :select, enum: ::Payout.states
    field :period_start, as: :date
    field :period_end, as: :date
    field :paid_at, as: :date_time
    field :shop, as: :belongs_to
  end
end
