require "rails_helper"

RSpec.describe NetZeroCalculator do
  let(:account) { create(:account) }
  let(:consumption_meter) { create(:meter, account: account, meter_type: :consumption, canonical: true) }
  let(:production_meter) { create(:meter, account: account, meter_type: :production, canonical: true) }

  before do
    create(:reading, meter: consumption_meter, value_rel: -100, timestamp: 2.days.ago)
    create(:reading, meter: consumption_meter, value_rel: -50, timestamp: 1.day.ago)
    create(:reading, meter: production_meter, value_rel: 75, timestamp: 1.day.ago)
  end

  describe "#calculate" do
    subject do
      NetZeroCalculator.new(
        start_date: 3.days.ago.to_date,
        end_date: Date.current
      ).calculate
    end

    it "calculates correct totals" do
      expect(subject[:totals][:consumption]).to eq(-150)
      expect(subject[:totals][:production]).to eq(75)
      expect(subject[:totals][:net]).to eq(-75)
    end

    it "returns time series data" do
      expect(subject[:time_series]).to have_key(:consumption)
      expect(subject[:time_series]).to have_key(:production)
      expect(subject[:time_series]).to have_key(:bank)
    end

    it "returns running total data" do
      expect(subject[:running_total]).to be_an(Array)
    end
  end

  describe "filtering" do
    let(:other_account) { create(:account) }
    let(:other_meter) { create(:meter, account: other_account, meter_type: :consumption, canonical: true) }

    before do
      create(:reading, meter: other_meter, value_rel: -200, timestamp: 1.day.ago)
    end

    it "filters by account" do
      result = NetZeroCalculator.new(
        account_id: account.id,
        start_date: 3.days.ago.to_date,
        end_date: Date.current
      ).calculate

      expect(result[:totals][:consumption]).to eq(-150)
    end

    it "filters by consumer" do
      consumer = create(:consumer)
      consumption_meter.update!(consumer: consumer)

      result = NetZeroCalculator.new(
        consumer_id: consumer.id,
        start_date: 3.days.ago.to_date,
        end_date: Date.current
      ).calculate

      expect(result[:totals][:consumption]).to eq(-150)
    end

    it "filters by date range" do
      result = NetZeroCalculator.new(
        account_id: account.id,
        start_date: 1.day.ago.to_date,
        end_date: Date.current
      ).calculate

      expect(result[:totals][:consumption]).to eq(-50)
      expect(result[:totals][:production]).to eq(75)
    end
  end

  describe "canonical filtering" do
    let(:non_canonical_meter) { create(:meter, account: account, meter_type: :consumption, canonical: false) }

    before do
      create(:reading, meter: non_canonical_meter, value_rel: -500, timestamp: 1.day.ago)
    end

    it "only includes canonical readings" do
      result = NetZeroCalculator.new(
        start_date: 3.days.ago.to_date,
        end_date: Date.current
      ).calculate

      expect(result[:totals][:consumption]).to eq(-150)
    end
  end
end
