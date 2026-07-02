class Avo::Resources::Review < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :user_id, as: :number
    field :product_id, as: :number
    field :rating, as: :number
    field :title, as: :text
    field :body, as: :textarea
    field :discarded_at, as: :date_time
    field :user, as: :belongs_to
    field :product, as: :belongs_to
  end
end
