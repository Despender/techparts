# [ВЛАСНИЙ КОД] Модерація відгуків (FR-4.2)
module Admin
  class ReviewsController < BaseController
    def index
      @reviews = Review.includes(:user, :product).order(:approved, created_at: :desc)
    end

    def update
      review = Review.find(params[:id])
      review.update_columns(approved: params.dig(:review, :approved) == "true")
      redirect_to admin_reviews_path, notice: "Статус відгуку змінено.", status: :see_other
    end

    def destroy
      Review.find(params[:id]).destroy
      redirect_to admin_reviews_path, notice: "Відгук видалено.", status: :see_other
    end
  end
end
