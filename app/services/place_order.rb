# [ВЛАСНИЙ КОД] Оформлення замовлення з кошика (UC-03.3): перевірка залишків, розрахунок доставки,
# створення замовлення, списання зі складу, очищення кошика — все в одній транзакції.
class PlaceOrder
  class OutOfStock < StandardError; end

  Result = Struct.new(:order, :error, keyword_init: true) do
    def success?
      error.nil? && order&.persisted?
    end
  end

  def initialize(user:, cart:, params:)
    @user = user
    @cart = cart
    @params = params
  end

  def call
    order = @user.orders.new(@params)
    return Result.new(order: order, error: "Кошик порожній.") if @cart.empty?

    ActiveRecord::Base.transaction do
      items_total = 0
      @cart.cart_items.includes(:product).each do |item|
        product = item.product.lock!
        if product.stock < item.quantity
          raise OutOfStock, "Товару «#{product.name}» недостатньо на складі (доступно: #{product.stock})."
        end

        order.order_items.build(product: product, quantity: item.quantity, unit_price: product.price)
        items_total += product.price * item.quantity
        product.update!(stock: product.stock - item.quantity, sales_count: product.sales_count + item.quantity)
      end
      order.delivery_cost = Order.delivery_cost_for(order.delivery_type, items_total)
      order.total = items_total + order.delivery_cost
      order.save!
      order.status_changes.create!(from_status: nil, to_status: order.status, user: @user)
      @cart.cart_items.destroy_all
    end
    Result.new(order: order)
  rescue OutOfStock => e
    Result.new(order: order, error: e.message)
  rescue ActiveRecord::RecordInvalid => e
    Result.new(order: order, error: e.record.errors.full_messages.to_sentence)
  rescue ArgumentError => e # невідоме значення enum (підроблений запит)
    Result.new(order: @user.orders.new, error: e.message)
  end
end
