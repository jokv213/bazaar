module Api
  module V1
    class OrdersController < BaseController
      before_action :authenticate!

      def index
        @pagy, records = pagy(current_api_user.orders.recent, limit: 20)
        render json: OrderSerializer.new(records, meta: pagination_meta(@pagy)).serializable_hash
      end

      def show
        order = current_api_user.orders.find(params[:id])
        render json: OrderSerializer.new(order, include: [ :items ]).serializable_hash
      end
    end
  end
end
