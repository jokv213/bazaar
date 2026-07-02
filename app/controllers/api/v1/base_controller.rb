module Api
  module V1
    class BaseController < ActionController::API
      include Pagy::Backend

      rescue_from ActiveRecord::RecordNotFound, with: :not_found

      private

      def authenticate!
        render_unauthorized unless current_api_user
      end

      def current_api_user
        return @current_api_user if defined?(@current_api_user)

        token   = request.headers["Authorization"]&.split(" ")&.last
        payload = token && JsonWebToken.decode(token)
        @current_api_user = payload && User.find_by(id: payload[:user_id])
      end

      def render_unauthorized
        render json: { error: "Unauthorized" }, status: :unauthorized
      end

      def not_found
        render json: { error: "Not found" }, status: :not_found
      end

      def pagination_meta(pagy)
        { page: pagy.page, pages: pagy.pages, count: pagy.count, next: pagy.next, prev: pagy.prev }
      end
    end
  end
end
