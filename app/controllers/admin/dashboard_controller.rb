# [ВЛАСНИЙ КОД] Головна сторінка адмін-панелі
module Admin
  class DashboardController < BaseController
    def index
      @new_orders = Order.created.count
      @products_count = Product.count
      @low_stock = Product.where("stock <= 5").count
      @pending_reviews = Review.pending.count
      @new_messages = ContactMessage.received.count
      @recent_orders = Order.includes(:user).order(created_at: :desc).limit(5)
    end
  end
end
