module Storefront
  class ReviewsController < ApplicationController
    before_action :authenticate_user!

    def create
      @product = Product.visible.friendly.find(params[:product_slug])
      @review = @product.reviews.build(review_params.merge(user: current_user))

      if @review.save
        respond_to do |format|
          format.turbo_stream
          format.html { redirect_to product_path(@product), notice: "Thanks for your review!" }
        end
      else
        respond_to do |format|
          format.turbo_stream do
            render turbo_stream: turbo_stream.replace(
              "review-form",
              partial: "storefront/reviews/form",
              locals: { product: @product, review: @review }
            )
          end
          format.html { redirect_to product_path(@product), alert: @review.errors.full_messages.to_sentence }
        end
      end
    end

    def destroy
      review = current_user.reviews.find(params[:id])
      review.discard
      redirect_to product_path(review.product), notice: "Review removed."
    end

    private

    def review_params
      params.require(:review).permit(:rating, :title, :body)
    end
  end
end
