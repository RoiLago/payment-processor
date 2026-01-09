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
OrderCsvImporter.new(orders_csv_path).import
puts "Orders seeded!"
