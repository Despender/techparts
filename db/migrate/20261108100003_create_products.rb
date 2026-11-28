# [ГЕНЕРОВАНО] `rails g model Product` — каркас; [ВЛАСНЕ] — поля (sku, price, stock, specs JSON)
class CreateProducts < ActiveRecord::Migration[7.2]
  def change
    create_table :products do |t|
      t.references :category, null: false, foreign_key: true
      t.string   :sku, null: false
      t.string   :name, null: false
      t.string   :brand, null: false
      t.decimal  :price, precision: 10, scale: 2, null: false
      t.integer  :stock, null: false, default: 0
      t.text     :description
      t.string   :image_url
      t.json     :specs
      t.boolean  :published, null: false, default: true
      t.integer  :sales_count, null: false, default: 0

      t.timestamps
    end
    add_index :products, :sku, unique: true
    add_index :products, :brand
    add_index :products, :price
  end
end
