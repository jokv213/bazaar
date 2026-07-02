module Storefront
  class NotificationsController < ApplicationController
    before_action :authenticate_user!

    def index
      @pagy, @notifications = pagy(current_user.notifications.includes(:event).order(created_at: :desc))
    end

    def read
      notification = current_user.notifications.find(params[:id])
      notification.update(read_at: Time.current)
      redirect_to(target_url(notification) || notifications_path)
    end

    def read_all
      current_user.notifications.where(read_at: nil).update_all(read_at: Time.current)
      redirect_to notifications_path, notice: "All notifications marked as read."
    end

    private

    def target_url(notification)
      notification.url.presence
    rescue StandardError
      nil
    end
  end
end
