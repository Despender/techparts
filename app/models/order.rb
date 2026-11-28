# [ВЛАСНИЙ КОД] Замовлення. Статуси: Новий → Оплачено → Відправлено → Виконано / Скасовано
class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :payments, -> { order(:created_at, :id) }, dependent: :destroy
  has_many :status_changes, -> { order(:created_at, :id) },
           class_name: "OrderStatusChange", dependent: :destroy

  enum :status, { created: 0, paid: 1, shipped: 2, completed: 3, cancelled: 4 }, validate: true
  enum :delivery_type, { nova_poshta: 0, pickup: 1 }, prefix: :delivery, validate: true
  # card — оплата банківською карткою на сайті (демонстраційний режим), cash_on_delivery — при отриманні
  enum :payment_method, { card: 0, cash_on_delivery: 1 }, prefix: :payment, validate: true

  STATUS_LABELS = {
    "created" => "Новий", "paid" => "Оплачено", "shipped" => "Відправлено",
    "completed" => "Виконано", "cancelled" => "Скасовано"
  }.freeze
  DELIVERY_LABELS = { "nova_poshta" => "Нова пошта (відділення)", "pickup" => "Самовивіз з магазину" }.freeze
  PAYMENT_LABELS = { "card" => "Банківською карткою на сайті", "cash_on_delivery" => "Під час отримання" }.freeze

  # Тарифи доставки (FR-7): «Нова пошта» — 80 грн, безкоштовно від 5000 грн; самовивіз — безкоштовно
  NOVA_POSHTA_PRICE = 80
  FREE_DELIVERY_FROM = 5000

  validates :recipient_name, presence: true
  validates :phone, presence: true, format: { with: User::PHONE_FORMAT }, allow_blank: true
  validates :city, :address, presence: true, if: :delivery_nova_poshta?
  validates :ttn, length: { maximum: 20 }, allow_blank: true
  validates :total, :delivery_cost, numericality: { greater_than_or_equal_to: 0 }

  def self.delivery_cost_for(delivery_type, items_total)
    return 0 unless delivery_type.to_s == "nova_poshta"

    items_total.to_d >= FREE_DELIVERY_FROM ? 0 : NOVA_POSHTA_PRICE
  end

  def status_label = STATUS_LABELS.fetch(status, status)
  def delivery_label = DELIVERY_LABELS.fetch(delivery_type, delivery_type)
  def payment_label = PAYMENT_LABELS.fetch(payment_method, payment_method)

  def items_total
    order_items.to_a.sum(&:subtotal)
  end

  # Замовлення, яке покупець обрав оплатити карткою, але ще не оплатив
  def awaiting_card_payment?
    payment_card? && created?
  end

  def successful_payment
    payments.detect(&:succeeded?)
  end

  # Зміна статусу з записом в історію (FR-9); при скасуванні повертає товар на склад
  def change_status!(new_status, by: nil)
    new_status = new_status.to_s
    return false if new_status == status || !self.class.statuses.key?(new_status)

    transaction do
      restock! if new_status == "cancelled"
      status_changes.create!(from_status: status, to_status: new_status, user: by)
      update!(status: new_status)
    end
    true
  end

  private

  def restock!
    order_items.includes(:product).each do |item|
      product = item.product
      product.update!(stock: product.stock + item.quantity,
                      sales_count: [product.sales_count - item.quantity, 0].max)
    end
  end
end
