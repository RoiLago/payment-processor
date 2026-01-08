require "rails_helper"

RSpec.describe FeeCalculator do
  describe ".calculate" do
    context "when amount falls in the first bracket (0.0..50.0)" do
      it "applies 1% fee" do
        expect(FeeCalculator.calculate(0.0)).to eq(0.0)
        expect(FeeCalculator.calculate(25.0)).to eq(0.25)
        expect(FeeCalculator.calculate(49.99)).to eq(0.5) # rounding
      end
    end

    context "when amount falls in the second bracket (50.0..300.0)" do
      it "applies 0.95% fee" do
        expect(FeeCalculator.calculate(50.0)).to eq(0.48)
        expect(FeeCalculator.calculate(100.0)).to eq(0.95)
        expect(FeeCalculator.calculate(299.99)).to eq(2.85) # rounding
      end
    end

    context "when amount falls in the third bracket (300.0..Infinity)" do
      it "applies 0.85% fee" do
        expect(FeeCalculator.calculate(300.0)).to eq(2.55)
        expect(FeeCalculator.calculate(1000.0)).to eq(8.5)
      end

      context "when amount is high" do
        it "still applies 0.85% fee" do
          expect(FeeCalculator.calculate(1_000_000)).to eq(8500.0)
        end
      end
    end

    context "when amount is negative" do
      it "raises an error" do
        expect { FeeCalculator.calculate(-1) }.to raise_error("No fee rule for amount -1")
      end
    end
  end
end
