# [ГЕНЕРОВАНО] `rails g model OrderStatusChange`; [ВЛАСНЕ] — історія змін статусу (FR-3.11)
class CreateOrderStatusChanges < ActiveRecord::Migration[7.2]
  def change
    create_table :order_status_changes do |t|
      t.references :order, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :from_status
      t.string :to_status, null: false

      t.timestamps
    end
  end
end
