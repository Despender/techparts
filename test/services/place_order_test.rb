# [ВЛАСНИЙ КОД] Модульні тести оформлення замовлення (UC-03.3, FR-7)
require "test_helper"

class PlaceOrderTest < ActiveSupport::TestCase
  test "створює замовлення, рахує доставку, списує товар і очищає кошик" do
    user = create_user
    product = create_product(price: 1200, stock: 3)
    result = place_order(user, product)

    assert result.success?, result.error
    order = result.order
    assert_equal 80, order.delivery_cost
    assert_equal 1280, order.total
    assert_equal 1200, order.order_items.first.unit_price
    assert_equal 2, product.reload.stock
    assert_equal 1, product.sales_count
    assert user.cart.reload.empty?
  end

  test "доставка безкоштовна від 5000 грн і для самовивозу" do
    assert_equal 0, place_order(create_user, create_product(price: 6000)).order.delivery_cost
    assert_equal 0, place_order(create_user, create_product(price: 1000), delivery: "pickup").order.delivery_cost
  end

  test "нестача товару скасовує транзакцію" do
    user = create_user
    product = create_product(stock: 1)
    cart = user.create_cart!
    cart.add_product(product, 1)
    product.update!(stock: 0)

    result = PlaceOrder.new(user: user, cart: cart, params: order_params).call

    assert_not result.success?
    assert_match "недостатньо", result.error
    assert_equal 0, Order.count
    assert_not cart.reload.empty?
  end

  test "порожній кошик не оформлюється" do
    user = create_user
    result = PlaceOrder.new(user: user, cart: user.create_cart!, params: order_params).call
    assert_equal "Кошик порожній.", result.error
  end
end
