class MoveFeesToOrder < ActiveRecord::Migration[8.0]
  def change
    add_column :orders, :fee, :decimal, precision: 10, scale: 2
    remove_column :payments, :fee
  end
end
