# [ГЕНЕРОВАНО] `rails g migration AddDeliveryCostToOrders`; [ВЛАСНЕ] — тип і значення за замовчуванням
class AddDeliveryCostToOrders < ActiveRecord::Migration[7.2]
  def change
    add_column :orders, :delivery_cost, :decimal, precision: 10, scale: 2, null: false, default: 0
  end
end
