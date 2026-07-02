class OrderPolicy < ApplicationPolicy
  def show?    = owner? || buyer? || admin?
  def fulfill? = owner?
  def ship?    = owner?
  def deliver? = owner?

  private

  def owner? = admin? || (user&.shop && record.shop_id == user.shop.id)
  def buyer? = record.user_id.present? && record.user_id == user&.id
  def admin? = user&.has_role?(:admin)

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user&.has_role?(:admin)
        scope.all
      elsif user&.shop
        scope.where(shop_id: user.shop.id)
      else
        scope.where(user_id: user&.id)
      end
    end
  end
end
