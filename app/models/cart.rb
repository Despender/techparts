# [ВЛАСНИЙ КОД] Кошик. Для гостя user_id = nil (кошик знаходиться за id у сесії), для покупця — у БД.
class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :cart_items, dependent: :destroy
  has_many :products, through: :cart_items

  def total
    cart_items.includes(:product).to_a.sum(&:subtotal)
  end

  def items_count
    cart_items.sum(:quantity)
  end

  def empty?
    cart_items.none?
  end

  # Додає товар; повертає CartItem (перевірте item.errors — залишок на складі, FR-3.6)
  def add_product(product, quantity = 1)
    item = cart_items.find_or_initialize_by(product_id: product.id)
    item.quantity = (item.new_record? ? 0 : item.quantity) + quantity.to_i
    item.save
    item
  end

  # Об'єднання гостьового кошика з кошиком покупця після входу (FR-3.5)
  def merge!(other)
    return if other.nil? || other == self

    other.cart_items.includes(:product).each do |source|
      mine = cart_items.find_or_initialize_by(product_id: source.product_id)
      base = mine.new_record? ? 0 : mine.quantity
      mine.quantity = [base + source.quantity, source.product.stock].min
      mine.save if mine.quantity.positive?
    end
    other.destroy
  end
end
