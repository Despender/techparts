# [ВЛАСНИЙ КОД] CRUD товарів для менеджера (UC-03.4, FR-3.10)
module Admin
  class ProductsController < BaseController
    before_action :set_product, only: %i[edit update destroy]

    def index
      @products = Product.includes(:category).with_attached_photo.search(params[:q]).order(updated_at: :desc)
    end

    def new
      @product = Product.new(published: true, stock: 0)
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_products_path, notice: "Товар створено.", status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      @product.photo.purge if params.dig(:product, :remove_photo) == "1"
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "Товар оновлено.", status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @product.destroy
        redirect_to admin_products_path, notice: "Товар видалено.", status: :see_other
      else
        redirect_to admin_products_path,
                    alert: "Товар не можна видалити (він є в замовленнях). Приховайте його замість видалення.",
                    status: :see_other
      end
    end

    private

    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(:sku, :name, :brand, :price, :stock, :category_id,
                                      :description, :image_url, :published, :specs_text, :photo)
    end
  end
end
