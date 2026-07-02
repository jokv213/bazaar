class ProductDecorator < Draper::Decorator
  delegate_all

  def price_label
    range = object.price_range
    return "—" if range.nil?

    low, high = range
    low == high ? h.money(low) : "#{h.money(low)} – #{h.money(high)}"
  end

  def cover_image
    object.images.attached? ? object.images.first : nil
  end

  def rating
    object.average_rating.to_f
  end

  def out_of_stock?
    object.total_stock.zero?
  end
end
