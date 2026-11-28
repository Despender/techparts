# [ВЛАСНИЙ КОД] Створення відгуку (вкладений ресурс товару) — UC-04.1
class ReviewsController < ApplicationController
  before_action :require_login

  def create
    product = Product.published.find(params[:product_id])
    review = product.reviews.new(review_params.merge(user: current_user))

    if review.save
      redirect_to product_path(product), notice: "Дякуємо! Відгук з'явиться після модерації.", status: :see_other
    else
      redirect_to product_path(product), alert: review.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  def review_params
    params.require(:review).permit(:rating, :body)
  end
end
