module Storefront
  class CategoriesController < ApplicationController
    def show
      @category = Category.friendly.find(params[:slug])
      ids = [ @category.id, *@category.descendant_ids ]
      @pagy, @products = pagy(
        Product.visible.where(category_id: ids)
               .includes(:shop, :variants, images_attachments: :blob).order(created_at: :desc)
      )
    end
  end
end
