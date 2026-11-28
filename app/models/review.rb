# [ВЛАСНИЙ КОД] Відгук і оцінка (1–5). Публікується після модерації менеджером (FR-4.1, FR-4.2)
class Review < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :rating, inclusion: { in: 1..5, message: "має бути від 1 до 5" }
  validates :body, length: { maximum: 2000 }
  validates :user_id, uniqueness: { scope: :product_id, message: "вже залишив відгук на цей товар" }
  validate :user_purchased_product, on: :create

  scope :approved, -> { where(approved: true) }
  scope :pending, -> { where(approved: false) }

  private

  def user_purchased_product
    return if user.nil? || product.nil? || user.purchased?(product)

    errors.add(:base, "Відгук можна залишити лише для придбаного товару")
  end
end
