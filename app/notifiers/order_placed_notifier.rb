class OrderPlacedNotifier < Noticed::Event
  # Noticed persists notifications to the database automatically.
  notification_methods do
    def message
      "New order #{record.number} — #{amount}"
    end

    def url
      Rails.application.routes.url_helpers.seller_order_path(record)
    end

    def amount
      Money.new(record.total_cents, "JPY").format(symbol: "¥", no_cents_if_whole: true)
    end
  end
end
