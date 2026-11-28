# [ВЛАСНИЙ КОД] Оплата замовлення банківською карткою (FR-8): форма картки та проведення платежу
class PaymentsController < ApplicationController
  before_action :require_login
  before_action :set_order
  before_action :ensure_awaiting_payment

  def new; end

  def create
    result = CardPayment.new(order: @order, **card_params).call

    if result.success?
      redirect_to order_path(@order),
                  notice: "Оплату на суму #{helpers.price(@order.total)} проведено (#{result.payment.masked_card}).",
                  status: :see_other
    else
      flash.now[:alert] = result.error
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_order
    @order = current_user.orders.includes(order_items: :product).find(params[:order_id])
  end

  def ensure_awaiting_payment
    return if @order.awaiting_card_payment?

    redirect_to order_path(@order), alert: "Це замовлення не потребує оплати карткою."
  end

  # Дані картки лише передаються в сервіс і не зберігаються та не потрапляють у лог (filter_parameters)
  def card_params
    data = params.require(:card).permit(:number, :expiry, :cvv, :holder)
    { number: data[:number], expiry: data[:expiry], cvv: data[:cvv], holder: data[:holder] }
  end
end
