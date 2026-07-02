module Api
  module V1
    class ShopsController < BaseController
      def index
        @pagy, records = pagy(Shop.visible.order(:name), limit: 50)
        render json: ShopSerializer.new(records, meta: pagination_meta(@pagy)).serializable_hash
      end

      def show
        shop = Shop.visible.friendly.find(params[:id])
        render json: ShopSerializer.new(shop).serializable_hash
      end
    end
  end
end
