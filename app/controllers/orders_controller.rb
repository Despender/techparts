# [ВЛАСНИЙ КОД] Оформлення замовлення та історія замовлень покупця (UC-03.3, FR-7, FR-9)
class OrdersController < ApplicationController
  before_action :require_login

  def index
    @orders = current_user.orders.includes(:order_items).order(created_at: :desc)
  end

  def show
    @order = current_user.orders.includes(:payments, order_items: :product).find(params[:id])
  end

  def new
    return redirect_to(cart_path, alert: "Кошик порожній.") if current_cart.empty?

    @cart = current_cart
    @order = current_user.orders.new(recipient_name: current_user.name, phone: current_user.phone,
                                     delivery_type: :nova_poshta, payment_method: :card)
  end

  def create
    @cart = current_cart
    result = PlaceOrder.new(user: current_user, cart: @cart, params: order_params).call

    if result.success? && result.order.payment_card?
      redirect_to new_order_payment_path(result.order),
                  notice: "Замовлення №#{result.order.id} створено. Залишилося оплатити його карткою.", status: :see_other
    elsif result.success?
      redirect_to order_path(result.order), notice: "Замовлення №#{result.order.id} створено. Дякуємо!", status: :see_other
    else
      @order = result.order
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  private

  def order_params
    params.require(:order).permit(:recipient_name, :phone, :delivery_type, :city, :address, :payment_method)
  end
end
