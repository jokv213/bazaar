module Payments
  # Charges an order's payment. Uses the Stripe API when STRIPE_SECRET_KEY is
  # configured, otherwise simulates a successful capture (dev/demo mode).
  class StripeCharge
    Result = Struct.new(:success, :error, keyword_init: true) do
      def success? = success
    end

    def initialize(order:, payment:)
      @order = order
      @payment = payment
    end

    def call
      @payment.save!
      stripe_configured? ? charge_via_stripe : simulate_success
    rescue Stripe::StripeError => e
      @payment.fail! if @payment.may_fail?
      Result.new(success: false, error: e.message)
    end

    private

    def stripe_configured?
      ENV["STRIPE_SECRET_KEY"].present?
    end

    def simulate_success
      @payment.update!(stripe_payment_intent_id: "pi_sim_#{SecureRandom.hex(10)}",
                       metadata: { simulated: true })
      @payment.authorize!
      @payment.capture!
      Result.new(success: true)
    end

    def charge_via_stripe
      intent = Stripe::PaymentIntent.create(
        amount: @payment.amount_cents,
        currency: @payment.currency.downcase,
        payment_method: "pm_card_visa",
        confirm: true,
        automatic_payment_methods: { enabled: true, allow_redirects: "never" }
      )
      @payment.update!(stripe_payment_intent_id: intent.id, metadata: { status: intent.status })
      @payment.authorize!
      @payment.capture!
      Result.new(success: true)
    end
  end
end
