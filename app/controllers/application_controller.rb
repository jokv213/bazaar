class ApplicationController < ActionController::Base
  include Pundit::Authorization
  include Pagy::Backend

  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?
  helper_method :current_cart

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  # The active cart for the current visitor (guest or signed-in).
  def current_cart
    @current_cart ||= find_or_build_cart
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[first_name last_name])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[first_name last_name])
  end

  private

  def find_or_build_cart
    if user_signed_in?
      cart = Cart.find_or_create_by!(user: current_user)
      merge_guest_cart_into(cart)
      cart
    else
      Cart.find_or_create_by!(guest_token: guest_token)
    end
  end

  def guest_token
    session[:guest_token] ||= SecureRandom.uuid
  end

  # When a guest signs in, fold their guest cart into the account cart.
  def merge_guest_cart_into(cart)
    token = session[:guest_token]
    return if token.blank?

    guest = Cart.find_by(guest_token: token)
    return if guest.nil? || guest == cart

    guest.items.find_each do |item|
      existing = cart.items.find_by(product_variant_id: item.product_variant_id)
      if existing
        existing.increment!(:quantity, item.quantity)
      else
        item.update!(cart: cart)
      end
    end
    guest.reload.destroy
    session.delete(:guest_token)
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back(fallback_location: root_path)
  end
end
