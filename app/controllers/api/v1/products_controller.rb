module Api
  module V1
    class ProductsController < BaseController
      def index
        products = Product.visible.includes(:shop, :variants)
        products = products.search_by_keyword(params[:q]) if params[:q].present?
        @pagy, records = pagy(products, limit: params.fetch(:per_page, 20).to_i.clamp(1, 100))

        render json: ProductSerializer.new(
          records, include: [ :shop ], meta: pagination_meta(@pagy)
        ).serializable_hash
      end

      def show
        product = Product.visible.friendly.find(params[:id])
        render json: ProductSerializer.new(product, include: %i[shop variants]).serializable_hash
      end
    end
  end
end
