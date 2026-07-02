module Api
  module V1
    class AuthenticationController < BaseController
      def create
        user = User.find_by(email: params[:email].to_s.downcase)

        if user&.valid_password?(params[:password])
          token = JsonWebToken.encode(user_id: user.id)
          render json: {
            token: token,
            user: { id: user.id, email: user.email, name: user.full_name }
          }
        else
          render json: { error: "Invalid email or password" }, status: :unauthorized
        end
      end
    end
  end
end
