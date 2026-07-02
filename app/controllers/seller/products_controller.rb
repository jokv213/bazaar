module Seller
  class ProductsController < BaseController
    before_action :set_product, only: %i[edit update destroy publish archive]

    def index
      @pagy, @products = pagy(
        policy_scope(Product).includes(:category, :variants).order(created_at: :desc)
      )
    end

    def new
      @product = current_shop.products.build
      @product.variants.build
      authorize @product
    end

    def create
      @product = current_shop.products.build(product_params)
      authorize @product
      if @product.save
        redirect_to seller_products_path, notice: "Product created."
      else
        @product.variants.build if @product.variants.empty?
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @product.update(product_params)
        redirect_to seller_products_path, notice: "Product updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product.discard
      redirect_to seller_products_path, notice: "Product removed."
    end

    def publish
      @product.update(status: :active)
      redirect_to seller_products_path, notice: "Product published."
    end

    def archive
      @product.update(status: :archived)
      redirect_to seller_products_path, notice: "Product archived."
    end

    private

    def set_product
      @product = current_shop.products.friendly.find(params[:id])
      authorize @product
    end

    def product_params
      params.require(:product).permit(
        :title, :description, :category_id, :status,
        images: [],
        variants_attributes: %i[id sku name price_cents stock_quantity position _destroy]
      )
    end
  end
end
