# [ВЛАСНИЙ КОД] Модульні тести кошика: контроль залишку та об'єднання кошиків (FR-4)
require "test_helper"

class CartTest < ActiveSupport::TestCase
  test "кількість товару в кошику не може перевищувати залишок" do
    product = create_product(stock: 2)
    cart = Cart.create!
    assert cart.add_product(product, 2).persisted?
    item = cart.add_product(product, 1)
    assert_includes item.errors[:quantity].join, "перевищує залишок"
    assert_equal 2, cart.reload.items_count
  end

  test "сума кошика враховує ціну й кількість" do
    cart = Cart.create!
    cart.add_product(create_product(price: 1500), 2)
    cart.add_product(create_product(price: 500), 1)
    assert_equal 3500, cart.total
  end

  test "гостьовий кошик об'єднується з кошиком покупця після входу" do
    product = create_product(stock: 3)
    user_cart = create_user.create_cart!
    user_cart.add_product(product, 2)
    guest_cart = Cart.create!
    guest_cart.add_product(product, 2)

    user_cart.merge!(guest_cart)

    assert_equal 3, user_cart.reload.items_count, "кількість обмежується залишком на складі"
    assert_not Cart.exists?(guest_cart.id)
  end
end
