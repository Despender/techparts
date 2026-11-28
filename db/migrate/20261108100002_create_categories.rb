# [ГЕНЕРОВАНО] `rails g model Category` — каркас; [ВЛАСНЕ] — поля, самопосилання parent_id (дерево категорій)
class CreateCategories < ActiveRecord::Migration[7.2]
  def change
    create_table :categories do |t|
      t.string  :name, null: false
      t.string  :slug, null: false
      t.integer :position, null: false, default: 0
      t.references :parent, foreign_key: { to_table: :categories }

      t.timestamps
    end
    add_index :categories, :slug, unique: true
  end
end
