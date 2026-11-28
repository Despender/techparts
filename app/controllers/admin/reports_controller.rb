# [ВЛАСНИЙ КОД] Звіти: продажі за період, популярні товари, залишки + експорт у CSV (UC-04.4, FR-4.5)
require "csv"

module Admin
  class ReportsController < BaseController
    before_action :require_admin

    def show
      @from = parse_date(params[:from]) || 30.days.ago.to_date
      @to = parse_date(params[:to]) || Date.current
      range = @from.beginning_of_day..@to.end_of_day
      orders = Order.where.not(status: Order.statuses[:cancelled]).where(created_at: range)

      @orders_count = orders.count
      @revenue = orders.sum(:total)
      @sales_by_day = orders.group("DATE(orders.created_at)").order(Arel.sql("DATE(orders.created_at)")).sum(:total)
      top = OrderItem.where(order_id: orders.select(:id)).group(:product_id)
                     .order(Arel.sql("SUM(order_items.quantity) DESC")).limit(10).sum(:quantity)
      products = Product.where(id: top.keys).index_by(&:id)
      @top_products = top.map { |product_id, qty| [products[product_id], qty] }
      @low_stock = Product.where("stock <= 5").order(:stock).limit(20)

      respond_to do |format|
        format.html
        format.csv do
          send_data build_csv, type: "text/csv; charset=utf-8", filename: "techparts-report-#{@from}-#{@to}.csv"
        end
      end
    end

    private

    def parse_date(value)
      Date.parse(value.to_s)
    rescue ArgumentError
      nil
    end

    def build_csv
      body = CSV.generate(col_sep: ";") do |csv|
        csv << ["Продажі за днями"]
        csv << %w[Дата Сума]
        @sales_by_day.each { |day, sum| csv << [day.to_s, sum.to_f] }
        csv << []
        csv << ["Популярні товари"]
        csv << ["Артикул", "Назва", "Продано, шт."]
        @top_products.each { |product, qty| csv << [product&.sku, product&.name, qty] }
        csv << []
        csv << ["Залишки (<= 5 шт.)"]
        csv << ["Артикул", "Назва", "Залишок"]
        @low_stock.each { |product| csv << [product.sku, product.name, product.stock] }
      end
      "\uFEFF#{body}" # BOM, щоб Excel коректно відкрив кирилицю
    end
  end
end
