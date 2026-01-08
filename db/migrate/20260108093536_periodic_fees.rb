class PeriodicFees < ActiveRecord::Migration[8.0]
  def change
    create_table :periodic_fees do |t|
      t.references :merchant, null: false, foreign_key: true
      t.string :frequency, null: false
      t.date :period_start, null: false
      t.date :period_end, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false

      t.timestamps

      t.index [ :merchant_id, :frequency, :period_start, :period_end ], unique: true
    end
  end
end
