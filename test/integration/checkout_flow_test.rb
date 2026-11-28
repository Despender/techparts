# [ВЛАСНИЙ КОД] Інтеграційний тест повного сценарію покупки: кошик → замовлення → оплата карткою
require "test_helper"

class CheckoutFlowTest < ActionDispatch::IntegrationTest
  setup do
    @user = create_user
    @product = create_product(price: 3000, stock: 5, name: "AMD Ryzen 5 7600")
  end

  test "покупець оформлює замовлення з доставкою Новою поштою й оплачує карткою" do
    sign_in @user
    post cart_items_path, params: { product_id: @product.id, quantity: 1 }
    get new_order_path
    assert_response :success
    assert_select "[data-delivery-cost]", text: /80/

    post orders_path, params: { order: order_params }
    order = @user.orders.last
    assert_redirected_to new_order_payment_path(order)
    assert_equal 3080, order.total

    post order_payment_path(order), params: { card: { number: "4242 4242 4242 4242", expiry: "12/30", cvv: "123", holder: "IVAN PETRENKO" } }
    assert_redirected_to order_path(order)
    assert order.reload.paid?
    assert_equal 4, @product.reload.stock

    follow_redirect!
    assert_select "h1", /Оплачено/
    assert_match "Visa •••• 4242", response.body
  end

  test "відмова банку показує помилку, замовлення можна оплатити пізніше" do
    sign_in @user
    post cart_items_path, params: { product_id: @product.id }
    post orders_path, params: { order: order_params }
    order = @user.orders.last

    post order_payment_path(order), params: { card: { number: "4000 0000 0000 0002", expiry: "12/30", cvv: "123", holder: "IVAN" } }
    assert_response :unprocessable_entity
    assert_match "відхилив", response.body
    assert order.reload.created?
  end

  test "оплата при отриманні не вимагає картки" do
    sign_in @user
    post cart_items_path, params: { product_id: @product.id }
    post orders_path, params: { order: order_params(delivery: "pickup", payment: "cash_on_delivery") }
    order = @user.orders.last
    assert_redirected_to order_path(order)
    assert_equal 0, order.delivery_cost

    get new_order_payment_path(order)
    assert_redirected_to order_path(order)
  end

  test "гість не може оформити замовлення без входу" do
    post cart_items_path, params: { product_id: @product.id }
    get new_order_path
    assert_redirected_to login_path
  end
end
