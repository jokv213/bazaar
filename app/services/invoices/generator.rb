require "prawn"
require "prawn/table"

module Invoices
  # Renders a PDF invoice for an order using Prawn. Amounts are formatted as
  # ASCII ("JPY 1,980") to stay within the built-in font's glyph set.
  class Generator
    def initialize(order)
      @order = order
    end

    def render
      doc = Prawn::Document.new(page_size: "A4", margin: 40)

      doc.text "INVOICE", size: 26, style: :bold, color: "4F46E5"
      doc.text "Bazaar Marketplace", size: 10, color: "888888"
      doc.move_down 16

      doc.text "Order:  #{@order.number}"
      doc.text "Date:   #{@order.created_at.strftime('%Y-%m-%d')}"
      doc.text "Shop:   #{@order.shop.name}"
      doc.text "Status: #{@order.state.humanize}"
      doc.move_down 16

      rows = [ %w[Item SKU Qty Unit Subtotal] ]
      @order.items.each do |item|
        rows << [
          item.title_snapshot, item.sku_snapshot, item.quantity.to_s,
          amount(item.unit_price), amount(item.subtotal)
        ]
      end

      doc.table(rows, header: true, width: doc.bounds.width) do
        row(0).font_style = :bold
        row(0).background_color = "1E293B"
        row(0).text_color = "FFFFFF"
        columns(2..4).align = :right
      end

      doc.move_down 16
      doc.text "Subtotal: #{amount(@order.subtotal)}",     align: :right
      doc.text "Discount: -#{amount(@order.discount)}",    align: :right
      doc.text "Shipping: #{amount(@order.shipping_fee)}", align: :right
      doc.text "Tax:      #{amount(@order.tax)}",          align: :right
      doc.move_down 4
      doc.text "TOTAL:    #{amount(@order.total)}", size: 14, style: :bold, align: :right

      doc.render
    end

    private

    def amount(money)
      "JPY #{money.format(symbol: false, no_cents_if_whole: true)}"
    end
  end
end
