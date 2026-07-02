module Storefront
  class OrdersController < ApplicationController
    before_action :authenticate_user!

    def index
      @pagy, @orders = pagy(
        current_user.orders.recent.includes(:shop, :payment, items: :product_variant)
      )
    end

    def show
      @order = current_user.orders
                           .includes(:shop, :payment, :shipment, items: { product_variant: :product })
                           .find(params[:id])
    end
  end
end
