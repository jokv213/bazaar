class ProductCardComponent < ViewComponent::Base
  attr_reader :product

  def initialize(product:)
    @product = product.is_a?(ProductDecorator) ? product : product.decorate
  end

  def placeholder_hue
    product.title.bytes.sum % 360
  end
end
