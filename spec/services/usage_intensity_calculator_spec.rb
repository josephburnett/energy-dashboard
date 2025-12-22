require "rails_helper"

RSpec.describe UsageIntensityCalculator do
  let(:account) { create(:account) }

  let(:large_building) do
    create(:consumer, name: "Large Building", properties: { "square_feet" => 50000, "occupants" => 200 })
  end

  let(:small_building) do
    create(:consumer, name: "Small Building", properties: { "square_feet" => 10000, "occupants" => 50 })
  end

  let(:large_meter) { create(:meter, account: account, consumer: large_building, meter_type: :consumption, canonical: true) }
  let(:small_meter) { create(:meter, account: account, consumer: small_building, meter_type: :consumption, canonical: true) }

  before do
    # Large building uses 10000 kWh -> intensity = 10000/50000 = 0.2
    create(:reading, meter: large_meter, value_rel: -10000, timestamp: 1.day.ago)

    # Small building uses 5000 kWh -> intensity = 5000/10000 = 0.5
    create(:reading, meter: small_meter, value_rel: -5000, timestamp: 1.day.ago)
  end

  describe "#calculate" do
    subject do
      UsageIntensityCalculator.new(
        property: "square_feet",
        start_date: 3.days.ago.to_date,
        end_date: Date.current
      ).calculate
    end

    it "ranks consumers by intensity correctly" do
      expect(subject.first[:consumer]).to eq(small_building)
      expect(subject.last[:consumer]).to eq(large_building)
    end

    it "calculates correct intensity values" do
      small_data = subject.find { |d| d[:consumer] == small_building }
      large_data = subject.find { |d| d[:consumer] == large_building }

      expect(small_data[:intensity]).to eq(0.5)
      expect(large_data[:intensity]).to eq(0.2)
    end

    it "includes consumption values" do
      small_data = subject.find { |d| d[:consumer] == small_building }
      expect(small_data[:consumption]).to eq(5000)
    end

    it "includes property values" do
      small_data = subject.find { |d| d[:consumer] == small_building }
      expect(small_data[:property_value]).to eq(10000)
    end

    it "returns correct unit" do
      expect(subject.first[:unit]).to eq("kWh/sq ft")
    end
  end

  describe "different properties" do
    it "calculates intensity by occupants" do
      result = UsageIntensityCalculator.new(
        property: "occupants",
        start_date: 3.days.ago.to_date,
        end_date: Date.current
      ).calculate

      small_data = result.find { |d| d[:consumer] == small_building }
      expect(small_data[:intensity]).to eq(100)
      expect(small_data[:unit]).to eq("kWh/person")
    end
  end

  describe "excluding consumers with nil/zero property values" do
    let(:no_sqft_building) do
      create(:consumer, name: "No SqFt Building", properties: { "occupants" => 100 })
    end

    let(:no_sqft_meter) { create(:meter, account: account, consumer: no_sqft_building, meter_type: :consumption, canonical: true) }

    before do
      create(:reading, meter: no_sqft_meter, value_rel: -1000, timestamp: 1.day.ago)
    end

    it "excludes consumers without the property" do
      result = UsageIntensityCalculator.new(
        property: "square_feet",
        start_date: 3.days.ago.to_date,
        end_date: Date.current
      ).calculate

      expect(result.map { |d| d[:consumer] }).not_to include(no_sqft_building)
    end
  end
end
