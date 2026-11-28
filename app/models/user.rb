# [ВЛАСНИЙ КОД] Модель користувача. Ролі customer / manager / admin (guest — це відсутність входу).
class User < ApplicationRecord
  has_secure_password # [ГЕНЕРОВАНО Rails + bcrypt] хешування пароля, authenticate, підтвердження пароля

  enum :role, { customer: 0, manager: 1, admin: 2 }, validate: true

  has_one  :cart, dependent: :destroy
  has_many :orders, dependent: :restrict_with_error
  has_many :reviews, dependent: :destroy
  has_many :wishlist_items, dependent: :destroy
  has_many :wishlist_products, through: :wishlist_items, source: :product
  has_many :contact_messages, dependent: :nullify

  PHONE_FORMAT = /\A\+?[\d\s\-()]{10,18}\z/
  ROLE_LABELS = { "customer" => "Покупець", "manager" => "Менеджер", "admin" => "Адміністратор" }.freeze
  MAX_FAILED_ATTEMPTS = 5
  LOCK_TIME = 15.minutes

  before_validation :normalize_email

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: { case_sensitive: false }
  validates :phone, presence: true, format: { with: PHONE_FORMAT }
  validates :password, length: { minimum: 8 }, if: -> { password.present? }
  validate  :password_complexity, if: -> { password.present? }

  def staff?
    manager? || admin?
  end

  def role_label
    ROLE_LABELS.fetch(role, role)
  end

  # Чи купував користувач цей товар (потрібно для відгуку, FR-4.1)
  def purchased?(product)
    OrderItem.joins(:order)
             .where(orders: { user_id: id })
             .where.not(orders: { status: Order.statuses[:cancelled] })
             .exists?(product_id: product.id)
  end

  # Блокування після 5 невдалих спроб входу на 15 хвилин (FR-2.4)
  def locked?
    locked_until.present? && locked_until.future?
  end

  def register_failed_attempt!
    attempts = failed_attempts + 1
    if attempts >= MAX_FAILED_ATTEMPTS
      update_columns(failed_attempts: 0, locked_until: LOCK_TIME.from_now)
    else
      update_columns(failed_attempts: attempts)
    end
  end

  def reset_failed_attempts!
    return unless failed_attempts.positive? || locked_until.present?

    update_columns(failed_attempts: 0, locked_until: nil)
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  def password_complexity
    return if password.match?(/[[:alpha:]]/) && password.match?(/\d/)

    errors.add(:password, "має містити літери й цифри")
  end
end
