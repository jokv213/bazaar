module Storefront
  class CartItemsController < ApplicationController
    def create
      variant = ProductVariant.available.find(params[:product_variant_id])
      qty     = params.fetch(:quantity, 1).to_i.clamp(1, 99)
      item    = current_cart.items.find_or_initialize_by(product_variant: variant)
      item.quantity = item.new_record? ? qty : item.quantity + qty

      if item.save
        redirect_to cart_path, notice: "Added to cart."
      else
        redirect_back fallback_location: cart_path, alert: item.errors.full_messages.to_sentence
      end
    end

    def update
      item = current_cart.items.find(params[:id])
      if item.update(quantity: params[:quantity].to_i.clamp(1, 99))
        redirect_to cart_path, notice: "Cart updated."
      else
        redirect_to cart_path, alert: item.errors.full_messages.to_sentence
      end
    end

    def destroy
      current_cart.items.find(params[:id]).destroy
      redirect_to cart_path, notice: "Removed from cart."
    end
  end
end
