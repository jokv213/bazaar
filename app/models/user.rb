class User < ApplicationRecord
  rolify

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable, :omniauthable, omniauth_providers: %i[google_oauth2]

  # ── Associations ────────────────────────────────────────────────
  has_one  :shop, foreign_key: :owner_id, inverse_of: :owner, dependent: :destroy
  has_many :addresses, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_many :reviews, dependent: :destroy
  has_many :favorites, dependent: :destroy
  has_many :favorite_products, through: :favorites, source: :product
  has_one  :cart, dependent: :destroy
  has_many :notifications, as: :recipient, dependent: :destroy, class_name: "Noticed::Notification"

  # ── Validations ─────────────────────────────────────────────────
  validates :first_name, :last_name, presence: true, on: :update

  # ── Roles (rolify): :admin, :seller, :buyer ─────────────────────
  after_create :assign_default_role

  def full_name
    [ first_name, last_name ].compact.join(" ").presence || email.split("@").first
  end

  def seller? = has_role?(:seller) || shop.present?
  def admin?  = has_role?(:admin)

  def self.from_omniauth(auth)
    where(provider: auth.provider, uid: auth.uid).first_or_create do |user|
      user.email      = auth.info.email
      user.password   = Devise.friendly_token[0, 20]
      user.first_name = auth.info.first_name
      user.last_name  = auth.info.last_name
    end
  end

  private

  def assign_default_role
    add_role(:buyer) if roles.blank?
  end
end
