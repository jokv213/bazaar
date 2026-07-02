module Storefront
  class FavoritesController < ApplicationController
    before_action :authenticate_user!

    def create
      product = Product.visible.friendly.find(params[:product_id])
      current_user.favorites.find_or_create_by!(product: product)
      redirect_back fallback_location: product_path(product), notice: "Saved to favorites."
    end

    def destroy
      favorite = current_user.favorites.find(params[:id])
      product = favorite.product
      favorite.destroy
      redirect_back fallback_location: product_path(product), notice: "Removed from favorites."
    end
  end
end
