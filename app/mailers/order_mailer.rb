class OrderMailer < ApplicationMailer
  def confirmation(order)
    @order = order
    @items = order.items.includes(:product_variant)
    mail(
      to: order.user&.email || "guest@bazaar.test",
      subject: "Your Bazaar order #{order.number} is confirmed"
    )
  end
end
