module Seller
  class DashboardController < BaseController
    def index
      orders = current_shop.orders

      @orders_count   = orders.count
      @products_count = current_shop.products.kept.count
      @pending_count  = orders.paid.count
      @revenue        = Money.new(orders.where.not(state: %i[cancelled refunded]).sum(:total_cents), "JPY")

      @recent_orders  = orders.recent.includes(:user).limit(8)
      @top_products   = current_shop.products.kept.order(reviews_count: :desc).limit(5)
      @sales_by_day   = orders.group_by_day(:created_at, last: 30, format: "%-m/%-d").sum(:total_cents)
      @orders_by_state = orders.group(:state).count.transform_keys(&:humanize)
      @activities     = recent_activities
    end

    private

    def recent_activities
      product_ids = current_shop.products.ids.presence || [ 0 ]
      order_ids   = current_shop.orders.ids.presence || [ 0 ]

      PublicActivity::Activity
        .where(
          "(trackable_type = 'Product' AND trackable_id IN (:products)) " \
          "OR (trackable_type = 'Order' AND trackable_id IN (:orders))",
          products: product_ids, orders: order_ids
        )
        .order(created_at: :desc)
        .limit(8)
    end
  end
end
