class Avo::Resources::Shipment < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :order_id, as: :number
    field :carrier, as: :text
    field :tracking_number, as: :text
    field :state, as: :select, enum: ::Shipment.states
    field :shipped_at, as: :date_time
    field :delivered_at, as: :date_time
    field :order, as: :belongs_to
  end
end
