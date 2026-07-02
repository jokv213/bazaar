module Storefront
  class HomeController < ApplicationController
    def index
      base = Product.visible.includes(:shop, :variants, images_attachments: :blob)
      @featured   = base.order(reviews_count: :desc, average_rating: :desc).limit(8)
      @newest     = base.order(created_at: :desc).limit(8)
      @categories = Category.roots.ordered
      @shops      = Shop.visible.limit(6)
    end
  end
end
