# [ВЛАСНИЙ КОД] Оплата замовлення банківською карткою в демонстраційному режимі (FR-8).
# Перевіряє номер за алгоритмом Луна, термін дії та CVV, визначає платіжну систему і зберігає
# у таблиці payments лише 4 останні цифри. Реальне списання коштів не виконується.
require "securerandom"

class CardPayment
  # Тестові картки для демонстрації (як у тестових режимах платіжних сервісів)
  SUCCESS_TEST_CARD = "4242424242424242"
  DECLINED_TEST_CARD = "4000000000000002"

  Result = Struct.new(:payment, :error, keyword_init: true) do
    def success?
      error.nil?
    end
  end

  # ---- Перевірки даних картки (чисті функції, зручні для модульних тестів) ----

  def self.digits(number)
    number.to_s.gsub(/\D/, "")
  end

  # Алгоритм Луна: подвоюємо кожну другу цифру справа, сума має ділитися на 10
  def self.luhn_valid?(number)
    digits = digits(number)
    return false unless digits.length.between?(13, 19)

    sum = digits.reverse.chars.each_with_index.sum do |char, index|
      value = char.to_i
      next value if index.even?

      value *= 2
      value > 9 ? value - 9 : value
    end
    (sum % 10).zero?
  end

  def self.brand_for(number)
    digits = digits(number)
    case digits
    when /\A4/ then "Visa"
    when /\A(5[1-5]|2(2[2-9]|[3-6]\d|7[01]|720))/ then "Mastercard"
    when /\A3[47]/ then "American Express"
    else "Картка"
    end
  end

  # Формат ММ/РР; картка дійсна до кінця вказаного місяця
  def self.expiry_valid?(expiry, today = Date.current)
    match = expiry.to_s.strip.match(%r{\A(\d{2})\s*/\s*(\d{2})\z})
    return false unless match

    month = match[1].to_i
    year = 2000 + match[2].to_i
    return false unless (1..12).cover?(month)

    Date.new(year, month, -1) >= today
  end

  def self.cvv_valid?(cvv, brand)
    length = brand == "American Express" ? 4 : 3
    cvv.to_s.match?(/\A\d{#{length}}\z/)
  end

  # ---- Проведення оплати ----

  def initialize(order:, number:, expiry:, cvv:, holder:)
    @order = order
    @number = self.class.digits(number)
    @expiry = expiry
    @cvv = cvv.to_s.strip
    @holder = holder.to_s.strip
  end

  def call
    return failure("Це замовлення не очікує оплати карткою.") unless @order.awaiting_card_payment?

    error = validation_error
    return failure(error) if error

    brand = self.class.brand_for(@number)
    if @number == DECLINED_TEST_CARD
      payment = create_payment(brand, :declined, "Банк відхилив платіж (тестова картка відмови).")
      return Result.new(payment: payment, error: payment.error_message)
    end

    payment = nil
    Payment.transaction do
      payment = create_payment(brand, :succeeded)
      @order.change_status!(:paid, by: @order.user)
    end
    Result.new(payment: payment)
  end

  private

  def validation_error
    return "Вкажіть ім'я власника картки так, як на картці." if @holder.blank?
    return "Невірний номер картки." unless self.class.luhn_valid?(@number)
    return "Невірний або минулий термін дії картки (формат ММ/РР)." unless self.class.expiry_valid?(@expiry)
    return "Невірний CVV-код." unless self.class.cvv_valid?(@cvv, self.class.brand_for(@number))

    nil
  end

  def create_payment(brand, status, error_message = nil)
    @order.payments.create!(
      amount: @order.total,
      card_brand: brand,
      card_last4: @number.last(4),
      status: status,
      error_message: error_message,
      reference: "TP-#{SecureRandom.hex(6).upcase}"
    )
  end

  def failure(message)
    Result.new(error: message)
  end
end
