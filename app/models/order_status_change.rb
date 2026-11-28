# [ВЛАСНИЙ КОД] Запис в історії змін статусу замовлення
class OrderStatusChange < ApplicationRecord
  belongs_to :order
  belongs_to :user, optional: true

  def from_label = Order::STATUS_LABELS[from_status]
  def to_label = Order::STATUS_LABELS[to_status]
end
