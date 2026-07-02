class Avo::Resources::User < Avo::BaseResource
  # self.includes = []
  # self.attachments = []
  # self.search = {
  #   query: -> { query.ransack(id_eq: q, m: "or").result(distinct: false) }
  # }

  def fields
    field :id, as: :id
    field :first_name, as: :text
    field :last_name, as: :text
    field :locale, as: :text
    field :provider, as: :text
    field :uid, as: :text
    field :email, as: :text
    field :sign_in_count, as: :number
    field :current_sign_in_at, as: :date_time
    field :last_sign_in_at, as: :date_time
    field :current_sign_in_ip, as: :text
    field :last_sign_in_ip, as: :text
    field :roles, as: :has_and_belongs_to_many
    field :shop, as: :has_one
    field :addresses, as: :has_many
    field :orders, as: :has_many
    field :reviews, as: :has_many
    field :favorites, as: :has_many
    field :favorite_products, as: :has_many, through: :favorites
    field :cart, as: :has_one
  end
end
