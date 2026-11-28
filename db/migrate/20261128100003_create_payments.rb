# [ГЕНЕРОВАНО] `rails g model Payment`; [ВЛАСНЕ] — поля оплати карткою (лише 4 останні цифри, FR-8)
class CreatePayments < ActiveRecord::Migration[7.2]
  def change
    create_table :payments do |t|
      t.references :order, null: false, foreign_key: true
      t.decimal :amount, precision: 12, scale: 2, null: false
      t.string  :card_brand, null: false
      t.string  :card_last4, null: false
      t.integer :status, null: false, default: 0
      t.string  :reference, null: false
      t.string  :error_message

      t.timestamps
    end
    add_index :payments, :reference, unique: true
  end
end
