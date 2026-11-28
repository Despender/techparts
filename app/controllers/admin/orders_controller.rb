# [ВЛАСНИЙ КОД] Обробка замовлень менеджером: перегляд, зміна статусу, ТТН (UC-03.5, FR-3.11)
module Admin
  class OrdersController < BaseController
    def index
      @orders = Order.includes(:user).order(created_at: :desc)
      @orders = @orders.where(status: params[:status]) if Order.statuses.key?(params[:status])
    end

    def show
      @order = Order.includes(:user, :status_changes, :payments, order_items: :product).find(params[:id])
    end

    def update
      @order = Order.find(params[:id])
      @order.update(ttn: params.dig(:order, :ttn).to_s.strip)
      @order.change_status!(params.dig(:order, :status), by: current_user)
      redirect_to admin_order_path(@order), notice: "Замовлення оновлено.", status: :see_other
    end
  end
end
