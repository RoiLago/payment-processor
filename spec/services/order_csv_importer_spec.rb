require "rails_helper"
require "tempfile"

RSpec.describe OrderCsvImporter do
  let(:csv_file) { Tempfile.new(%w[orders .csv]) }

  after do
    csv_file.close
    csv_file.unlink
  end

  def write_csv(rows)
    csv_file.write("id;merchant_reference;amount;created_at\n")
    rows.each do |row|
      csv_file.write(row.join(";") + "\n")
    end
    csv_file.rewind
  end

  before do
    Merchant.delete_all
    Order.delete_all
  end

  let!(:merchant) do
    Merchant.create!(
      external_id: "external",
      reference: "M123",
      email: "test@example.com",
      live_on: Date.new(2023, 1, 1),
      disbursement_frequency: DisbursementFrequency::DAILY,
      minimum_monthly_fee: 10.to_d
    )
  end

  describe "#import" do
    it "imports valid orders" do
      write_csv([%w[O1 M123 100.00 2023-01-05]])

      described_class.new(csv_file.path).import

      order = Order.first
      expect(Order.count).to eq(1)
      expect(order.external_id).to eq("O1")
      expect(order.merchant_id).to eq(merchant.id)
      expect(order.amount).to eq(100.to_d)
      expect(order.fee).to eq(FeeCalculator.calculate(100.to_d))
      expect(order.order_date).to eq(Date.new(2023, 1, 5))
    end

    it "does not import duplicate orders (idempotent)" do
      write_csv([%w[O1 M123 100.00 2023-01-05]])

      importer = described_class.new(csv_file.path)

      importer.import
      importer.import

      expect(Order.count).to eq(1)
    end

    it "skips orders for unknown merchants" do
      write_csv([%w[O1 UNKNOWN 50.00 2023-01-05]])

      described_class.new(csv_file.path).import

      expect(Order.count).to eq(0)
    end

    it "skips orders before merchant live_on date" do
      write_csv([%w[O1 M123 50.00 2022-12-31]])

      described_class.new(csv_file.path).import

      expect(Order.count).to eq(0)
    end

    it "imports multiple orders in batches" do
      rows = (1..3).map do |i|
        %W[O#{i} M123 10.00 2023-01-05]
      end

      write_csv(rows)

      described_class.new(csv_file.path).import

      expect(Order.count).to eq(3)
    end

    it "raises an error if CSV file does not exist" do
      expect {
        described_class.new("nonexistent.csv").import
      }.to raise_error(/CSV file not found/)
    end

    it "uses upsert_all to avoid duplicate inserts" do
      write_csv([%w[O1 M123 100.00 2023-01-05]])
      described_class.new(csv_file.path).import

      write_csv([%w[O1 M123 999.00 2023-01-05]])
      described_class.new(csv_file.path).import

      order = Order.first
      expect(order.amount).to eq(100.to_d)
    end
  end
end
