# [ВЛАСНИЙ КОД] Каталог: категорії, пошук, фільтри, сортування, пагінація (UC-03.1, FR-3.1–3.4)
class ProductsController < ApplicationController
  PER_PAGE = 24
  SORTS = {
    "price_asc" => "Спочатку дешевші",
    "price_desc" => "Спочатку дорожчі",
    "newest" => "Новинки",
    "popular" => "Популярні",
    "name" => "За назвою"
  }.freeze

  def index
    @category = Category.find_by(id: params[:category_id]) if params[:category_id].present?

    base = Product.published
    base = base.where(category_id: @category.subtree_ids) if @category
    load_facets(base)

    scope = base.includes(:category).with_attached_photo.search(params[:q])
    scope = scope.where(brand: params[:brand]) if params[:brand].present?
    scope = scope.where("products.price >= ?", params[:price_min].to_s.to_d) if params[:price_min].present?
    scope = scope.where("products.price <= ?", params[:price_max].to_s.to_d) if params[:price_max].present?
    scope = scope.in_stock if params[:in_stock] == "1"
    @spec_filters.each { |key, value| scope = scope.with_spec(key, value) }
    scope = apply_sort(scope)

    @page = [params[:page].to_i, 1].max
    @total_count = scope.count
    @total_pages = [(@total_count / PER_PAGE.to_f).ceil, 1].max
    @products = scope.offset((@page - 1) * PER_PAGE).limit(PER_PAGE)
  end

  def show
    @product = Product.published.includes(:category).find(params[:id])
    @reviews = @product.reviews.approved.includes(:user).order(created_at: :desc)
    @review = Review.new(rating: 5)
    @can_review = logged_in? && current_user.purchased?(@product) &&
                  !current_user.reviews.exists?(product_id: @product.id)
    @wishlist_item = current_user&.wishlist_items&.find_by(product_id: @product.id)
  end

  private

  # Значення для фільтрів бічної панелі (бренди та характеристики товарів поточної категорії)
  def load_facets(base)
    @brands = base.distinct.order(:brand).pluck(:brand)
    all_specs = base.pluck(:specs).map { |s| s.is_a?(String) ? JSON.parse(s) : s }.compact
    @spec_options = Product::FILTERABLE_SPECS.index_with do |key|
      all_specs.filter_map { |spec| spec[key] }.uniq.sort
    end.reject { |_key, values| values.empty? }

    raw = params[:spec]
    @spec_filters = raw.respond_to?(:permit) ? raw.permit(*Product::FILTERABLE_SPECS).to_h : {}
  end

  def apply_sort(scope)
    case params[:sort]
    when "price_asc" then scope.order(price: :asc)
    when "price_desc" then scope.order(price: :desc)
    when "newest" then scope.newest
    when "popular" then scope.popular
    else scope.order(:name)
    end
  end
end
