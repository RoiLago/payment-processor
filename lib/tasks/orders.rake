namespace :orders do
  desc "Import orders from a CSV file"
  task import: :environment do
    csv_path = ENV["CSV"]

    unless csv_path
      puts "Usage:"
      puts "  rake orders:import CSV=path/to/orders.csv"
      exit(1)
    end

    puts "Importing orders from #{csv_path}..."

    OrderCsvImporter.new(csv_path).import

    puts "Order import finished"
  end
end
