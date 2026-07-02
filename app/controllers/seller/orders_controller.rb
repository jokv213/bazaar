module Seller
  class OrdersController < BaseController
    before_action :set_order, only: %i[show fulfill ship deliver]

    def index
      @q = policy_scope(Order).ransack(params[:q])
      @q.sorts = "created_at desc" if @q.sorts.empty?
      scope = @q.result.includes(:user, :items)

      respond_to do |format|
        format.html { @pagy, @orders = pagy(scope) }
        format.xlsx do
          @orders = scope.limit(1000)
          response.headers["Content-Disposition"] =
            "attachment; filename=orders-#{Date.current}.xlsx"
        end
      end
    end

    def show; end

    def fulfill
      transition(:fulfill!, "fulfilled")
    end

    def ship
      ActiveRecord::Base.transaction do
        shipment = @order.shipment ||
                   @order.create_shipment!(carrier: "Yamato",
                                           tracking_number: "TRK#{SecureRandom.hex(5).upcase}")
        shipment.ship! if shipment.may_ship?
        @order.ship!
      end
      redirect_to seller_order_path(@order), notice: "Order marked shipped."
    rescue AASM::InvalidTransition
      redirect_to seller_order_path(@order), alert: "Fulfill the order before shipping."
    end

    def deliver
      ActiveRecord::Base.transaction do
        @order.shipment&.deliver! if @order.shipment&.may_deliver?
        @order.deliver!
      end
      redirect_to seller_order_path(@order), notice: "Order marked delivered."
    rescue AASM::InvalidTransition
      redirect_to seller_order_path(@order), alert: "Ship the order before delivering."
    end

    private

    def set_order
      @order = policy_scope(Order).includes(:user, :shipment, items: :product_variant).find(params[:id])
      authorize @order
    end

    def transition(event, label)
      @order.public_send(event)
      redirect_to seller_order_path(@order), notice: "Order marked #{label}."
    rescue AASM::InvalidTransition
      redirect_to seller_order_path(@order), alert: "That action isn't available right now."
    end
  end
end
