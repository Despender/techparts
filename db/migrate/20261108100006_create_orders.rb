# [ГЕНЕРОВАНО] `rails g model Order`; [ВЛАСНЕ] — поля замовлення
class CreateOrders < ActiveRecord::Migration[7.2]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.integer :delivery_type, null: false, default: 0
      t.integer :payment_method, null: false, default: 0
      t.string  :recipient_name, null: false
      t.string  :phone, null: false
      t.string  :city
      t.string  :address
      t.string  :ttn
      t.decimal :total, precision: 12, scale: 2, null: false, default: 0

      t.timestamps
    end
    add_index :orders, :status
  end
end
