class Avo::Resources::Shop < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :owner_id, as: :number
    field :name, as: :text
    field :slug, as: :text
    field :description, as: :textarea
    field :status, as: :select, enum: ::Shop.statuses
    field :commission_rate, as: :number
    field :country, as: :country
    field :city, as: :text
    field :address, as: :text
    field :latitude, as: :number
    field :longitude, as: :number
    field :discarded_at, as: :date_time
    field :logo, as: :file
    field :owner, as: :belongs_to
    field :products, as: :has_many
    field :orders, as: :has_many
    field :coupons, as: :has_many
    field :payouts, as: :has_many
  end
end
