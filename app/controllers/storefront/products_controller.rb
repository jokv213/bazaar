module Storefront
  class ProductsController < ApplicationController
    SORTS = {
      "newest"  => { created_at: :desc },
      "rating"  => { average_rating: :desc },
      "popular" => { reviews_count: :desc }
    }.freeze

    def index
      @products = Product.visible.includes(:shop, :category, :variants, images_attachments: :blob)
      @products = @products.search_by_keyword(params[:q]) if params[:q].present?
      @products = filter_by_category(@products)
      @products = @products.order(SORTS.fetch(params[:sort], SORTS["newest"])) if params[:q].blank?
      @pagy, @products = pagy(@products)
      @categories = Category.roots.ordered
    end

    def show
      @product  = Product.visible.friendly.find(params[:slug])
      @variants = @product.variants.kept.order(:position)
      @reviews  = @product.reviews.kept.includes(:user).recent.limit(20)
      @related  = Product.visible.where(category_id: @product.category_id)
                         .where.not(id: @product.id).includes(:variants).limit(4)
    end

    private

    def filter_by_category(scope)
      return scope if params[:category].blank?

      @category = Category.friendly.find(params[:category])
      scope.where(category_id: [ @category.id, *@category.descendant_ids ])
    rescue ActiveRecord::RecordNotFound
      scope
    end
  end
end
