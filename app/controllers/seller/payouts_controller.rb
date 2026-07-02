module Seller
  class PayoutsController < BaseController
    def index
      @pagy, @payouts = pagy(current_shop.payouts.order(period_end: :desc))
      @total_paid = Money.new(current_shop.payouts.paid.sum(:amount_cents), "JPY")
      @pending    = Money.new(current_shop.payouts.pending.sum(:amount_cents), "JPY")
    end
  end
end
