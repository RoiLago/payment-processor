require "csv"

class OrderCsvImporter

  BATCH_SIZE = 10_000

  def initialize(csv_path)
    @csv_path = csv_path
  end

  def import
    raise "CSV file not found: #{@csv_path}" unless File.exist?(@csv_path)

    merchant_map = Merchant.pluck(:reference, :id, :live_on).map do |ref, id, live_on|
      [ ref, { id: id, live_on: live_on } ]
    end.to_h

    orders_batch = []

    CSV.foreach(@csv_path, headers: true, col_sep: ";") do |row|
      merchant_data = merchant_map[row["merchant_reference"]]
      unless merchant_data
        puts "Skipping order #{row['id']}: merchant not found"
        next
      end

      order_date = Date.parse(row["created_at"])
      if order_date < merchant_data[:live_on]
        puts "Skipping order #{row['id']}: order_date #{order_date} before merchant live_on #{merchant_data[:live_on]}"
        next
      end

      amount = row["amount"].to_d.round(2)
      fee = FeeCalculator.calculate(amount)

      orders_batch << {
        external_id: row["id"],
        merchant_id: merchant_data[:id],
        amount: amount,
        fee: fee,
        order_date: order_date,
        created_at: Time.now.utc,
        updated_at: Time.now.utc
      }

      if orders_batch.size >= BATCH_SIZE
        flush_batch!(orders_batch)
      end
    end

    flush_batch!(orders_batch) if orders_batch.any?
  end

  private

  def flush_batch!(batch)
    Order.insert_all(batch, unique_by: :external_id)
    puts "Inserted #{batch.size} orders"
    batch.clear
  end
end
