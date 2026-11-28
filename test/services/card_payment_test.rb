# [ВЛАСНИЙ КОД] Модульні тести оплати карткою (FR-8)
require "test_helper"

class CardPaymentTest < ActiveSupport::TestCase
  setup do
    @user = create_user
    @order = place_order(@user, create_product(price: 2000)).order
  end

  def pay(number: "4242 4242 4242 4242", expiry: "12/30", cvv: "123", holder: "IVAN PETRENKO")
    CardPayment.new(order: @order, number: number, expiry: expiry, cvv: cvv, holder: holder).call
  end

  test "алгоритм Луна" do
    assert CardPayment.luhn_valid?("4242 4242 4242 4242")
    assert CardPayment.luhn_valid?("5555555555554444")
    assert_not CardPayment.luhn_valid?("4242424242424241")
    assert_not CardPayment.luhn_valid?("1234")
  end

  test "визначення платіжної системи" do
    assert_equal "Visa", CardPayment.brand_for("4242424242424242")
    assert_equal "Mastercard", CardPayment.brand_for("5555555555554444")
    assert_equal "Mastercard", CardPayment.brand_for("2223003122003222")
  end

  test "перевірка терміну дії" do
    today = Date.new(2026, 11, 28)
    assert CardPayment.expiry_valid?("11/26", today)
    assert_not CardPayment.expiry_valid?("10/26", today)
    assert_not CardPayment.expiry_valid?("13/27", today)
    assert_not CardPayment.expiry_valid?("1230", today)
  end

  test "успішна оплата змінює статус на «Оплачено» і зберігає лише 4 останні цифри" do
    result = pay
    assert result.success?, result.error
    assert @order.reload.paid?
    payment = result.payment
    assert payment.succeeded?
    assert_equal "4242", payment.card_last4
    assert_equal "Visa", payment.card_brand
    assert_equal @order.total, payment.amount
    assert_not_includes payment.attributes.values.map(&:to_s), "4242424242424242"
  end

  test "тестова картка відмови створює відхилений платіж, замовлення лишається неоплаченим" do
    result = pay(number: CardPayment::DECLINED_TEST_CARD)
    assert_not result.success?
    assert result.payment.declined?
    assert @order.reload.created?
  end

  test "некоректні дані картки не створюють платежу" do
    assert_no_difference("Payment.count") do
      assert_not pay(number: "4242 4242 4242 4241").success?
      assert_not pay(expiry: "01/20").success?
      assert_not pay(cvv: "12").success?
      assert_not pay(holder: "").success?
    end
  end

  test "оплачене замовлення не можна оплатити повторно" do
    assert pay.success?
    second = pay
    assert_not second.success?
    assert_equal 1, @order.payments.count
  end
end
