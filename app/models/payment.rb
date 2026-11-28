# [ВЛАСНИЙ КОД] Спроба оплати замовлення карткою (FR-8). Повний номер і CVV не зберігаються — лише
# платіжна система та 4 останні цифри (вимоги PCI DSS до зберігання даних карток).
class Payment < ApplicationRecord
  belongs_to :order

  enum :status, { succeeded: 0, declined: 1 }, validate: true

  validates :amount, numericality: { greater_than: 0 }
  validates :card_brand, presence: true
  validates :card_last4, format: { with: /\A\d{4}\z/ }
  validates :reference, presence: true, uniqueness: true

  def masked_card
    "#{card_brand} •••• #{card_last4}"
  end

  def status_label
    succeeded? ? "Успішно" : "Відхилено"
  end
end
