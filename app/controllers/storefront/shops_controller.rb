module Storefront
  class ShopsController < ApplicationController
    def show
      @shop = Shop.visible.friendly.find(params[:slug])
      @pagy, @products = pagy(
        @shop.products.visible.includes(:variants, images_attachments: :blob).order(created_at: :desc)
      )
    end
  end
end
