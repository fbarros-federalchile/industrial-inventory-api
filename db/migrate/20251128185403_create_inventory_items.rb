class CreateInventoryItems < ActiveRecord::Migration[8.1]
  def change
    create_table :inventory_items do |t|
      t.references :warehouse, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :quantity, default: 0

      t.timestamps
    end

    add_index :inventory_items, [:warehouse_id, :product_id], unique: true, name: 'index_inventory_items_on_warehouse_and_product'
  end
end
