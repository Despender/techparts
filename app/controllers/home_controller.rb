# [ВЛАСНИЙ КОД] Головна сторінка: «Новинки» та «Популярні товари» (SRS 4.1.1)
class HomeController < ApplicationController
  def index
    @new_products = Product.published.includes(:category).with_attached_photo.newest.limit(4)
    @popular_products = Product.published.includes(:category).with_attached_photo.popular.limit(4)
  end
end
