module Checkout
  # Splits the cart into one order per seller shop, charges payment,
  # decrements stock, and marks the cart converted — all atomically.
  class ProcessOrder
    class ProcessingError < StandardError; end

    Result = Struct.new(:success, :orders, :error, keyword_init: true) do
      def success? = success
    end

    SHIPPING_FEE = 500
    TAX_RATE     = 0.10

    def initialize(cart:, user:, shipping_address:, coupon_code: nil)
      @cart = cart
      @user = user
      @shipping_address = shipping_address
      @coupon_code = coupon_code
    end

    def call
      return failure("Your cart is empty.") if @cart.empty?

      orders = []
      ActiveRecord::Base.transaction do
        coupon = find_coupon
        @cart.grouped_by_shop.each do |shop, items|
          orders << build_order_for(shop, items, coupon)
        end
        @cart.update!(status: :converted)
      end

      orders.each do |order|
        OrderConfirmationJob.perform_later(order.id)
        notify_seller(order)
      end
      Result.new(success: true, orders: orders)
    rescue ActiveRecord::RecordInvalid, ProcessingError => e
      failure(e.message)
    end

    private

    def build_order_for(shop, items, coupon)
      subtotal = items.sum { |i| i.unit_price.cents * i.quantity }
      applied  = applicable_coupon(coupon, shop)
      discount = applied ? applied.discount_for(Money.new(subtotal, "JPY")).cents : 0
      taxable  = [ subtotal - discount, 0 ].max
      tax      = (taxable * TAX_RATE).round
      total    = taxable + SHIPPING_FEE + tax

      order = Order.create!(
        user: @user, shop: shop, coupon: applied,
        subtotal_cents: subtotal, discount_cents: discount,
        shipping_cents: SHIPPING_FEE, tax_cents: tax, total_cents: total,
        shipping_address: @shipping_address
      )

      items.each { |item| fulfill_item(order, item) }

      payment = order.build_payment(amount_cents: total)
      charge = Payments::StripeCharge.new(order: order, payment: payment).call
      raise ProcessingError, charge.error unless charge.success?

      order.pay!
      applied&.increment!(:used_count)
      order
    end

    def fulfill_item(order, item)
      variant = item.product_variant
      unless variant.in_stock?(item.quantity)
        raise ProcessingError, "#{variant.product.title} is out of stock."
      end

      variant.decrement_stock!(item.quantity)
      order.items.create!(
        product_variant: variant, title_snapshot: variant.product.title,
        sku_snapshot: variant.sku, quantity: item.quantity,
        unit_price_cents: variant.price_cents
      )
    end

    def applicable_coupon(coupon, shop)
      return nil unless coupon
      return coupon if coupon.shop_id.nil? || coupon.shop_id == shop.id

      nil
    end

    def find_coupon
      return if @coupon_code.blank?

      Coupon.live.where("lower(code) = ?", @coupon_code.downcase).first
    end

    def notify_seller(order)
      OrderPlacedNotifier.with(record: order).deliver(order.shop.owner)
    rescue StandardError => e
      Rails.logger.warn("[checkout] seller notification failed: #{e.message}")
    end

    def failure(message)
      Result.new(success: false, orders: [], error: message)
    end
  end
end
