class ProductPolicy < ApplicationPolicy
  def show?    = true
  def create?  = seller?
  def update?  = owner?
  def destroy? = owner?
  def publish? = owner?
  def archive? = owner?

  private

  def seller? = admin? || user&.shop.present?
  def owner?  = admin? || (user&.shop && record.shop_id == user.shop.id)
  def admin?  = user&.has_role?(:admin)

  class Scope < ApplicationPolicy::Scope
    def resolve
      if user&.has_role?(:admin)
        scope.all
      elsif user&.shop
        scope.where(shop_id: user.shop.id)
      else
        scope.none
      end
    end
  end
end
