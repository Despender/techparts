# [ВЛАСНИЙ КОД] Модульні тести замовлення: вартість доставки та скасування (FR-7, FR-9)
require "test_helper"

class OrderTest < ActiveSupport::TestCase
  test "самовивіз безкоштовний" do
    assert_equal 0, Order.delivery_cost_for("pickup", 1000)
  end

  test "Нова пошта коштує 80 грн, безкоштовно від 5000 грн" do
    assert_equal 80, Order.delivery_cost_for("nova_poshta", 4999)
    assert_equal 0, Order.delivery_cost_for("nova_poshta", 5000)
  end

  test "для Нової пошти обов'язкові місто й відділення" do
    order = Order.new(user: create_user, recipient_name: "Іван", phone: "+380501234567",
                      delivery_type: "nova_poshta", payment_method: "card", total: 100)
    assert_not order.valid?
    assert order.errors[:city].any?
    order.delivery_type = "pickup"
    assert order.valid?
  end

  test "скасування замовлення повертає товар на склад і пишеться в історію" do
    product = create_product(stock: 5)
    order = place_order(create_user, product).order
    assert_equal 4, product.reload.stock

    assert order.change_status!(:cancelled)
    assert_equal 5, product.reload.stock
    assert_equal %w[created cancelled], order.status_changes.reload.map(&:to_status)
  end
end
