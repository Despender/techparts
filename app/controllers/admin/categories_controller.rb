# [ВЛАСНИЙ КОД] CRUD категорій для менеджера (FR-3.10)
module Admin
  class CategoriesController < BaseController
    before_action :set_category, only: %i[edit update destroy]

    def index
      @categories = Category.includes(:parent).order(:position, :name)
    end

    def new
      @category = Category.new
    end

    def create
      @category = Category.new(category_params)
      if @category.save
        redirect_to admin_categories_path, notice: "Категорію створено.", status: :see_other
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @category.update(category_params)
        redirect_to admin_categories_path, notice: "Категорію оновлено.", status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @category.destroy
        redirect_to admin_categories_path, notice: "Категорію видалено.", status: :see_other
      else
        redirect_to admin_categories_path,
                    alert: "Не можна видалити категорію, у якій є товари або підкатегорії.",
                    status: :see_other
      end
    end

    private

    def set_category
      @category = Category.find(params[:id])
    end

    def category_params
      params.require(:category).permit(:name, :slug, :parent_id, :position)
    end
  end
end
