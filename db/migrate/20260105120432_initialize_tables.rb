class InitializeTables < ActiveRecord::Migration[8.0]
  def change
    create_table :merchants do |t|
      t.string :external_id, null: false
      t.string :reference, null: false
      t.string :email, null: false
      t.date :live_on, null: false
      t.string :disbursement_frequency, null: false
      t.decimal :minimum_monthly_fee, precision: 10, scale: 2, default: 0.0, null: false

      t.timestamps

      t.index :reference, unique: true
    end

    create_table :payments do |t|
      t.references :merchant, null: false, foreign_key: true
      t.string :reference, null: false
      t.date :paid_on, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.decimal :fee, precision: 10, scale: 2, null: false

      t.timestamps

      t.index :reference, unique: true
      t.index [ :merchant_id, :paid_on ]
    end

    create_table :orders do |t|
      t.string :external_id, null: false
      t.references :merchant, null: false, foreign_key: true
      t.references :payment, foreign_key: true
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.date :order_date, null: false

      t.timestamps

      t.index :external_id, unique: true
      t.index [ :merchant_id, :order_date ]
    end
  end
end
