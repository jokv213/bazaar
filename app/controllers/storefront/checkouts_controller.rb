module Storefront
  class CheckoutsController < ApplicationController
    before_action :authenticate_user!

    def show
      if current_cart.empty?
        redirect_to cart_path, alert: "Your cart is empty."
        return
      end
      @cart      = current_cart
      @addresses = current_user.addresses.default_first
      @address   = @addresses.first || current_user.addresses.build
    end

    def create
      result = Checkout::ProcessOrder.new(
        cart: current_cart,
        user: current_user,
        shipping_address: resolve_address,
        coupon_code: params[:coupon_code]
      ).call

      if result.success?
        redirect_to orders_path,
                    notice: "Order placed! #{result.orders.size} order(s) created."
      else
        redirect_to checkout_path, alert: result.error
      end
    rescue ActiveRecord::RecordInvalid => e
      redirect_to checkout_path, alert: e.message
    end

    private

    def resolve_address
      if params[:address_id].present?
        current_user.addresses.find(params[:address_id]).to_shipping_hash
      else
        current_user.addresses
                    .create!(address_params.merge(default: current_user.addresses.none?))
                    .to_shipping_hash
      end
    end

    def address_params
      params.require(:address)
            .permit(:full_name, :phone, :postal_code, :prefecture, :city, :line1, :line2)
    end
  end
end
