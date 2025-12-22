require "rails_helper"

RSpec.describe Reading, type: :model do
  describe "validations" do
    it { should validate_presence_of(:timestamp) }
    it { should validate_presence_of(:who) }
    it { should validate_presence_of(:confidence) }
    it { should validate_numericality_of(:confidence).is_greater_than_or_equal_to(0.0).is_less_than_or_equal_to(1.0) }

    context "value exclusivity" do
      it "is invalid when both value_abs and value_rel are present" do
        reading = build(:reading, value_abs: 100, value_rel: 50)
        expect(reading).not_to be_valid
        expect(reading.errors[:base]).to include("Only one of value_abs or value_rel can be present")
      end

      it "is invalid when neither value_abs nor value_rel is present" do
        reading = build(:reading, value_abs: nil, value_rel: nil)
        expect(reading).not_to be_valid
        expect(reading.errors[:base]).to include("Either value_abs or value_rel must be present")
      end

      it "is valid with only value_abs" do
        reading = build(:reading, value_abs: 100, value_rel: nil)
        expect(reading).to be_valid
      end

      it "is valid with only value_rel" do
        reading = build(:reading, value_abs: nil, value_rel: -50)
        expect(reading).to be_valid
      end
    end
  end

  describe "associations" do
    it { should belong_to(:meter) }
  end

  describe "scopes" do
    let(:canonical_meter) { create(:meter, canonical: true) }
    let(:non_canonical_meter) { create(:meter, canonical: false) }
    let!(:canonical_reading) { create(:reading, meter: canonical_meter, timestamp: 1.day.ago) }
    let!(:non_canonical_reading) { create(:reading, meter: non_canonical_meter, timestamp: 1.day.ago) }

    it "returns only canonical readings" do
      expect(Reading.canonical).to include(canonical_reading)
      expect(Reading.canonical).not_to include(non_canonical_reading)
    end

    it "returns readings in date range" do
      old_reading = create(:reading, meter: canonical_meter, timestamp: 10.days.ago)
      recent_reading = create(:reading, meter: canonical_meter, timestamp: 1.day.ago)

      results = Reading.in_date_range(5.days.ago, Date.current)
      expect(results).to include(recent_reading)
      expect(results).not_to include(old_reading)
    end

    it "returns readings ordered by timestamp" do
      r1 = create(:reading, meter: canonical_meter, timestamp: 3.days.ago)
      r2 = create(:reading, meter: canonical_meter, timestamp: 1.day.ago)
      r3 = create(:reading, meter: canonical_meter, timestamp: 2.days.ago)

      ordered = canonical_meter.readings.ordered_by_timestamp.to_a
      expect(ordered).to eq(ordered.sort_by(&:timestamp))
    end
  end

  describe "#calculated_relative_value" do
    context "with value_rel present" do
      it "returns value_rel directly" do
        reading = create(:reading, value_rel: -25.5, value_abs: nil)
        expect(reading.calculated_relative_value).to eq(-25.5)
      end
    end

    context "with value_abs present" do
      let(:consumption_meter) { create(:meter, meter_type: :consumption) }
      let(:production_meter) { create(:meter, meter_type: :production) }

      it "calculates delta from previous reading with correct sign for consumption" do
        create(:reading, meter: consumption_meter, value_abs: 100, value_rel: nil, timestamp: 2.days.ago)
        reading = create(:reading, meter: consumption_meter, value_abs: 150, value_rel: nil, timestamp: 1.day.ago)

        # Consumption meter: positive dial delta = negative effect
        expect(reading.calculated_relative_value).to eq(-50)
      end

      it "calculates delta from previous reading with correct sign for production" do
        create(:reading, meter: production_meter, value_abs: 100, value_rel: nil, timestamp: 2.days.ago)
        reading = create(:reading, meter: production_meter, value_abs: 175, value_rel: nil, timestamp: 1.day.ago)

        # Production meter: positive dial delta = positive effect
        expect(reading.calculated_relative_value).to eq(75)
      end

      it "returns nil when no previous reading exists" do
        reading = create(:reading, meter: consumption_meter, value_abs: 100, value_rel: nil)
        expect(reading.calculated_relative_value).to be_nil
      end
    end
  end
end
