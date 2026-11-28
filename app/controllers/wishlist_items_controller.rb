# [ВЛАСНИЙ КОД] Список бажань (UC-04.2, FR-4.3)
class WishlistItemsController < ApplicationController
  before_action :require_login

  def index
    @items = current_user.wishlist_items.includes(product: :category).order(created_at: :desc)
  end

  def create
    product = Product.published.find(params[:product_id])
    current_user.wishlist_items.find_or_create_by!(product: product)
    redirect_back_or_to wishlist_items_path, notice: "Товар додано до списку бажань.", status: :see_other
  end

  def destroy
    current_user.wishlist_items.find(params[:id]).destroy
    redirect_back_or_to wishlist_items_path, notice: "Товар видалено зі списку бажань.", status: :see_other
  end
end
