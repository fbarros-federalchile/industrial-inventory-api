class CreateInventoryMovements < ActiveRecord::Migration[8.1]
  def change
    create_table :inventory_movements do |t|
      t.integer :movement_type
      t.integer :quantity
      t.references :product, null: false, foreign_key: true
      t.integer :warehouse_from_id
      t.integer :warehouse_to_id
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
