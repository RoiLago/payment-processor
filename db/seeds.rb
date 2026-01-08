require "csv"

puts "Seeding merchants..."

merchants_csv_path = Rails.root.join("db", "merchants.csv")
merchants_batch = []

BATCH_SIZE = 10000

existing_merchants = Merchant.pluck(:reference).to_set

CSV.foreach(merchants_csv_path, headers: true, col_sep: ";") do |row|
  next if existing_merchants.include?(row["reference"])

  merchants_batch << {
    external_id: row["id"],
    reference: row["reference"],
    email: row["email"],
    live_on: row["live_on"],
    disbursement_frequency: row["disbursement_frequency"],
    minimum_monthly_fee: row["minimum_monthly_fee"].to_d,
    created_at: Time.now.utc,
    updated_at: Time.now.utc
  }

  if merchants_batch.size >= BATCH_SIZE
    Merchant.insert_all!(merchants_batch)
    merchants_batch.clear
  end
end
Merchant.insert_all!(merchants_batch) unless merchants_batch.empty?
puts "Merchants seeded!"

puts "Seeding orders..."
orders_csv_path = Rails.root.join("db", "orders.csv")
orders_batch = []
existing_order_ids = Order.pluck(:external_id).to_set
merchant_map = Merchant.pluck(:reference, :id).to_h

CSV.foreach(orders_csv_path, headers: true, col_sep: ";") do |row|
  order_id = row["id"]
  next if existing_order_ids.include?(order_id)

  merchant_id = merchant_map[row["merchant_reference"]]
  unless merchant_id
    puts "Skipping order #{order_id}, merchant not found: #{row['merchant_reference']}"
    next
  end

  amount = row["amount"].to_d
  if amount <= 0
    puts "Invalid order #{order_id}, amount is invalid"
    next
  end

  fee = FeeCalculator.calculate(amount)
  orders_batch << {
    external_id: order_id,
    merchant_id: merchant_id,
    amount: amount,
    fee: fee,
    order_date: row["created_at"].to_date
  }

  if orders_batch.size >= BATCH_SIZE
    Order.insert_all!(orders_batch)
    puts "Inserted #{BATCH_SIZE} orders..."
    orders_batch.clear
  end
end
Order.insert_all!(orders_batch) unless orders_batch.empty?
puts "Orders seeded!"
