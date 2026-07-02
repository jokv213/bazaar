class ShopSerializer
  include JSONAPI::Serializer

  attributes :name, :slug, :description, :city, :country
end
