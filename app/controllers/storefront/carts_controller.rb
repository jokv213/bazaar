module Storefront
  class CartsController < ApplicationController
    def show
      @cart  = current_cart
      @items = @cart.items
                    .includes(product_variant: { product: [ :shop, { images_attachments: :blob } ] })
    end
  end
end
