module Seller
  class BaseController < ApplicationController
    layout "seller"

    before_action :authenticate_user!
    before_action :require_seller

    helper_method :current_shop

    private

    def current_shop
      @current_shop ||= current_user.shop
    end

    def require_seller
      return if current_shop.present?

      redirect_to root_path, alert: "You need a seller shop to access that area."
    end
  end
end
